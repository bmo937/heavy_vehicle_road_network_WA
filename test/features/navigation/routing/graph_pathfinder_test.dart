import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/graph_pathfinder.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/road_node.dart';
import 'package:roads_map/features/navigation/domain/routing/route_failure.dart';

RoadNode node(String id, [double lon = 0]) =>
    RoadNode(id: id, latitude: 0, longitude: lon);
RoadEdge edge(String id, String from, String to, double length) =>
    RoadEdge(id: id, fromNodeId: from, toNodeId: to, lengthMetres: length);

double? byLength(RoadEdge e) => e.lengthMetres;

PathSearchOutcome run(
  RoadGraph graph,
  String from,
  String to, {
  double? Function(RoadEdge)? cost,
}) => GraphPathfinder(graph).search(
  seeds: [PathSeed(from, 0)],
  goals: [PathGoal(to, 0)],
  edgeCost: cost ?? byLength,
);

List<String> ids(PathSearchOutcome o) => [for (final e in o.path!.edges) e.id];

void main() {
  test('direct single-edge route', () {
    final g = RoadGraph(
      nodes: [node('a'), node('b')],
      edges: [edge('ab', 'a', 'b', 5)],
    );
    final outcome = run(g, 'a', 'b');
    expect(ids(outcome), ['ab']);
    expect(outcome.path!.cost, 5);
  });

  test('multi-edge route', () {
    final g = RoadGraph(
      nodes: [node('a'), node('b'), node('c'), node('d')],
      edges: [
        edge('ab', 'a', 'b', 1),
        edge('bc', 'b', 'c', 2),
        edge('cd', 'c', 'd', 3),
      ],
    );
    final outcome = run(g, 'a', 'd');
    expect(ids(outcome), ['ab', 'bc', 'cd']);
    expect(outcome.path!.cost, 6);
  });

  test('branching intersection picks the branch that reaches the goal', () {
    final g = RoadGraph(
      nodes: [node('a'), node('b'), node('c'), node('d'), node('e')],
      edges: [
        edge('ab', 'a', 'b', 1),
        edge('bc', 'b', 'c', 1), // dead end
        edge('bd', 'b', 'd', 4),
        edge('de', 'd', 'e', 1),
      ],
    );
    expect(ids(run(g, 'a', 'e')), ['ab', 'bd', 'de']);
  });

  test('selects the shortest path, not the fewest edges', () {
    final g = RoadGraph(
      nodes: [node('a'), node('b'), node('c')],
      edges: [
        edge('ac', 'a', 'c', 10),
        edge('ab', 'a', 'b', 3),
        edge('bc', 'b', 'c', 3),
      ],
    );
    final outcome = run(g, 'a', 'c');
    expect(ids(outcome), ['ab', 'bc']);
    expect(outcome.path!.cost, 6);
  });

  test('respects edge direction', () {
    final g = RoadGraph(
      nodes: [node('a'), node('b')],
      edges: [edge('ab', 'a', 'b', 1)],
    );
    expect(run(g, 'a', 'b').path, isNotNull);
    expect(run(g, 'b', 'a').path, isNull);
  });

  test('disconnected components and policy-blocked edges yield no path', () {
    final g = RoadGraph(
      nodes: [node('a'), node('b'), node('c'), node('d')],
      edges: [edge('ab', 'a', 'b', 1), edge('cd', 'c', 'd', 1)],
    );
    final pathfinder = GraphPathfinder(g);
    expect(run(g, 'a', 'd').path, isNull);
    expect(pathfinder.isReachable(['a'], {'d'}), isFalse);
    expect(pathfinder.isReachable(['a'], {'b'}), isTrue);
    expect(run(g, 'a', 'b', cost: (e) => null).path, isNull);
  });

  test('upper bound prunes paths that are not cheaper', () {
    final g = RoadGraph(
      nodes: [node('a'), node('b')],
      edges: [edge('ab', 'a', 'b', 5)],
    );
    final search = GraphPathfinder(g).search(
      seeds: [const PathSeed('a', 0)],
      goals: [const PathGoal('b', 0)],
      edgeCost: byLength,
      upperBound: 5,
    );
    expect(search.path, isNull);
  });

  test('seed and goal costs are included and the cheapest pairing wins', () {
    final g = RoadGraph(
      nodes: [node('a'), node('b'), node('c')],
      edges: [edge('ab', 'a', 'b', 1), edge('bc', 'b', 'c', 1)],
    );
    final result = GraphPathfinder(g)
        .search(
          seeds: [const PathSeed('a', 10), const PathSeed('b', 1)],
          goals: [const PathGoal('c', 1), const PathGoal('b', 5)],
          edgeCost: byLength,
        )
        .path!;
    expect(result.seedIndex, 1);
    expect(result.goalIndex, 0);
    expect(result.cost, 3);
    expect([for (final e in result.edges) e.id], ['bc']);
  });

  test('equal-cost alternatives resolve deterministically by edge id', () {
    List<RoadEdge> diamond() => [
      edge('a-z-d', 'a', 'z', 1),
      edge('z-d', 'z', 'd', 1),
      edge('a-m-d', 'a', 'm', 1),
      edge('m-d', 'm', 'd', 1),
    ];
    for (final edges in [diamond(), diamond().reversed.toList()]) {
      final g = RoadGraph(
        nodes: [node('a'), node('m'), node('z'), node('d')],
        edges: edges,
      );
      // The final hop into d ties between m-d and z-d: the smaller id wins.
      expect(ids(run(g, 'a', 'd')), ['a-m-d', 'm-d']);
    }
  });

  test('strict cost improvements are preserved at arbitrary finite scales', () {
    final g = RoadGraph(
      nodes: [node('start'), node('mid'), node('goal')],
      edges: [
        edge('a-direct', 'start', 'goal', 1),
        edge('b-mid', 'start', 'mid', 1),
        edge('z-goal', 'mid', 'goal', 1),
      ],
    );
    for (final scale in [1.0, 1e10]) {
      final result = run(
        g,
        'start',
        'goal',
        cost: (e) => switch (e.id) {
          'a-direct' => 8e-10 * scale,
          'b-mid' || 'z-goal' => 1e-10 * scale,
          _ => null,
        },
      );
      expect(ids(result), ['b-mid', 'z-goal']);
      expect(result.path!.cost, 2e-10 * scale);
    }
  });

  test('zero-cost edges remain traversable without predecessor cycles', () {
    final g = RoadGraph(
      nodes: [node('start'), node('mid'), node('goal')],
      edges: [
        edge('a-zero', 'start', 'mid', 0),
        edge('b-zero', 'mid', 'start', 0),
        edge('z-goal', 'mid', 'goal', 1),
      ],
    );
    final result = run(g, 'start', 'goal');
    expect(ids(result), ['a-zero', 'z-goal']);
    expect(result.path!.cost, 1);
  });

  test('unrepresentable accumulated costs are rejected', () {
    final g = RoadGraph(
      nodes: [node('start'), node('mid'), node('goal')],
      edges: [
        edge('large-1', 'start', 'mid', 1),
        edge('large-2', 'mid', 'goal', 1),
      ],
    );
    expect(
      () => run(
        g,
        'start',
        'goal',
        cost: (_) => 1e308,
      ),
      throwsA(isA<RouteFailureException>()),
    );
  });

  test('A* processes equal estimates to resolve final-edge ties', () {
    final edges = [
      edge('z-direct', 's', 'goal', 2),
      edge('a-mid', 's', 'mid', 1),
      edge('a-goal', 'mid', 'goal', 1),
    ];
    for (final order in [edges, edges.reversed.toList()]) {
      final graph = RoadGraph(
        nodes: [node('s'), node('mid'), node('goal')],
        edges: order,
      );
      final result = GraphPathfinder(graph).search(
        seeds: [const PathSeed('s', 0)],
        goals: [const PathGoal('goal', 0)],
        edgeCost: byLength,
        heuristic: (n) => n.id == 's' ? 2 : (n.id == 'mid' ? 1 : 0),
      );
      expect(ids(result), ['a-mid', 'a-goal']);
      expect(result.path!.cost, 2);
      final bounded = GraphPathfinder(graph).search(
        seeds: [const PathSeed('s', 0)],
        goals: [const PathGoal('goal', 0)],
        edgeCost: byLength,
        heuristic: (n) => n.id == 's' ? 2 : (n.id == 'mid' ? 1 : 0),
        upperBound: 2,
      );
      expect(bounded.path, isNull);
    }
  });

  test('near-zero tie cannot create a predecessor cycle', () {
    final g = RoadGraph(
      nodes: [node('s'), node('a'), node('b'), node('goal')],
      edges: [
        edge('s-a', 's', 'a', 0),
        edge('z-a-b', 'a', 'b', 0),
        edge('a-b-a', 'b', 'a', 5e-10),
        edge('b-goal', 'b', 'goal', 1),
      ],
    );
    final result = run(g, 's', 'goal');
    expect(ids(result), ['s-a', 'z-a-b', 'b-goal']);
    expect(result.path!.cost, 1);
  });

  test('A* with an admissible heuristic expands fewer nodes than Dijkstra', () {
    // Long chain of nodes eastwards with a branch going the wrong way.
    final nodes = [
      for (var i = 0; i <= 50; i++) node('n$i', i * 0.001),
      for (var i = 1; i <= 50; i++) node('w$i', -i * 0.001),
    ];
    final edges = <RoadEdge>[
      for (var i = 0; i < 50; i++) edge('e$i', 'n$i', 'n${i + 1}', 111),
      edge('w-start', 'n0', 'w1', 111),
      for (var i = 1; i < 50; i++) edge('w$i', 'w$i', 'w${i + 1}', 111),
    ];
    final g = RoadGraph(nodes: nodes, edges: edges);
    final goalLon = g.nodeById('n50')!.longitude;
    final astar = GraphPathfinder(g).search(
      seeds: [const PathSeed('n0', 0)],
      goals: [const PathGoal('n50', 0)],
      edgeCost: byLength,
      heuristic: (n) => (goalLon - n.longitude).abs() * 111000,
    );
    final dijkstra = run(g, 'n0', 'n50');
    expect(astar.path!.cost, dijkstra.path!.cost);
    expect(astar.nodesExpanded, lessThan(dijkstra.nodesExpanded));
  });
}
