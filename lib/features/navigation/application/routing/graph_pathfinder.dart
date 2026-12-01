import '../../domain/road_edge.dart';
import '../../domain/road_graph.dart';
import '../../domain/road_node.dart';
import '../../domain/routing/route_failure.dart';
import '../../domain/routing/routing_constraints.dart';

/// A node the search may start from, with the cost already incurred to reach
/// it (for example a partial first edge).
class PathSeed {
  const PathSeed(this.nodeId, this.cost, {this.incomingEdgeId});
  final String nodeId;
  final double cost;

  /// Already traversed edge ending at this node, if any. Not reconstructed.
  final String? incomingEdgeId;
}

/// A node the search may finish at, with the cost still to pay after it
/// (for example a partial last edge).
class PathGoal {
  const PathGoal(this.nodeId, this.cost, {this.outgoingEdgeId});
  final String nodeId;
  final double cost;

  /// Edge still to traverse from this node, if any. Not reconstructed.
  final String? outgoingEdgeId;
}

/// Cheapest path found between a seed and a goal.
class PathSearchResult {
  const PathSearchResult({
    required this.seedIndex,
    required this.goalIndex,
    required this.cost,
    required this.edges,
  });

  /// Positions in the seed and goal lists given to the search.
  final int seedIndex;
  final int goalIndex;

  /// Seed cost + edge costs + goal cost.
  final double cost;

  /// Edges travelled between the seed and goal nodes; empty if they coincide.
  final List<RoadEdge> edges;
}

class PathSearchOutcome {
  const PathSearchOutcome({
    required this.path,
    required this.nodesExpanded,
    required this.edgesConsidered,
  });

  /// Null when no path cheaper than the upper bound exists.
  final PathSearchResult? path;
  final int nodesExpanded;
  final int edgesConsidered;
}

/// A* / Dijkstra shortest-path search over the directed edges of a
/// [RoadGraph].
///
/// The search knows nothing about road attributes. Edge admissibility and cost
/// come from the graph constraints and the caller's `edgeCost` function
/// (null means "not traversable"),
/// and the optional `heuristic` must never overestimate the remaining cost.
/// Without a heuristic this is Dijkstra.
///
/// Determinism: the queue orders by estimated total cost then by insertion
/// order, edges are relaxed in the graph's outgoing order, and equal-cost
/// predecessors are resolved in favour of the lexicographically smaller edge
/// id, so identical inputs always give the same path.
class GraphPathfinder {
  const GraphPathfinder(this.graph);

  final RoadGraph graph;

  PathSearchOutcome search({
    required List<PathSeed> seeds,
    required List<PathGoal> goals,
    required double? Function(RoadEdge edge) edgeCost,
    double Function(RoadNode node)? heuristic,
    double upperBound = double.infinity,
    RoutingConstraintContext? constraintContext,
  }) {
    validateConstraintContext(constraintContext);
    final goalAt = <String, List<int>>{};
    for (var i = 0; i < goals.length; i++) {
      _validateFiniteNonNegative(goals[i].cost, 'goal cost');
      _validateBoundaryEdge(goals[i].outgoingEdgeId, goals[i].nodeId, false);
      goalAt.putIfAbsent(goals[i].nodeId, () => []).add(i);
    }

    final bestCost = <_State, double>{};
    final predecessor = <_State, _Predecessor>{};
    final queue = _MinHeap();
    var sequence = 0;

    double estimate(String nodeId) {
      if (heuristic == null) return 0;
      final node = graph.nodeById(nodeId);
      return node == null ? 0 : heuristic(node);
    }

    for (var i = 0; i < seeds.length; i++) {
      final seed = seeds[i];
      _validateFiniteNonNegative(seed.cost, 'seed cost');
      _validateBoundaryEdge(seed.incomingEdgeId, seed.nodeId, true);
      if (seed.incomingEdgeId != null &&
          !_canTraverseEdge(seed.incomingEdgeId!, constraintContext)) {
        continue;
      }
      final state = _state(seed.nodeId, seed.incomingEdgeId);
      final known = bestCost[state];
      if (known != null && seed.cost >= known) continue;
      bestCost[state] = seed.cost;
      predecessor[state] = _Predecessor.seed(i);
      final estimateFromSeed = estimate(seed.nodeId);
      _validateFiniteNonNegative(estimateFromSeed, 'heuristic');
      queue.add(
        _Entry(
          _checkedAdd(seed.cost, estimateFromSeed),
          sequence++,
          state,
          seed.cost,
        ),
      );
    }

    var best = upperBound;
    _State? bestState;
    var bestGoalIndex = -1;
    var nodesExpanded = 0;
    var edgesConsidered = 0;

    while (queue.isNotEmpty) {
      final entry = queue.removeFirst();
      if (entry.cost > bestCost[entry.state]!) continue;
      if (entry.estimatedTotal > best) break;
      nodesExpanded++;

      int? eligibleGoalIndex;
      for (final goalIndex in goalAt[entry.state.$1] ?? const <int>[]) {
        final outgoing = goals[goalIndex].outgoingEdgeId;
        if (outgoing != null &&
            (!_canTraverseEdge(outgoing, constraintContext) ||
                !_canTraverseTurn(
                    entry.state.$2, outgoing, constraintContext))) {
          continue;
        }
        if (eligibleGoalIndex == null ||
            goals[goalIndex].cost < goals[eligibleGoalIndex].cost) {
          eligibleGoalIndex = goalIndex;
        }
      }
      if (eligibleGoalIndex != null) {
        final total = _checkedAdd(entry.cost, goals[eligibleGoalIndex].cost);
        final previousEdge =
            bestState == null ? null : predecessor[bestState]?.edge;
        final currentEdge = predecessor[entry.state]?.edge;
        if (total < best ||
            (total == best &&
                bestState != null &&
                eligibleGoalIndex == bestGoalIndex &&
                currentEdge != null &&
                previousEdge != null &&
                currentEdge.id.compareTo(previousEdge.id) < 0)) {
          best = total;
          bestState = entry.state;
          bestGoalIndex = eligibleGoalIndex;
        }
      }

      for (final edge in graph.outgoingEdges(entry.state.$1)) {
        edgesConsidered++;
        if (!_canTraverseEdge(edge.id, constraintContext) ||
            !_canTraverseTurn(entry.state.$2, edge.id, constraintContext)) {
          continue;
        }
        final cost = edgeCost(edge);
        if (cost == null) continue;
        _validateFiniteNonNegative(cost, 'edge cost');
        final nextCost = _checkedAdd(entry.cost, cost);
        final nextState = _state(edge.toNodeId, edge.id);
        final known = bestCost[nextState];
        if (known == null || nextCost < known) {
          bestCost[nextState] = nextCost;
          predecessor[nextState] = _Predecessor.edge(edge, entry.state);
          final nodeHeuristic = estimate(edge.toNodeId);
          _validateFiniteNonNegative(nodeHeuristic, 'heuristic');
          queue.add(
            _Entry(
              _checkedAdd(nextCost, nodeHeuristic),
              sequence++,
              nextState,
              nextCost,
            ),
          );
        } else if (nextCost == known &&
            entry.cost < known &&
            predecessor[nextState]!.edge != null &&
            edge.id.compareTo(predecessor[nextState]!.edge!.id) < 0) {
          // Strictly decreasing stored costs keep predecessor links acyclic.
          predecessor[nextState] = _Predecessor.edge(edge, entry.state);
        }
      }
    }

    if (bestState == null) {
      return PathSearchOutcome(
        path: null,
        nodesExpanded: nodesExpanded,
        edgesConsidered: edgesConsidered,
      );
    }

    final edges = <RoadEdge>[];
    var cursor = bestState;
    late int seedIndex;
    while (true) {
      final link = predecessor[cursor]!;
      if (link.edge == null) {
        seedIndex = link.seedIndex;
        break;
      }
      edges.add(link.edge!);
      cursor = link.fromState!;
    }
    return PathSearchOutcome(
      path: PathSearchResult(
        seedIndex: seedIndex,
        goalIndex: bestGoalIndex,
        cost: best,
        edges: List.unmodifiable(edges.reversed),
      ),
      nodesExpanded: nodesExpanded,
      edgesConsidered: edgesConsidered,
    );
  }

  /// Constrained graphs require a registered selection, even for empty paths.
  void validateConstraintContext(RoutingConstraintContext? context) {
    if (context == null && graph.constraints.isEmpty) return;
    if (context == null ||
        !graph.constraints.isValidSelection(context.selection)) {
      throw const RouteFailureException(
        RouteFailureReason.invalidRequest,
        'Routing requires a registered network selection',
      );
    }
  }

  _State _state(String nodeId, String? incomingEdgeId) =>
      (nodeId, graph.constraints.turns.isEmpty ? null : incomingEdgeId);

  bool _canTraverseEdge(String edgeId, RoutingConstraintContext? context) =>
      context == null ||
      graph.canTraverseEdge(
        edgeId,
        context.selection,
        satisfiedConditions: context.satisfiedConditions,
      );

  bool _canTraverseTurn(
    String? incoming,
    String outgoing,
    RoutingConstraintContext? context,
  ) =>
      incoming == null ||
      context == null ||
      graph.canTraverseTurn(
        (incoming, outgoing),
        context.selection,
        satisfiedConditions: context.satisfiedConditions,
      );

  void _validateBoundaryEdge(String? edgeId, String nodeId, bool incoming) {
    if (edgeId == null) return;
    final edge = graph.edgeById(edgeId);
    if (edge == null ||
        (incoming ? edge.toNodeId : edge.fromNodeId) != nodeId) {
      throw ArgumentError('Boundary edge must connect to its seed or goal');
    }
  }

  static void _validateFiniteNonNegative(double value, String label) {
    if (!value.isFinite || value < 0) {
      throw RouteFailureException(
        RouteFailureReason.invalidPolicy,
        'Path $label must be finite and non-negative, got $value',
      );
    }
  }

  static double _checkedAdd(double a, double b) {
    final sum = a + b;
    if (!sum.isFinite || (a > 0 && b > 0 && sum == a)) {
      throw RouteFailureException(
        RouteFailureReason.invalidPolicy,
        'Accumulated path cost is not representable as a finite double',
      );
    }
    return sum;
  }

  /// Whether any goal is reachable from any seed along directed edges,
  /// ignoring costs and policy but respecting graph constraints.
  bool isReachable(
    Iterable<String> seedNodeIds,
    Set<String> goalNodeIds, {
    RoutingConstraintContext? constraintContext,
  }) =>
      areAnchorsReachable(
        seeds: seedNodeIds.map((id) => PathSeed(id, 0)),
        goals: goalNodeIds.map((id) => PathGoal(id, 0)),
        constraintContext: constraintContext,
      );

  /// As [isReachable], retaining the edges used at partial endpoints.
  bool areAnchorsReachable({
    required Iterable<PathSeed> seeds,
    required Iterable<PathGoal> goals,
    RoutingConstraintContext? constraintContext,
  }) {
    validateConstraintContext(constraintContext);
    final goalAt = <String, List<PathGoal>>{};
    for (final goal in goals) {
      _validateBoundaryEdge(goal.outgoingEdgeId, goal.nodeId, false);
      goalAt.putIfAbsent(goal.nodeId, () => []).add(goal);
    }
    final seen = <_State>{};
    final stack = <_State>[];
    for (final seed in seeds) {
      _validateBoundaryEdge(seed.incomingEdgeId, seed.nodeId, true);
      if (seed.incomingEdgeId != null &&
          !_canTraverseEdge(seed.incomingEdgeId!, constraintContext)) {
        continue;
      }
      final state = _state(seed.nodeId, seed.incomingEdgeId);
      if (seen.add(state)) stack.add(state);
    }
    while (stack.isNotEmpty) {
      final state = stack.removeLast();
      for (final goal in goalAt[state.$1] ?? const <PathGoal>[]) {
        final outgoing = goal.outgoingEdgeId;
        if (outgoing == null ||
            (_canTraverseEdge(outgoing, constraintContext) &&
                _canTraverseTurn(state.$2, outgoing, constraintContext))) {
          return true;
        }
      }
      for (final edge in graph.outgoingEdges(state.$1)) {
        if (!_canTraverseEdge(edge.id, constraintContext) ||
            !_canTraverseTurn(state.$2, edge.id, constraintContext)) {
          continue;
        }
        final next = _state(edge.toNodeId, edge.id);
        if (seen.add(next)) stack.add(next);
      }
    }
    return false;
  }
}

typedef _State = (String nodeId, String? incomingEdgeId);

class _Predecessor {
  _Predecessor.seed(this.seedIndex)
      : edge = null,
        fromState = null;
  _Predecessor.edge(RoadEdge this.edge, _State this.fromState) : seedIndex = -1;

  final int seedIndex;
  final RoadEdge? edge;
  final _State? fromState;
}

class _Entry {
  const _Entry(this.estimatedTotal, this.sequence, this.state, this.cost);
  final double estimatedTotal;
  final int sequence;
  final _State state;
  final double cost;
}

/// Binary min-heap ordered by estimated total cost, then insertion order.
class _MinHeap {
  final List<_Entry> _items = [];

  bool get isNotEmpty => _items.isNotEmpty;

  static bool _less(_Entry a, _Entry b) =>
      a.estimatedTotal < b.estimatedTotal ||
      (a.estimatedTotal == b.estimatedTotal && a.sequence < b.sequence);

  void add(_Entry entry) {
    _items.add(entry);
    var i = _items.length - 1;
    while (i > 0) {
      final parent = (i - 1) >> 1;
      if (!_less(_items[i], _items[parent])) break;
      final tmp = _items[i];
      _items[i] = _items[parent];
      _items[parent] = tmp;
      i = parent;
    }
  }

  _Entry removeFirst() {
    final first = _items.first;
    final last = _items.removeLast();
    if (_items.isNotEmpty) {
      _items[0] = last;
      var i = 0;
      while (true) {
        final left = 2 * i + 1, right = left + 1;
        var smallest = i;
        if (left < _items.length && _less(_items[left], _items[smallest])) {
          smallest = left;
        }
        if (right < _items.length && _less(_items[right], _items[smallest])) {
          smallest = right;
        }
        if (smallest == i) break;
        final tmp = _items[i];
        _items[i] = _items[smallest];
        _items[smallest] = tmp;
        i = smallest;
      }
    }
    return first;
  }
}
