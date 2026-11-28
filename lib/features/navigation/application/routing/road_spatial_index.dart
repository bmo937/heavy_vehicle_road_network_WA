import 'dart:math' as math;

import '../../domain/road_edge.dart';
import '../../domain/road_graph.dart';
import '../../domain/source_coordinate.dart';
import 'edge_geometry.dart';
import 'geo_math.dart';

/// Reusable, immutable spatial index over the edge geometry of a [RoadGraph].
///
/// A uniform grid of [cellSizeDegrees] cells maps each cell to the edges whose
/// polyline passes through it (every segment is rasterised, so a long road
/// never appears in cells it does not cross). A query inspects only the cells
/// overlapping the search radius, so its cost depends on local road density,
/// not on the size of the graph.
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
    final edges = <RoadEdge>[];
    final geometries = <EdgeGeometry>[];
    final indexById = <String, int>{};
    String? issue;
    var heuristicSafe = true;
    final cells = <int, List<int>>{};
    var minX = 1 << 30, maxX = -(1 << 30), minY = 1 << 30, maxY = -(1 << 30);

    for (final edge in graph.edges) {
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
      if (edge.lengthMetres < chord - _lengthToleranceMetres) {
        heuristicSafe = false;
      }

      final edgeIndex = edges.length;
      edges.add(edge);
      geometries.add(geometry);
      indexById[edge.id] = edgeIndex;

      final edgeCells = <int>{};
      for (var i = 0; i < geometry.segmentCount; i++) {
        _rasterise(
          geometry.coordinates[i],
          geometry.coordinates[i + 1],
          cellSizeDegrees,
          edgeCells,
        );
      }
      for (final key in edgeCells) {
        cells.putIfAbsent(key, () => []).add(edgeIndex);
        final x = _cellX(key), y = _cellY(key);
        minX = math.min(minX, x);
        maxX = math.max(maxX, x);
        minY = math.min(minY, y);
        maxY = math.max(maxY, y);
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
      (minX, maxX, minY, maxY),
      issue,
      heuristicSafe,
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
  );

  /// About 1 km, so a typical snap radius touches a handful of cells.
  static const double defaultCellSizeDegrees = 0.01;

  static const double _lengthToleranceMetres = 0.01;
  static const int _offset = 1 << 20;
  static const int _stride = 1 << 21;

  final RoadGraph graph;
  final double cellSizeDegrees;
  final List<RoadEdge> _edges;
  final List<EdgeGeometry> _geometries;
  final Map<String, int> _indexById;
  final Map<int, List<int>> _cells;
  final (int, int, int, int) _cellBounds;

  /// First invariant violation found while indexing, or null.
  final String? graphIssue;

  /// Whether every edge is at least as long as the straight line between its
  /// nodes, which an admissible geographic heuristic depends on.
  final bool heuristicSafe;

  int get edgeCount => _edges.length;
  int get cellCount => _cells.length;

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
    final latLimit = math.min(89.9, point.latitude.abs() + dLat);
    final dLon =
        radiusMetres /
        (metresPerDegree * math.cos(latLimit * math.pi / 180)) *
        _margin;
    final (boundsMinX, boundsMaxX, boundsMinY, boundsMaxY) = _cellBounds;
    final minX = math.max(boundsMinX, _cell(point.longitude - dLon));
    final maxX = math.min(boundsMaxX, _cell(point.longitude + dLon));
    final minY = math.max(boundsMinY, _cell(point.latitude - dLat));
    final maxY = math.min(boundsMaxY, _cell(point.latitude + dLat));
    final found = <int>{};
    if (minX > maxX || minY > maxY) return const [];
    final rangeCells = (maxX - minX + 1) * (maxY - minY + 1);
    if (rangeCells > _cells.length) {
      for (final entry in _cells.entries) {
        final x = _cellX(entry.key), y = _cellY(entry.key);
        if (x >= minX && x <= maxX && y >= minY && y <= maxY) {
          found.addAll(entry.value);
        }
      }
    } else {
      for (var x = minX; x <= maxX; x++) {
        for (var y = minY; y <= maxY; y++) {
          final list = _cells[_key(x, y)];
          if (list != null) found.addAll(list);
        }
      }
    }
    return found.toList()..sort();
  }

  static const double _margin = 1.01;

  int _cell(double degrees) => (degrees / cellSizeDegrees).floor();

  static int _key(int x, int y) => (x + _offset) * _stride + (y + _offset);
  static int _cellX(int key) => key ~/ _stride - _offset;
  static int _cellY(int key) => key % _stride - _offset;

  static bool _isFinite(EdgeGeometry geometry) => geometry.coordinates.every(
    (c) =>
        c.latitude.isFinite &&
        c.longitude.isFinite &&
        c.latitude.abs() <= 90 &&
        c.longitude.abs() <= 180,
  );

  /// Adds the key of every cell the segment a→b passes through.
  static void _rasterise(
    SourceCoordinate a,
    SourceCoordinate b,
    double size,
    Set<int> keys,
  ) {
    final minX = (math.min(a.longitude, b.longitude) / size).floor();
    final maxX = (math.max(a.longitude, b.longitude) / size).floor();
    final minY = (math.min(a.latitude, b.latitude) / size).floor();
    final maxY = (math.max(a.latitude, b.latitude) / size).floor();
    if (minX == maxX || minY == maxY) {
      for (var x = minX; x <= maxX; x++) {
        for (var y = minY; y <= maxY; y++) {
          keys.add(_key(x, y));
        }
      }
      return;
    }
    for (var x = minX; x <= maxX; x++) {
      for (var y = minY; y <= maxY; y++) {
        if (_segmentTouchesCell(a, b, x * size, y * size, size)) {
          keys.add(_key(x, y));
        }
      }
    }
  }

  /// Liang–Barsky clip of a→b against a slightly padded cell.
  static bool _segmentTouchesCell(
    SourceCoordinate a,
    SourceCoordinate b,
    double left,
    double bottom,
    double size,
  ) {
    const pad = 1e-9;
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
