import 'dart:math' as math;

import '../../domain/road_edge.dart';
import '../../domain/road_node.dart';
import '../../domain/source_coordinate.dart';
import 'geo_math.dart';

/// Result of projecting a coordinate onto an [EdgeGeometry].
class EdgeProjection {
  const EdgeProjection({
    required this.segmentIndex,
    required this.coordinate,
    required this.offsetMetres,
    required this.distanceMetres,
  });

  final int segmentIndex;

  /// Nearest point on the polyline.
  final SourceCoordinate coordinate;

  /// Geodesic distance along the polyline from its first coordinate.
  final double offsetMetres;

  /// Distance from the projected coordinate to [coordinate].
  final double distanceMetres;
}

/// Measured polyline of one directed edge, prepared once per graph.
///
/// Cumulative lengths are computed up front so projection and slicing never
/// re-measure the geometry. Edges without Main Roads source geometry are a
/// straight line between their nodes.
class EdgeGeometry {
  EdgeGeometry._(this.coordinates, this.cumulativeMetres)
    : minLatitude = coordinates.map((c) => c.latitude).reduce(math.min),
      maxLatitude = coordinates.map((c) => c.latitude).reduce(math.max),
      minLongitude = coordinates.map((c) => c.longitude).reduce(math.min),
      maxLongitude = coordinates.map((c) => c.longitude).reduce(math.max);

  factory EdgeGeometry.forEdge(RoadEdge edge, RoadNode from, RoadNode to) {
    final coordinates =
        edge.mainRoadsSource?.geometry ??
        [
          SourceCoordinate(latitude: from.latitude, longitude: from.longitude),
          SourceCoordinate(latitude: to.latitude, longitude: to.longitude),
        ];
    final cumulative = List<double>.filled(coordinates.length, 0);
    for (var i = 1; i < coordinates.length; i++) {
      cumulative[i] =
          cumulative[i - 1] +
          haversineMetres(coordinates[i - 1], coordinates[i]);
    }
    return EdgeGeometry._(
      List.unmodifiable(coordinates),
      List.unmodifiable(cumulative),
    );
  }

  final List<SourceCoordinate> coordinates;

  /// Distance from the first coordinate to each coordinate.
  final List<double> cumulativeMetres;

  final double minLatitude;
  final double maxLatitude;
  final double minLongitude;
  final double maxLongitude;

  int get segmentCount => coordinates.length - 1;
  double get lengthMetres => cumulativeMetres.last;

  /// Whether [other] is exactly this geometry travelled backwards.
  bool isReverseOf(EdgeGeometry other) {
    if (coordinates.length != other.coordinates.length) return false;
    final last = coordinates.length - 1;
    for (var i = 0; i <= last; i++) {
      if (coordinates[i] != other.coordinates[last - i]) return false;
    }
    return true;
  }

  /// Projects [point] onto the nearest point of the polyline.
  ///
  /// Segments are compared in a local equirectangular frame around [point],
  /// which is accurate at the distances used for snapping; the reported
  /// distance is geodesic. Ties between segments go to the lowest index.
  EdgeProjection project(SourceCoordinate point) {
    final metresPerLongitude =
        metresPerDegree * math.cos(point.latitude * math.pi / 180);
    var bestSegment = 0;
    var bestT = 0.0;
    var bestSquared = double.infinity;
    for (var i = 0; i < segmentCount; i++) {
      final a = coordinates[i];
      final b = coordinates[i + 1];
      final unwrappedBLongitude =
          a.longitude + _shortestLongitudeDelta(a.longitude, b.longitude);
      final shift =
          360 *
          ((point.longitude - (a.longitude + unwrappedBLongitude) / 2) / 360)
              .round();
      final unwrappedALongitude = a.longitude + shift;
      final unwrappedB = unwrappedBLongitude + shift;
      final ax = (unwrappedALongitude - point.longitude) * metresPerLongitude;
      final ay = (a.latitude - point.latitude) * metresPerDegree;
      final dx = (unwrappedB - unwrappedALongitude) * metresPerLongitude;
      final dy = (b.latitude - a.latitude) * metresPerDegree;
      final lengthSquared = dx * dx + dy * dy;
      final t = lengthSquared == 0
          ? 0.0
          : (-(ax * dx + ay * dy) / lengthSquared).clamp(0.0, 1.0);
      final px = ax + t * dx;
      final py = ay + t * dy;
      final squared = px * px + py * py;
      if (squared < bestSquared) {
        bestSquared = squared;
        bestSegment = i;
        bestT = t;
      }
    }
    final a = coordinates[bestSegment];
    final b = coordinates[bestSegment + 1];
    final SourceCoordinate snapped;
    if (bestT <= 0) {
      snapped = a;
    } else if (bestT >= 1) {
      snapped = b;
    } else {
      snapped = SourceCoordinate(
        latitude: a.latitude + bestT * (b.latitude - a.latitude),
        longitude: _normaliseLongitude(
          a.longitude +
              bestT * _shortestLongitudeDelta(a.longitude, b.longitude),
        ),
      );
    }

    final offset = math.min(
      lengthMetres,
      cumulativeMetres[bestSegment] + haversineMetres(a, snapped),
    );
    return EdgeProjection(
      segmentIndex: bestSegment,
      coordinate: snapped,
      offsetMetres: offset,
      distanceMetres: haversineMetres(point, snapped),
    );
  }

  static double _shortestLongitudeDelta(double from, double to) {
    final delta = to - from;
    if (delta > 180) return delta - 360;
    if (delta < -180) return delta + 360;
    return delta;
  }

  static double _normaliseLongitude(double longitude) {
    if (longitude > 180) return longitude - 360;
    if (longitude < -180) return longitude + 360;
    return longitude;
  }

  /// Coordinates travelling forward from [fromOffset] to [toOffset].
  ///
  /// The given end coordinates are used verbatim so the slice starts and ends
  /// exactly at the requested points; only vertices strictly between the
  /// offsets are taken from the polyline.
  List<SourceCoordinate> slice(
    double fromOffset,
    SourceCoordinate fromCoordinate,
    double toOffset,
    SourceCoordinate toCoordinate,
  ) {
    final result = <SourceCoordinate>[fromCoordinate];
    for (var i = 0; i < coordinates.length; i++) {
      final offset = cumulativeMetres[i];
      if (offset > fromOffset && offset < toOffset) {
        result.add(coordinates[i]);
      }
    }
    result.add(toCoordinate);
    return result;
  }
}
