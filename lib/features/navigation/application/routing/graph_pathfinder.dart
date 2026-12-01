import '../../domain/road_edge.dart';
import '../../domain/road_graph.dart';
import '../../domain/road_node.dart';
import '../../domain/routing/route_failure.dart';

/// A node the search may start from, with the cost already incurred to reach
/// it (for example a partial first edge).
class PathSeed {
  const PathSeed(this.nodeId, this.cost);
  final String nodeId;
  final double cost;
}

/// A node the search may finish at, with the cost still to pay after it
/// (for example a partial last edge).
class PathGoal {
  const PathGoal(this.nodeId, this.cost);
  final String nodeId;
  final double cost;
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
/// come from the caller's `edgeCost` function (null means "not traversable"),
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
  }) {
    if (!graph.constraints.isEmpty) {
      throw StateError('Pathfinding does not yet support graph constraints');
    }
    final goalAt = <String, (int, double)>{};
    for (var i = 0; i < goals.length; i++) {
      _validateFiniteNonNegative(goals[i].cost, 'goal cost');
      final existing = goalAt[goals[i].nodeId];
      if (existing == null || goals[i].cost < existing.$2) {
        goalAt[goals[i].nodeId] = (i, goals[i].cost);
      }
    }

    final bestCost = <String, double>{};
    final predecessor = <String, _Predecessor>{};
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
      final known = bestCost[seed.nodeId];
      if (known != null && seed.cost >= known) continue;
      bestCost[seed.nodeId] = seed.cost;
      predecessor[seed.nodeId] = _Predecessor.seed(i);
      final estimateFromSeed = estimate(seed.nodeId);
      _validateFiniteNonNegative(estimateFromSeed, 'heuristic');
      queue.add(
        _Entry(
          _checkedAdd(seed.cost, estimateFromSeed),
          sequence++,
          seed.nodeId,
          seed.cost,
        ),
      );
    }

    var best = upperBound;
    String? bestNodeId;
    var bestGoalIndex = -1;
    var nodesExpanded = 0;
    var edgesConsidered = 0;

    while (queue.isNotEmpty) {
      final entry = queue.removeFirst();
      if (entry.cost > bestCost[entry.nodeId]!) continue;
      if (entry.estimatedTotal > best) break;
      nodesExpanded++;

      final goal = goalAt[entry.nodeId];
      if (goal != null) {
        final total = _checkedAdd(entry.cost, goal.$2);
        if (total < best) {
          best = total;
          bestNodeId = entry.nodeId;
          bestGoalIndex = goal.$1;
        }
      }

      for (final edge in graph.outgoingEdges(entry.nodeId)) {
        edgesConsidered++;
        final cost = edgeCost(edge);
        if (cost == null) continue;
        _validateFiniteNonNegative(cost, 'edge cost');
        final nextCost = _checkedAdd(entry.cost, cost);
        final known = bestCost[edge.toNodeId];
        if (known == null || nextCost < known) {
          bestCost[edge.toNodeId] = nextCost;
          predecessor[edge.toNodeId] = _Predecessor.edge(edge, entry.nodeId);
          final nodeHeuristic = estimate(edge.toNodeId);
          _validateFiniteNonNegative(nodeHeuristic, 'heuristic');
          queue.add(
            _Entry(
              _checkedAdd(nextCost, nodeHeuristic),
              sequence++,
              edge.toNodeId,
              nextCost,
            ),
          );
        } else if (nextCost == known &&
            entry.cost < known &&
            predecessor[edge.toNodeId]!.edge != null &&
            edge.id.compareTo(predecessor[edge.toNodeId]!.edge!.id) < 0) {
          // Strictly decreasing stored costs keep predecessor links acyclic.
          predecessor[edge.toNodeId] = _Predecessor.edge(edge, entry.nodeId);
        }
      }
    }

    if (bestNodeId == null) {
      return PathSearchOutcome(
        path: null,
        nodesExpanded: nodesExpanded,
        edgesConsidered: edgesConsidered,
      );
    }

    final edges = <RoadEdge>[];
    var cursor = bestNodeId;
    late int seedIndex;
    while (true) {
      final link = predecessor[cursor]!;
      if (link.edge == null) {
        seedIndex = link.seedIndex;
        break;
      }
      edges.add(link.edge!);
      cursor = link.fromNodeId!;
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
  /// ignoring costs and policy.
  bool isReachable(Iterable<String> seedNodeIds, Set<String> goalNodeIds) {
    final seen = <String>{};
    final stack = <String>[];
    for (final id in seedNodeIds) {
      if (seen.add(id)) stack.add(id);
    }
    while (stack.isNotEmpty) {
      final id = stack.removeLast();
      if (goalNodeIds.contains(id)) return true;
      for (final edge in graph.outgoingEdges(id)) {
        if (seen.add(edge.toNodeId)) stack.add(edge.toNodeId);
      }
    }
    return false;
  }
}

class _Predecessor {
  _Predecessor.seed(this.seedIndex) : edge = null, fromNodeId = null;
  _Predecessor.edge(RoadEdge this.edge, String this.fromNodeId)
    : seedIndex = -1;

  final int seedIndex;
  final RoadEdge? edge;
  final String? fromNodeId;
}

class _Entry {
  const _Entry(this.estimatedTotal, this.sequence, this.nodeId, this.cost);
  final double estimatedTotal;
  final int sequence;
  final String nodeId;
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
