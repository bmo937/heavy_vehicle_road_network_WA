import '../../domain/routing/snapped_road_position.dart';
import '../../domain/source_coordinate.dart';
import 'road_spatial_index.dart';

/// Outcome of matching one coordinate to the road network.
class SnapAttempt {
  const SnapAttempt({
    required this.candidateCount,
    this.position,
    this.nearestDistanceMetres,
  });

  /// Edges the spatial index offered for projection.
  final int candidateCount;

  /// The selected position, or null if no road lies within the maximum
  /// distance.
  final SnappedRoadPosition? position;

  /// Distance to the nearest projected road even if it was too far; null when
  /// there were no candidates.
  final double? nearestDistanceMetres;
}

/// Finds the nearest point on actual edge geometry for a coordinate.
///
/// Snapping is a query-time operation on the original polylines. It is not
/// topology snapping: it never joins one road to another.
class RoadPositionSnapper {
  const RoadPositionSnapper(this.index);

  final RoadSpatialIndex index;

  /// Distances closer than this are treated as equal and broken by edge id,
  /// then segment index.
  static const double tieToleranceMetres = 1e-6;

  SnapAttempt snap(
    SourceCoordinate point, {
    required double maxDistanceMetres,
  }) {
    final candidates = index.candidateEdges(point, maxDistanceMetres);
    final positions = <SnappedRoadPosition>[];
    double? nearest;
    for (final edgeIndex in candidates) {
      final edge = index.edgeAt(edgeIndex);
      final geometry = index.geometryAt(edgeIndex);
      final projection = geometry.project(point);
      if (nearest == null || projection.distanceMetres < nearest) {
        nearest = projection.distanceMetres;
      }
      if (projection.distanceMetres > maxDistanceMetres) continue;
      final position = SnappedRoadPosition(
        requested: point,
        coordinate: projection.coordinate,
        edge: edge,
        segmentIndex: projection.segmentIndex,
        distanceAlongEdgeMetres: projection.offsetMetres,
        edgeLengthMetres: geometry.lengthMetres,
        snapDistanceMetres: projection.distanceMetres,
      );
      positions.add(position);
    }
    SnappedRoadPosition? best;
    for (final position in positions) {
      if (position.snapDistanceMetres > nearest! + tieToleranceMetres) {
        continue;
      }
      if (best == null || _isBetter(position, best)) best = position;
    }
    return SnapAttempt(
      candidateCount: candidates.length,
      position: best,
      nearestDistanceMetres: nearest,
    );
  }

  static bool _isBetter(SnappedRoadPosition a, SnappedRoadPosition b) {
    final byId = a.edge.id.compareTo(b.edge.id);
    if (byId != 0) return byId < 0;
    return a.segmentIndex < b.segmentIndex;
  }
}
