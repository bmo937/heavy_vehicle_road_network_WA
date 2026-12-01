import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/graph_pathfinder.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/road_node.dart';
import 'package:roads_map/features/navigation/domain/routing/route_failure.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_constraints.dart';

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
}) =>
    GraphPathfinder(graph).search(
      seeds: [PathSeed(from, 0)],
      goals: [PathGoal(to, 0)],
      edgeCost: cost ?? byLength,
    );

List<String> ids(PathSearchOutcome o) => [for (final e in o.path!.edges) e.id];

void main() {
  group('generic graph constraints', () {
    final context = RoutingConstraintContext(
      selection: const NetworkSelection('fleet', 'selected'),
    );
    RoutingConstraint restriction({String? condition}) => RoutingConstraint(
          family: 'fleet',
          networks: ['selected'],
          source: 'test',
          condition: condition,
        );
    RoadGraph constrained({
      Map<String, Iterable<RoutingConstraint>> edges = const {},
      Map<GraphTurn, Iterable<RoutingConstraint>> turns = const {},
      bool detour = true,
    }) =>
        RoadGraph(
          nodes: [node('a'), node('b'), node('c'), node('d')],
          edges: [
            edge('ab', 'a', 'b', 1),
            edge('bd', 'b', 'd', 1),
            if (detour) ...[
              edge('ac', 'a', 'c', 2),
              edge('cb', 'c', 'b', 2),
            ],
          ],
          constraints: RoutingConstraints(
            edges: edges,
            turns: turns,
            validNetworks: {
              'fleet': ['selected', 'other'],
            },
          ),
        );
    PathSearchOutcome search(
      RoadGraph graph, {
      RoutingConstraintContext? permissions,
      double upperBound = double.infinity,
      bool astar = false,
    }) =>
        GraphPathfinder(graph).search(
          seeds: [const PathSeed('a', 0)],
          goals: [const PathGoal('d', 0)],
          edgeCost: byLength,
          constraintContext: permissions ?? context,
          upperBound: upperBound,
          heuristic: astar ? (n) => n.id == 'd' ? 0 : 1 : null,
        );

    test('registered permitted edges preserve costs', () {
      final result = search(constrained());
      expect(ids(result), ['ab', 'bd']);
      expect(result.path!.cost, 2);
      expect(
        ids(search(
          constrained(edges: {
            'ab': [restriction()]
          }),
          permissions: RoutingConstraintContext(
            selection: const NetworkSelection('fleet', 'other'),
          ),
        )),
        ['ab', 'bd'],
      );
    });

    test('condition permissions are an immutable query snapshot', () {
      final tokens = {'exact'};
      final permissions = RoutingConstraintContext(
        selection: context.selection,
        satisfiedConditions: tokens,
      );
      tokens.clear();
      expect(permissions.satisfiedConditions, {'exact'});
      expect(() => permissions.satisfiedConditions.clear(),
          throwsUnsupportedError);
    });

    test('blocked edge forces an alternate path or yields no route', () {
      final blocked = {
        'ab': [restriction()]
      };
      expect(ids(search(constrained(edges: blocked))), ['ac', 'cb', 'bd']);
      final graph = constrained(edges: blocked, detour: false);
      expect(search(graph).path, isNull);
      expect(
        GraphPathfinder(graph).isReachable(
          ['a'],
          {'d'},
          constraintContext: context,
        ),
        isFalse,
      );
    });

    test('turn search retains distinct arrivals at the same node', () {
      final graph = constrained(turns: {
        ('ab', 'bd'): [restriction()]
      });
      for (final astar in [false, true]) {
        final result = search(graph, astar: astar);
        expect(ids(result), ['ac', 'cb', 'bd']);
        expect(result.path!.cost, 5);
        expect(search(graph, astar: astar, upperBound: 5).path, isNull);
        expect(search(graph, astar: astar, upperBound: 6).path!.cost, 5);
      }
      expect(
        GraphPathfinder(graph).isReachable(
          ['a'],
          {'d'},
          constraintContext: context,
        ),
        isTrue,
      );
      final noDetour = constrained(
        turns: {
          ('ab', 'bd'): [restriction()]
        },
        detour: false,
      );
      expect(search(noDetour).path, isNull);
      expect(
        GraphPathfinder(noDetour).isReachable(
          ['a'],
          {'d'},
          constraintContext: context,
        ),
        isFalse,
      );
      // Starting at b has no incoming movement to prohibit.
      expect(
        GraphPathfinder(noDetour)
            .search(
              seeds: [const PathSeed('b', 0)],
              goals: [const PathGoal('d', 0)],
              edgeCost: byLength,
              constraintContext: context,
            )
            .path!
            .cost,
        1,
      );
    });

    test('conditional edges and turns require the exact condition token', () {
      for (final turn in [false, true]) {
        final condition = restriction(condition: 'verified: exact condition');
        final graph = constrained(
          edges: turn
              ? {}
              : {
                  'bd': [condition]
                },
          turns: turn
              ? {
                  ('ab', 'bd'): [condition]
                }
              : {},
          detour: false,
        );
        expect(search(graph).path, isNull);
        expect(
            search(graph,
                permissions: RoutingConstraintContext(
                  selection: context.selection,
                  satisfiedConditions: {'verified: exact condition '},
                )).path,
            isNull);
        expect(
            ids(search(graph,
                permissions: RoutingConstraintContext(
                  selection: context.selection,
                  satisfiedConditions: {'verified: exact condition'},
                ))),
            ['ab', 'bd']);
      }
    });

    test('missing or unregistered selection fails closed even at a goal', () {
      final graph = constrained();
      for (final permissions in [
        null,
        RoutingConstraintContext(
            selection: const NetworkSelection('missing', 'selected')),
        RoutingConstraintContext(
            selection: const NetworkSelection('fleet', 'missing')),
      ]) {
        expect(
          () => GraphPathfinder(graph).search(
            seeds: [const PathSeed('a', 0)],
            goals: [const PathGoal('a', 0)],
            edgeCost: byLength,
            constraintContext: permissions,
          ),
          throwsA(isA<RouteFailureException>().having(
            (e) => e.reason,
            'reason',
            RouteFailureReason.invalidRequest,
          )),
        );
        expect(
          () => GraphPathfinder(graph).isReachable(
            ['a'],
            {'a'},
            constraintContext: permissions,
          ),
          throwsA(isA<RouteFailureException>()),
        );
      }
    });

    test('seed and goal boundary turns retain viable alternatives', () {
      final graph = constrained(turns: {
        ('ab', 'bd'): [restriction()]
      });
      final result = GraphPathfinder(graph).search(
        seeds: [
          const PathSeed('b', 1, incomingEdgeId: 'ab'),
          const PathSeed('b', 4, incomingEdgeId: 'cb'),
        ],
        goals: [
          const PathGoal('b', 1, outgoingEdgeId: 'bd'),
          const PathGoal('b', 10),
        ],
        edgeCost: byLength,
        constraintContext: context,
      ).path!;
      expect(result.seedIndex, 1);
      expect(result.goalIndex, 0);
      expect(result.cost, 5);
      expect(result.edges, isEmpty);
      final alternateGoal = GraphPathfinder(graph).search(
        seeds: [const PathSeed('b', 1, incomingEdgeId: 'ab')],
        goals: [
          const PathGoal('b', 1, outgoingEdgeId: 'bd'),
          const PathGoal('b', 10),
        ],
        edgeCost: byLength,
        constraintContext: context,
      ).path!;
      expect(alternateGoal.goalIndex, 1);
      expect(alternateGoal.cost, 11);
    });

    test('blocked boundary edges cannot be used as seeds or goals', () {
      for (final blocked in ['ab', 'bd']) {
        final graph = constrained(edges: {
          blocked: [restriction()]
        });
        final result = GraphPathfinder(graph).search(
          seeds: [const PathSeed('b', 1, incomingEdgeId: 'ab')],
          goals: [const PathGoal('b', 1, outgoingEdgeId: 'bd')],
          edgeCost: byLength,
          constraintContext: context,
        );
        expect(result.path, isNull);
        expect(
          GraphPathfinder(graph).areAnchorsReachable(
            seeds: [const PathSeed('b', 0, incomingEdgeId: 'ab')],
            goals: [const PathGoal('b', 0, outgoingEdgeId: 'bd')],
            constraintContext: context,
          ),
          isFalse,
        );
      }
    });

    test('reachability preserves boundary turns and viable alternatives', () {
      final graph = constrained(turns: {
        ('ab', 'bd'): [restriction(condition: 'permit')]
      });
      final pathfinder = GraphPathfinder(graph);
      bool reachable(List<PathSeed> seeds, List<PathGoal> goals,
              [RoutingConstraintContext? permissions]) =>
          pathfinder.areAnchorsReachable(
            seeds: seeds,
            goals: goals,
            constraintContext: permissions ?? context,
          );
      const ab = PathSeed('b', 0, incomingEdgeId: 'ab');
      const cb = PathSeed('b', 0, incomingEdgeId: 'cb');
      const bd = PathGoal('b', 0, outgoingEdgeId: 'bd');
      expect(reachable([ab], [bd]), isFalse);
      expect(reachable([ab], [const PathGoal('d', 0)]), isFalse);
      expect(reachable([const PathSeed('a', 0)], [bd]), isTrue);
      expect(reachable([ab, cb], [bd]), isTrue);
      expect(reachable([ab], [bd, const PathGoal('b', 0)]), isTrue);
      expect(
        reachable(
          [ab],
          [bd],
          RoutingConstraintContext(
            selection: context.selection,
            satisfiedConditions: {'permit'},
          ),
        ),
        isTrue,
      );
      expect(
        () => reachable([const PathSeed('a', 0, incomingEdgeId: 'ab')], [bd]),
        throwsArgumentError,
      );
      expect(
        () => reachable([ab], [const PathGoal('a', 0, outgoingEdgeId: 'bd')]),
        throwsArgumentError,
      );
    });

    test('zero-cost cycles terminate and equal-cost searches are deterministic',
        () {
      final graph = RoadGraph(
        nodes: [node('a'), node('b'), node('c'), node('d')],
        edges: [
          edge('ab', 'a', 'b', 0),
          edge('ba', 'b', 'a', 0),
          edge('ac', 'a', 'c', 0),
          edge('cb', 'c', 'b', 0),
          edge('bd', 'b', 'd', 1),
        ],
        constraints: RoutingConstraints(
          turns: {
            ('ab', 'bd'): [restriction()]
          },
          validNetworks: {
            'fleet': ['selected']
          },
        ),
      );
      for (var i = 0; i < 3; i++) {
        final result = search(graph);
        expect(ids(result), ['ac', 'cb', 'bd']);
        expect(result.path!.cost, 1);
      }
    });
  });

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
    final result = GraphPathfinder(g).search(
      seeds: [const PathSeed('a', 10), const PathSeed('b', 1)],
      goals: [const PathGoal('c', 1), const PathGoal('b', 5)],
      edgeCost: byLength,
    ).path!;
    expect(result.seedIndex, 1);
    expect(result.goalIndex, 0);
    expect(result.cost, 3);
    expect([for (final e in result.edges) e.id], ['bc']);
  });

  test('irrelevant expensive duplicate goals do not overflow path costs', () {
    final graph = RoadGraph(
      nodes: [node('a'), node('b')],
      edges: [edge('ab', 'a', 'b', 1e308)],
    );
    final result = GraphPathfinder(graph).search(
      seeds: [const PathSeed('a', 0)],
      goals: [const PathGoal('b', 0), const PathGoal('b', 1e308)],
      edgeCost: byLength,
    );
    expect(result.path!.cost, 1e308);
    expect(result.path!.goalIndex, 0);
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
