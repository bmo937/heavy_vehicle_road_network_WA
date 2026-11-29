import '../road_edge.dart';
import 'route_request.dart';

/// How much of an edge a traversal covers.
enum TraversalKind {
  /// The whole edge, from its from-node to its to-node.
  fullEdge,

  /// The tail of the edge, leaving the requested start position.
  startPartial,

  /// The head of the edge, arriving at the requested destination position.
  destinationPartial,

  /// A slice between the start and destination on the same edge.
  sameEdgePartial,
}

/// Everything a [RoutingPolicy] may use to judge one traversal of an edge.
///
/// The context is deliberately small; future routing requests (vehicle
/// configuration, selected networks, closures...) travel on [request] so the
/// search never needs to know about them.
class TraversalContext {
  const TraversalContext({
    required this.request,
    required this.kind,
    required this.traversedMetres,
  });

  final RouteRequest request;
  final TraversalKind kind;

  /// Physical distance of the edge that this traversal covers. Equals the
  /// edge's `lengthMetres` for [TraversalKind.fullEdge].
  final double traversedMetres;

  bool get isPartial => kind != TraversalKind.fullEdge;
}

/// Decides whether an edge may be used and what using it costs.
///
/// This is the only place routing semantics live. The pathfinder asks the
/// policy and never inspects edge source attributes itself, so eligibility,
/// restrictions, penalties and preferences can be added by supplying a
/// different policy without changing the search.
abstract class RoutingPolicy {
  const RoutingPolicy();

  /// Whether [edge] may be traversed in the given [context].
  bool canTraverse(RoadEdge edge, TraversalContext context);

  /// Non-negative, finite cost of traversing [context.traversedMetres] of
  /// [edge]. Only called when [canTraverse] returned true. Partial traversals
  /// must be costed for the covered distance only.
  double cost(RoadEdge edge, TraversalContext context);

  /// Lower bound on cost per metre of travel, used to scale the A* heuristic.
  ///
  /// The cost of every traversal must be at least this value times
  /// `traversedMetres`, otherwise A* may return a sub-optimal route. The
  /// default of 0 disables the heuristic (plain Dijkstra) and is always safe.
  double get minimumCostPerMetre => 0;
}

/// The default policy: every edge is traversable and costs its distance.
class DistanceRoutingPolicy extends RoutingPolicy {
  const DistanceRoutingPolicy();

  @override
  bool canTraverse(RoadEdge edge, TraversalContext context) => true;

  @override
  double cost(RoadEdge edge, TraversalContext context) =>
      context.traversedMetres;

  @override
  double get minimumCostPerMetre => 1;
}
