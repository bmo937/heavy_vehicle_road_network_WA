import '../road_edge.dart';
import '../road_graph.dart';
import '../source_coordinate.dart';
import 'road_graph_provenance.dart';
import 'route_request.dart';
import 'routing_diagnostics.dart';
import 'routing_policy.dart';
import 'snapped_road_position.dart';

/// Part of one edge used by a route, in the edge's own direction.
class RouteLeg {
  const RouteLeg({
    required this.edge,
    required this.kind,
    required this.startOffsetMetres,
    required this.endOffsetMetres,
    required this.distanceMetres,
    required this.cost,
  });

  final RoadEdge edge;
  final TraversalKind kind;

  /// Distance along [edge] from its from-node where the leg begins and ends.
  final double startOffsetMetres;
  final double endOffsetMetres;

  /// `edge.lengthMetres` for full edges, the measured polyline distance for
  /// partial ones.
  final double distanceMetres;

  /// Cost the policy assigned to this leg.
  final double cost;

  bool get isPartial => kind != TraversalKind.fullEdge;
}

/// A successful route. All collections are unmodifiable.
class RouteResult {
  RouteResult({
    required this.request,
    required this.graph,
    required this.graphProvenance,
    required this.startPosition,
    required this.destinationPosition,
    required Iterable<RouteLeg> legs,
    required Iterable<SourceCoordinate> geometry,
    required this.distanceMetres,
    required this.cost,
    required this.diagnostics,
  })  : legs = List.unmodifiable(legs),
        geometry = List.unmodifiable(geometry);

  final RouteRequest request;

  /// The graph that was routed over; never modified by routing.
  final RoadGraph graph;

  /// Origin of [graph], when the engine was given one.
  final RoadGraphProvenance? graphProvenance;

  SourceCoordinate get requestedStart => request.start;
  SourceCoordinate get requestedDestination => request.destination;

  final SnappedRoadPosition startPosition;
  final SnappedRoadPosition destinationPosition;

  /// Ordered edge usage, including the partial first and last edges.
  final List<RouteLeg> legs;

  /// The edge of each leg, in traversal order.
  late final List<RoadEdge> edges = List.unmodifiable(
    legs.map((leg) => leg.edge),
  );

  /// Ordered coordinates following the source polylines, from the snapped
  /// start to the snapped destination, without adjacent duplicates.
  final List<SourceCoordinate> geometry;

  /// Total routed distance in metres.
  final double distanceMetres;

  /// Total cost under the request's policy.
  final double cost;

  final RoutingDiagnostics diagnostics;
}
