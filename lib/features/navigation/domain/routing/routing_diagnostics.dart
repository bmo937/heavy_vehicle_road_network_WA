/// Outcome of matching one coordinate to the road network.
class SnapDiagnostics {
  const SnapDiagnostics({
    required this.candidateEdgesConsidered,
    this.snapDistanceMetres,
  });

  /// Edges returned by the spatial index for this coordinate.
  final int candidateEdgesConsidered;

  /// Distance to the selected position; null if nothing was selected.
  final double? snapDistanceMetres;
}

/// Lightweight, deterministic measurements of one routing query. These are
/// observations only and never influence the route.
class RoutingDiagnostics {
  const RoutingDiagnostics({
    required this.startSnap,
    required this.destinationSnap,
    this.nodesExpanded = 0,
    this.edgesConsidered = 0,
    this.heuristicEnabled = false,
    this.usedSameEdgeRoute = false,
    this.routedDistanceMetres,
    this.routeCost,
  });

  final SnapDiagnostics startSnap;
  final SnapDiagnostics destinationSnap;

  /// Nodes settled by the path search.
  final int nodesExpanded;

  /// Outgoing edges examined by the path search, including rejected ones.
  final int edgesConsidered;

  /// Whether the A* heuristic was applied (false means Dijkstra).
  final bool heuristicEnabled;

  /// Whether the route lies entirely on one edge and needed no search result.
  final bool usedSameEdgeRoute;

  /// Null when the route failed.
  final double? routedDistanceMetres;
  final double? routeCost;
}
