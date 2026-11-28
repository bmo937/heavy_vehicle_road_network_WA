import '../road_edge.dart';
import '../source_coordinate.dart';

/// A requested coordinate projected onto the geometry of one road edge.
///
/// This is query-scoped: it never changes the graph, and it does not connect
/// the edge to any other road.
class SnappedRoadPosition {
  const SnappedRoadPosition({
    required this.requested,
    required this.coordinate,
    required this.edge,
    required this.segmentIndex,
    required this.distanceAlongEdgeMetres,
    required this.edgeLengthMetres,
    required this.snapDistanceMetres,
  });

  /// The coordinate the caller asked for.
  final SourceCoordinate requested;

  /// The nearest point on [edge]'s geometry.
  final SourceCoordinate coordinate;

  /// The edge whose geometry was selected. Its reverse twin, when the graph
  /// has one, is the same physical road section.
  final RoadEdge edge;

  /// Index of the polyline segment of [edge] holding [coordinate].
  final int segmentIndex;

  /// Geodesic distance along [edge]'s polyline from its from-node.
  final double distanceAlongEdgeMetres;

  /// Geodesic length of [edge]'s polyline.
  final double edgeLengthMetres;

  /// Distance from [requested] to [coordinate].
  final double snapDistanceMetres;

  double get fractionAlongEdge =>
      edgeLengthMetres == 0 ? 0 : distanceAlongEdgeMetres / edgeLengthMetres;

  @override
  String toString() =>
      'SnappedRoadPosition(${edge.id} '
      '@${distanceAlongEdgeMetres.toStringAsFixed(1)}m, '
      'snap ${snapDistanceMetres.toStringAsFixed(1)}m)';
}
