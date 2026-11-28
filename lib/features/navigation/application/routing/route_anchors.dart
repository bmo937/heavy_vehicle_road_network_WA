import '../../domain/road_edge.dart';
import '../../domain/routing/routing_policy.dart';
import '../../domain/routing/snapped_road_position.dart';
import 'edge_geometry.dart';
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
  }) : geometry = geometry,
       coversWholeEdge = startOffset <= 0 && endOffset >= geometry.lengthMetres,
       measuredMetres = endOffset - startOffset;

  final RoadEdge edge;

  /// Role the leg plays in the route (never [TraversalKind.fullEdge]).
  final TraversalKind kind;
  final double startOffset;
  final double endOffset;
  final EdgeGeometry geometry;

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
  RouteAnchors._(this.departures, this.arrivals, this.direct);

  factory RouteAnchors.build(
    RoadSpatialIndex index,
    SnappedRoadPosition start,
    SnappedRoadPosition destination,
  ) {
    final startSides = _sides(index, start);
    final destinationSides = _sides(index, destination);

    final departures = <AnchorLeg>[];
    for (final side in startSides) {
      departures.add(
        AnchorLeg(
          edge: side.edge,
          kind: TraversalKind.startPartial,
          startOffset: side.offset,
          endOffset: side.geometry.lengthMetres,
          geometry: side.geometry,
        ),
      );
    }
    final arrivals = <AnchorLeg>[];
    for (final side in destinationSides) {
      arrivals.add(
        AnchorLeg(
          edge: side.edge,
          kind: TraversalKind.destinationPartial,
          startOffset: 0,
          endOffset: side.offset,
          geometry: side.geometry,
        ),
      );
    }
    final direct = <AnchorLeg>[];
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
            ),
          );
        }
      }
    }
    return RouteAnchors._(departures, arrivals, direct);
  }

  /// Legs leaving the start; each finishes at its edge's to-node.
  final List<AnchorLeg> departures;

  /// Legs reaching the destination; each begins at its edge's from-node.
  final List<AnchorLeg> arrivals;

  /// Single-edge routes from start to destination.
  final List<AnchorLeg> direct;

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
      sides.add(
        _Side(
          twin,
          twinGeometry,
          (twinGeometry.lengthMetres - position.distanceAlongEdgeMetres).clamp(
            0.0,
            twinGeometry.lengthMetres,
          ),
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
