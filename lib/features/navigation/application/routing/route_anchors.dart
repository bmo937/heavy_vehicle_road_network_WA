import '../../domain/road_edge.dart';
import '../../domain/routing/routing_policy.dart';
import '../../domain/routing/snapped_road_position.dart';
import '../../domain/source_coordinate.dart';
import 'edge_geometry.dart';
import 'geo_math.dart';
import 'road_spatial_index.dart';

/// A stretch of one edge between two offsets measured along that edge in its
/// own direction.
class AnchorLeg {
  AnchorLeg({
    required this.edge,
    required this.kind,
    required this.startOffset,
    required this.endOffset,
    required EdgeGeometry geometry,
    required this.startCoordinate,
    required this.endCoordinate,
  })  : geometry = geometry,
        coversWholeEdge =
            startOffset <= 0 && endOffset >= geometry.lengthMetres,
        measuredMetres = _measure(
          geometry,
          startOffset,
          startCoordinate,
          endOffset,
          endCoordinate,
        );

  final RoadEdge edge;

  /// Role the leg plays in the route (never [TraversalKind.fullEdge]).
  final TraversalKind kind;
  final double startOffset;
  final double endOffset;
  final EdgeGeometry geometry;
  final SourceCoordinate startCoordinate;
  final SourceCoordinate endCoordinate;

  static double _measure(
    EdgeGeometry geometry,
    double startOffset,
    SourceCoordinate start,
    double endOffset,
    SourceCoordinate end,
  ) {
    final points = geometry.slice(startOffset, start, endOffset, end);
    var distance = 0.0;
    for (var i = 1; i < points.length; i++) {
      distance += haversineMetres(points[i - 1], points[i]);
    }
    return distance;
  }

  /// The anchor consumes the whole edge, so it is costed as a full edge.
  final bool coversWholeEdge;

  /// Geodesic polyline distance covered by the leg.
  final double measuredMetres;

  /// Traversed distance: the edge's own length when whole, else measured.
  double get distanceMetres =>
      coversWholeEdge ? edge.lengthMetres : measuredMetres;

  TraversalKind get effectiveKind =>
      coversWholeEdge ? TraversalKind.fullEdge : kind;

  /// Nothing is travelled, so no edge is actually used.
  bool get isEmpty => !coversWholeEdge && measuredMetres <= 0;
}

/// Temporary, query-scoped attachment of a start and destination to the graph.
///
/// A snapped position sits on a directed edge, but physically the same road
/// section can usually be travelled the other way too, via the edge whose
/// geometry is the exact reverse. Each end therefore has up to two options:
///
/// - the start can leave along its edge (to the edge's to-node) or along the
///   reverse twin (to the edge's from-node);
/// - the destination can be reached along its edge (from the from-node) or
///   along the reverse twin (from the to-node);
/// - if both lie on the same edge and the start is not beyond the destination
///   in the direction of travel, the route may stay on that edge.
///
/// Nothing is added to the graph, so it stays immutable and shareable.
class RouteAnchors {
  RouteAnchors._(
    this.departures,
    this.arrivals,
    this.direct,
    this.startNodeId,
    this.destinationNodeId,
  );

  factory RouteAnchors.build(
    RoadSpatialIndex index,
    SnappedRoadPosition start,
    SnappedRoadPosition destination,
  ) {
    final startSides = _sides(index, start);
    final destinationSides = _sides(index, destination);
    final startNodeId = _endpointNode(start, startSides.first.geometry);
    final destinationNodeId = _endpointNode(
      destination,
      destinationSides.first.geometry,
    );

    final departures = <AnchorLeg>[];
    for (final side in startNodeId == null ? startSides : <_Side>[]) {
      departures.add(
        AnchorLeg(
          edge: side.edge,
          kind: TraversalKind.startPartial,
          startOffset: side.offset,
          endOffset: side.geometry.lengthMetres,
          geometry: side.geometry,
          startCoordinate: start.coordinate,
          endCoordinate: side.geometry.coordinates.last,
        ),
      );
    }
    final arrivals = <AnchorLeg>[];
    for (final side
        in destinationNodeId == null ? destinationSides : <_Side>[]) {
      arrivals.add(
        AnchorLeg(
          edge: side.edge,
          kind: TraversalKind.destinationPartial,
          startOffset: 0,
          endOffset: side.offset,
          geometry: side.geometry,
          startCoordinate: side.geometry.coordinates.first,
          endCoordinate: destination.coordinate,
        ),
      );
    }
    final direct = <AnchorLeg>[];
    if (startNodeId == null || destinationNodeId == null) {
      for (final from in startSides) {
        for (final to in destinationSides) {
          if (from.edge.id == to.edge.id && from.offset <= to.offset) {
            direct.add(
              AnchorLeg(
                edge: from.edge,
                kind: TraversalKind.sameEdgePartial,
                startOffset: from.offset,
                endOffset: to.offset,
                geometry: from.geometry,
                startCoordinate: start.coordinate,
                endCoordinate: destination.coordinate,
              ),
            );
          }
        }
      }
    }
    return RouteAnchors._(
      departures,
      arrivals,
      direct,
      startNodeId,
      destinationNodeId,
    );
  }

  /// Legs leaving the start; each finishes at its edge's to-node.
  final List<AnchorLeg> departures;

  /// Legs reaching the destination; each begins at its edge's from-node.
  final List<AnchorLeg> arrivals;

  /// Single-edge routes from start to destination.
  final List<AnchorLeg> direct;

  final String? startNodeId;
  final String? destinationNodeId;

  static String? _endpointNode(
    SnappedRoadPosition position,
    EdgeGeometry geometry,
  ) {
    if (position.coordinate == geometry.coordinates.first) {
      return position.edge.fromNodeId;
    }
    if (position.coordinate == geometry.coordinates.last) {
      return position.edge.toNodeId;
    }
    return null;
  }

  /// The snapped edge, then its reverse twin when the graph has one, each with
  /// the position's offset expressed in that edge's own direction.
  static List<_Side> _sides(
    RoadSpatialIndex index,
    SnappedRoadPosition position,
  ) {
    final geometry = index.geometryOf(position.edge)!;
    final sides = [
      _Side(position.edge, geometry, position.distanceAlongEdgeMetres),
    ];
    final twin = _reverseTwin(index, position.edge, geometry);
    if (twin != null) {
      final twinGeometry = index.geometryOf(twin)!;
      final segment = twinGeometry.segmentCount - 1 - position.segmentIndex;
      sides.add(
        _Side(
          twin,
          twinGeometry,
          (twinGeometry.cumulativeMetres[segment] +
                  haversineMetres(
                    twinGeometry.coordinates[segment],
                    position.coordinate,
                  ))
              .clamp(0.0, twinGeometry.lengthMetres),
        ),
      );
    }
    return sides;
  }

  static RoadEdge? _reverseTwin(
    RoadSpatialIndex index,
    RoadEdge edge,
    EdgeGeometry geometry,
  ) {
    RoadEdge? twin;
    for (final candidate in index.graph.outgoingEdges(edge.toNodeId)) {
      if (candidate.toNodeId != edge.fromNodeId || candidate.id == edge.id) {
        continue;
      }
      final candidateGeometry = index.geometryOf(candidate);
      if (candidateGeometry == null ||
          !candidateGeometry.isReverseOf(geometry)) {
        continue;
      }
      if (twin == null || candidate.id.compareTo(twin.id) < 0) twin = candidate;
    }
    return twin;
  }
}

class _Side {
  const _Side(this.edge, this.geometry, this.offset);
  final RoadEdge edge;
  final EdgeGeometry geometry;
  final double offset;
}
