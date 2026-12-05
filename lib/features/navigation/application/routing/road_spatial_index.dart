import 'dart:math' as math;

import '../../domain/road_edge.dart';
import '../../domain/road_graph.dart';
import '../../domain/source_coordinate.dart';
import 'edge_geometry.dart';
import 'geo_math.dart';

/// Reusable, immutable spatial index over the edge geometry of a [RoadGraph].
///
/// A uniform grid of [cellSizeDegrees] cells maps each cell to the edges whose
/// polyline passes through it. Cell sizes must be positive, finite, and large
/// enough that 180 / cellSizeDegrees is at most 2^52. A query inspects only
/// the cells overlapping the search radius, so its cost depends on local road
/// density, not on the size of the graph.
///
/// The index is built once per graph. It is query-only: it never connects
/// roads to each other and has no influence on graph topology.
class RoadSpatialIndex {
  factory RoadSpatialIndex(
    RoadGraph graph, {
    double cellSizeDegrees = defaultCellSizeDegrees,
  }) {
    if (!(cellSizeDegrees > 0) || !cellSizeDegrees.isFinite) {
      throw ArgumentError.value(cellSizeDegrees, 'cellSizeDegrees');
    }
    // Keep neighboring cell coordinates distinguishable as doubles.
    if (180 / cellSizeDegrees > 4503599627370496) {
      throw ArgumentError.value(cellSizeDegrees, 'cellSizeDegrees');
    }
    final edges = <RoadEdge>[];
    final geometries = <EdgeGeometry>[];
    final indexById = <String, int>{};
    String? issue;
    for (final edge in graph.edges) {
      if (!edge.lengthMetres.isFinite) {
        issue = 'Edge ${edge.id} has a non-finite length';
        break;
      }
    }
    var heuristicSafe = true;
    var cellVisits = 0;
    final cells = <(int, int), List<int>>{};
    int? minX, maxX, minY, maxY;

    for (final edge in issue == null ? graph.edges : <RoadEdge>[]) {
      final from = graph.nodeById(edge.fromNodeId);
      final to = graph.nodeById(edge.toNodeId);
      if (from == null || to == null) {
        issue ??= 'Edge ${edge.id} references a missing node';
        continue;
      }
      final geometry = EdgeGeometry.forEdge(edge, from, to);
      if (!_isFinite(geometry)) {
        issue ??= 'Edge ${edge.id} has non-finite or out-of-range coordinates';
        continue;
      }
      // A* needs edge lengths no shorter than the straight line between nodes.
      final chord = haversineMetres(
        SourceCoordinate(latitude: from.latitude, longitude: from.longitude),
        SourceCoordinate(latitude: to.latitude, longitude: to.longitude),
      );
      if (edge.lengthMetres < chord) {
        heuristicSafe = false;
      }

      final edgeIndex = edges.length;
      edges.add(edge);
      geometries.add(geometry);
      indexById[edge.id] = edgeIndex;

      final edgeCells = <(int, int)>{};
      for (var i = 0; i < geometry.segmentCount; i++) {
        cellVisits += _rasteriseWrapped(
          geometry.coordinates[i],
          geometry.coordinates[i + 1],
          cellSizeDegrees,
          edgeCells,
        );
      }
      for (final key in edgeCells) {
        cells.putIfAbsent(key, () => []).add(edgeIndex);
        final (x, y) = key;
        minX = minX == null ? x : math.min(minX, x);
        maxX = maxX == null ? x : math.max(maxX, x);
        minY = minY == null ? y : math.min(minY, y);
        maxY = maxY == null ? y : math.max(maxY, y);
      }
    }

    return RoadSpatialIndex._(
      graph,
      cellSizeDegrees,
      List.unmodifiable(edges),
      List.unmodifiable(geometries),
      Map.unmodifiable(indexById),
      Map.unmodifiable({
        for (final entry in cells.entries)
          entry.key: List<int>.unmodifiable(entry.value),
      }),
      (minX ?? 0, maxX ?? 0, minY ?? 0, maxY ?? 0),
      issue,
      heuristicSafe,
      cellVisits,
    );
  }

  RoadSpatialIndex._(
    this.graph,
    this.cellSizeDegrees,
    this._edges,
    this._geometries,
    this._indexById,
    this._cells,
    this._cellBounds,
    this.graphIssue,
    this.heuristicSafe,
    this.rasterisedCellVisits,
  );

  /// About 1 km, so a typical snap radius touches a handful of cells.
  static const double defaultCellSizeDegrees = 0.01;

  final RoadGraph graph;
  final double cellSizeDegrees;
  final List<RoadEdge> _edges;
  final List<EdgeGeometry> _geometries;
  final Map<String, int> _indexById;
  final Map<(int, int), List<int>> _cells;
  final (int, int, int, int) _cellBounds;

  /// First invariant violation found while indexing, or null.
  final String? graphIssue;

  /// Whether every edge is at least as long as the straight line between its
  /// nodes, which an admissible geographic heuristic depends on.
  final bool heuristicSafe;

  int get edgeCount => _edges.length;
  int get cellCount => _cells.length;

  /// Number of grid cells examined while rasterising segments.
  final int rasterisedCellVisits;

  RoadEdge edgeAt(int index) => _edges[index];
  EdgeGeometry geometryAt(int index) => _geometries[index];

  /// Index of the edge with [id], or null.
  int? indexOfEdge(String id) => _indexById[id];

  EdgeGeometry? geometryOf(RoadEdge edge) {
    final index = _indexById[edge.id];
    return index == null ? null : _geometries[index];
  }

  /// Sorted, de-duplicated indices of edges whose geometry may lie within
  /// [radiusMetres] of [point]. A superset of the true matches; callers must
  /// project to measure exact distance.
  List<int> candidateEdges(SourceCoordinate point, double radiusMetres) {
    if (_cells.isEmpty) return const [];
    final dLat = radiusMetres / metresPerDegree * _margin;
    final latLimit = math.min(90.0, point.latitude.abs() + dLat);
    final dLon = latLimit >= 90
        ? 360.0
        : math.min(
            360.0,
            radiusMetres /
                (metresPerDegree * math.cos(latLimit * math.pi / 180)) *
                _margin,
          );
    final (boundsMinX, boundsMaxX, boundsMinY, boundsMaxY) = _cellBounds;
    final longitudeRanges = _longitudeRanges(point.longitude, dLon);
    final cellRanges = [
      for (final (minimum, maximum) in longitudeRanges)
        (
          math.max(boundsMinX, _cell(minimum)),
          math.min(boundsMaxX, _cell(maximum)),
        ),
    ];
    final minY = math.max(
      boundsMinY,
      _cell(math.max(-90, point.latitude - dLat)),
    );
    final maxY = math.min(
      boundsMaxY,
      _cell(math.min(90, point.latitude + dLat)),
    );
    final found = <int>{};
    if (minY > maxY) return const [];
    final height = maxY - minY + 1;
    for (final (minX, maxX) in cellRanges) {
      if (minX > maxX) continue;
      final width = maxX - minX + 1;
      if (width > _cells.length ~/ height) {
        for (final entry in _cells.entries) {
          final (x, y) = entry.key;
          if (x >= minX && x <= maxX && y >= minY && y <= maxY) {
            found.addAll(entry.value);
          }
        }
      } else {
        for (var x = minX; x <= maxX; x++) {
          for (var y = minY; y <= maxY; y++) {
            final list = _cells[(x, y)];
            if (list != null) found.addAll(list);
          }
        }
      }
    }
    final padding = cellSizeDegrees / 2;
    return (found.where((edgeIndex) {
      final geometry = _geometries[edgeIndex];
      final longitudeMatches =
          geometry.maxLongitude - geometry.minLongitude > 180 ||
              longitudeRanges.any(
                (range) =>
                    geometry.maxLongitude >= range.$1 - padding &&
                    geometry.minLongitude <= range.$2 + padding,
              );
      return longitudeMatches &&
          geometry.maxLatitude >= point.latitude - dLat - padding &&
          geometry.minLatitude <= point.latitude + dLat + padding;
    }).toList()
      ..sort());
  }

  static List<(double, double)> _longitudeRanges(
    double longitude,
    double radius,
  ) {
    if (radius >= 180) return const [(-180, 180)];
    final minimum = longitude - radius;
    final maximum = longitude + radius;
    if (minimum <= -180) {
      return [(minimum + 360, 180), (-180, maximum)];
    }
    if (maximum >= 180) {
      return [(minimum, 180), (-180, maximum - 360)];
    }
    return [(minimum, maximum)];
  }

  static const double _margin = 1.01;

  int _cell(double degrees) => (degrees / cellSizeDegrees).floor();

  static bool _isFinite(EdgeGeometry geometry) => geometry.coordinates.every(
        (c) =>
            c.latitude.isFinite &&
            c.longitude.isFinite &&
            c.latitude.abs() <= 90 &&
            c.longitude.abs() <= 180,
      );

  /// Walks the grid along the segment, checking neighboring cells for
  /// boundary and corner touches despite rounding.
  static int _rasteriseWrapped(
    SourceCoordinate a,
    SourceCoordinate b,
    double size,
    Set<(int, int)> keys,
  ) {
    final difference = b.longitude - a.longitude;
    if (difference.abs() == 360) {
      return _rasterise(
        a,
        SourceCoordinate(latitude: b.latitude, longitude: a.longitude),
        size,
        keys,
      );
    }
    if (difference < -180) {
      final endLongitude = b.longitude + 360;
      final fraction = (180 - a.longitude) / (endLongitude - a.longitude);
      final latitude = a.latitude + fraction * (b.latitude - a.latitude);
      return _rasterise(
            a,
            SourceCoordinate(latitude: latitude, longitude: 180),
            size,
            keys,
          ) +
          _rasterise(
            SourceCoordinate(latitude: latitude, longitude: -180),
            b,
            size,
            keys,
          );
    }
    if (difference > 180) {
      final endLongitude = b.longitude - 360;
      final fraction = (-180 - a.longitude) / (endLongitude - a.longitude);
      final latitude = a.latitude + fraction * (b.latitude - a.latitude);
      return _rasterise(
            a,
            SourceCoordinate(latitude: latitude, longitude: -180),
            size,
            keys,
          ) +
          _rasterise(
            SourceCoordinate(latitude: latitude, longitude: 180),
            b,
            size,
            keys,
          );
    }
    return _rasterise(a, b, size, keys);
  }

  static int _rasterise(
    SourceCoordinate a,
    SourceCoordinate b,
    double size,
    Set<(int, int)> keys,
  ) {
    if (a.longitude > b.longitude ||
        (a.longitude == b.longitude && a.latitude > b.latitude)) {
      final swap = a;
      a = b;
      b = swap;
    }
    final x0 = a.longitude / size, y0 = a.latitude / size;
    final x1 = b.longitude / size, y1 = b.latitude / size;
    var x = x0.floor(), y = y0.floor();
    final endX = x1.floor(), endY = y1.floor();
    final dx = x1 - x0, dy = y1 - y0;
    final stepX = dx > 0 ? 1 : -1;
    final stepY = dy > 0 ? 1 : -1;
    var visits = 0;
    while (true) {
      for (var ox = -1; ox <= 1; ox++) {
        for (var oy = -1; oy <= 1; oy++) {
          final cellX = x + ox, cellY = y + oy;
          if (_segmentTouchesCell(a, b, cellX * size, cellY * size, size)) {
            keys.add((cellX, cellY));
          }
          visits++;
        }
      }
      if (x == endX && y == endY) break;
      final tx =
          x == endX ? double.infinity : ((stepX > 0 ? x + 1 : x) - x0) / dx;
      final ty =
          y == endY ? double.infinity : ((stepY > 0 ? y + 1 : y) - y0) / dy;
      if (tx <= ty) {
        x += stepX;
      } else {
        y += stepY;
      }
    }
    return visits;
  }

  static bool _segmentTouchesCell(
    SourceCoordinate a,
    SourceCoordinate b,
    double left,
    double bottom,
    double size,
  ) {
    final pad = math.max(1e-12, math.min(size * 1e-7, 1e-9));
    final x0 = a.longitude, y0 = a.latitude;
    final dx = b.longitude - x0, dy = b.latitude - y0;
    final p = [-dx, dx, -dy, dy];
    final q = [
      x0 - (left - pad),
      (left + size + pad) - x0,
      y0 - (bottom - pad),
      (bottom + size + pad) - y0,
    ];
    var t0 = 0.0, t1 = 1.0;
    for (var i = 0; i < 4; i++) {
      if (p[i] == 0) {
        if (q[i] < 0) return false;
      } else {
        final r = q[i] / p[i];
        if (p[i] < 0) {
          if (r > t1) return false;
          if (r > t0) t0 = r;
        } else {
          if (r < t0) return false;
          if (r < t1) t1 = r;
        }
      }
    }
    return true;
  }
}
