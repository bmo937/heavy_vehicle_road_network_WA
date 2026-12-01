import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/graph_pathfinder.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_constraints.dart';
import 'package:roads_map/features/navigation/source/main_roads/exact_topology_road_graph_compiler.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_segment.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_road_graph_loader.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_graph_constraints.dart';

import 'exact_topology_road_graph_compiler_test.dart' as roads;
import 'tandem_drive_constraints_test.dart' as fixtures;

void main() {
  const compiler = ExactTopologyRoadGraphCompiler();
  MainRoadsNetworkSegment withMax(MainRoadsNetworkSegment s, int max) =>
      MainRoadsNetworkSegment(
        globalId: s.globalId,
        objectId: s.objectId,
        road: s.road,
        roadName: s.roadName,
        routeNeId: s.routeNeId,
        startSlk: s.startSlk,
        endSlk: s.endSlk,
        startTrueDist: s.startTrueDist,
        endTrueDist: s.endTrueDist,
        networkType: s.networkType,
        networkCategory: s.networkCategory,
        maxNetwork: max,
        parts: s.parts,
      );
  final segments = [
    roads.segment('a', [
      [roads.c(115, -32), roads.c(116, -32)],
    ]),
    withMax(
        roads.segment('b', [
          [roads.c(116, -32), roads.c(117, -32)],
        ]),
        10),
  ];
  final contract = fixtures.batches({}).first.sourceContract;
  const a = 'a:p0:v0-1:f';
  const b = 'b:p0:v0-1:f';
  const reverseA = 'a:p0:v0-1:r';
  const turn = (a, b);
  NetworkSelection network(int n) => NetworkSelection(tandemDriveFamily, '$n');

  test('road membership and Network 1 exclusions are independent', () {
    final graph = compiler.compile(
      segments,
      constraints: TandemDriveGraphConstraints(
        network1ExcludedFeatureIds: ['a'],
        constraints: fixtures.compile({}, {}),
        roadSourceContract: contract,
        bridgeEdges: {},
        intersectionTurns: {},
      ),
    );
    expect(graph.canTraverseEdge(a, network(1)), isFalse);
    expect(graph.canTraverseEdge(reverseA, network(1)), isFalse);
    expect(graph.canTraverseEdge(b, network(1)), isTrue);
    expect(graph.canTraverseEdge(a, network(2)), isFalse);
    expect(graph.canTraverseEdge(b, network(2)), isTrue);
    expect(
      graph.canTraverseEdge(a, const NetworkSelection('another-family', '1')),
      isTrue,
    );
    expect(graph.canTraverseEdge('missing', network(1)), isFalse);
    expect(
      graph.canTraverseEdge(b, const NetworkSelection(tandemDriveFamily, '11')),
      isFalse,
    );
    expect(
      graph.canTraverseTurn(
          turn, const NetworkSelection(tandemDriveFamily, '02')),
      isFalse,
    );
    expect(() => RoutingEngine(graph), throwsArgumentError);
    expect(
      () => GraphPathfinder(graph).search(
        seeds: [],
        goals: [],
        edgeCost: (_) => 1,
      ),
      throwsStateError,
    );
  });

  test('bridges and turns retain explicit membership and source records', () {
    final parsed = fixtures.compile(
      {
        3: [fixtures.bridge(3, condition: '')],
        4: [fixtures.bridge(4, condition: '')]
      },
      {
        2: [fixtures.restriction(2, 'No left turn')],
        3: [fixtures.restriction(3, 'No left turn')]
      },
    );
    final bridge = parsed.bridges.single;
    final restriction = parsed.intersectionRestrictions.single;
    final graph = compiler.compile(
      segments,
      constraints: TandemDriveGraphConstraints(
        network1ExcludedFeatureIds: [],
        constraints: parsed,
        roadSourceContract: contract,
        bridgeEdges: {
          bridge: [b]
        },
        intersectionTurns: {
          restriction: [turn]
        },
      ),
    );
    final attachedBridge = graph.constraints.edges[b]!.last;
    expect(attachedBridge.source, same(bridge));
    expect(attachedBridge.networks, {'3', '4'});
    expect(attachedBridge.allows(network(2), {}), isTrue);
    expect(attachedBridge.allows(network(3), {}), isFalse);
    expect(attachedBridge.allows(network(4), {}), isFalse);
    expect(attachedBridge.allows(network(5), {}), isTrue);
    expect(graph.canTraverseEdge(b, network(2)), isTrue);
    expect(graph.canTraverseEdge(b, network(3)), isFalse);
    expect(graph.canTraverseEdge(b, network(5)), isTrue);
    expect(graph.canTraverseTurn(turn, network(1)), isTrue);
    expect(graph.canTraverseTurn(turn, network(2)), isFalse);
    expect(graph.canTraverseTurn(turn, network(3)), isFalse);
    expect(graph.canTraverseTurn(turn, network(4)), isTrue);
    expect(graph.canTraverseTurn((b, a), network(2)), isFalse);
    expect(graph.constraints.turns[turn]!.single.source, same(restriction));
  });

  test('conditional bridge requires explicit approval for that bridge', () {
    final parsed = fixtures.compile({
      2: [fixtures.bridge(2)]
    }, {});
    final bridge = parsed.bridges.single;
    final graph = compiler.compile(
      segments,
      constraints: TandemDriveGraphConstraints(
        network1ExcludedFeatureIds: [],
        constraints: parsed,
        roadSourceContract: contract,
        bridgeEdges: {
          bridge: [b]
        },
        intersectionTurns: {},
      ),
    );
    final condition = graph.constraints.edges[b]!.last;
    expect(condition.allows(network(2), {}), isFalse);
    expect(condition.allows(network(2), {'unrelated'}), isFalse);
    expect(
      condition.allows(network(2), {
        TandemDriveGraphConstraints.bridgeCondition(bridge),
      }),
      isTrue,
    );
    expect(condition.allows(network(3), {}), isTrue);
    expect(graph.canTraverseEdge(b, network(2)), isFalse);
    expect(
      graph.canTraverseEdge(
        b,
        network(2),
        satisfiedConditions: {
          TandemDriveGraphConstraints.bridgeCondition(bridge)
        },
      ),
      isTrue,
    );
  });

  test('rejects missing mappings, invalid turns and CRS mismatches', () {
    final parsed = fixtures.compile({}, {
      2: [fixtures.restriction(2, 'No turn')],
    });
    final restriction = parsed.intersectionRestrictions.single;
    TandemDriveGraphConstraints bindings({
      Map<dynamic, Iterable<GraphTurn>>? movements,
      bool mismatch = false,
    }) =>
        TandemDriveGraphConstraints(
          network1ExcludedFeatureIds: [],
          constraints: parsed,
          roadSourceContract: mismatch
              ? fixtures.batches({}, sourceWkid: 7844).first.sourceContract
              : contract,
          bridgeEdges: {},
          intersectionTurns: {
            if (movements != null)
              for (final entry in movements.entries) entry.key: entry.value,
          },
        );
    expect(() => compiler.compile(segments, constraints: bindings()),
        throwsArgumentError);
    expect(
      () => compiler.compile(
        segments,
        constraints: bindings(movements: {
          restriction: [(b, a)]
        }),
      ),
      throwsArgumentError,
    );
    expect(
      () => compiler.compile(
        segments,
        constraints: bindings(
          movements: {
            restriction: [turn]
          },
          mismatch: true,
        ),
      ),
      throwsArgumentError,
    );
  });

  test('loader compilation verifies the road source contract', () {
    final parsed = fixtures.compile({}, {});
    final binding = TandemDriveGraphConstraints(
      network1ExcludedFeatureIds: ['a'],
      constraints: parsed,
      roadSourceContract: contract,
      bridgeEdges: {},
      intersectionTurns: {},
    );
    MainRoadsNetworkLoadResult loadResult(
      MainRoadsNetworkSourceContract sourceContract,
    ) =>
        MainRoadsNetworkLoadResult(
          segments: segments,
          pageCount: 1,
          expectedFeatureCount: 2,
          retrievedFeatureCount: 2,
          sourceContract: sourceContract,
        );
    final result =
        compileLoadResult(loadResult(contract), constraints: binding);
    expect(result.graph.canTraverseEdge(a, network(1)), isFalse);
    expect(result.graph.canTraverseEdge(b, network(1)), isTrue);
    expect(
      () => compileLoadResult(
        loadResult(fixtures.batches({}, sourceWkid: 7844).first.sourceContract),
        constraints: binding,
      ),
      throwsArgumentError,
    );
  });

  test('graph rejects unknown edge bindings and freezes constraint collections',
      () {
    final parsed = fixtures.compile({
      2: [fixtures.bridge(2)]
    }, {});
    final bridge = parsed.bridges.single;
    TandemDriveGraphConstraints binding(List<String> ids) =>
        TandemDriveGraphConstraints(
          network1ExcludedFeatureIds: [],
          constraints: parsed,
          roadSourceContract: contract,
          bridgeEdges: {bridge: ids},
          intersectionTurns: {},
        );
    expect(() => compiler.compile(segments, constraints: binding(['missing'])),
        throwsArgumentError);
    final ids = [b];
    final attached = binding(ids);
    ids.clear();
    final graph = compiler.compile(segments, constraints: attached);
    expect(graph.canTraverseEdge(b, network(2)), isFalse);
    expect(() => graph.constraints.edges.clear(), throwsUnsupportedError);
    expect(() => graph.constraints.edges[b]!.clear(), throwsUnsupportedError);
    expect(
      () => graph.constraints.edges[b]!.single.networks.clear(),
      throwsUnsupportedError,
    );
  });
  test('preserves previously attached unrelated constraints', () {
    final original = compiler.compile(segments);
    final generic = RoutingConstraint(
      family: 'other',
      networks: ['x'],
      source: 'original',
    );
    final graph = RoadGraph(
      nodes: original.nodes,
      edges: original.edges,
      constraints: RoutingConstraints(edges: {
        b: [generic]
      }),
    );
    final binding = TandemDriveGraphConstraints(
      network1ExcludedFeatureIds: [],
      constraints: fixtures.compile({}, {}),
      roadSourceContract: contract,
      bridgeEdges: {},
      intersectionTurns: {},
    );
    final attached = binding.attach(graph);
    expect(attached.canTraverseEdge(b, const NetworkSelection('other', 'x')),
        isFalse);
    expect(attached.constraints.edges[b]!.first.source, 'original');
    expect(() => binding.attach(attached), throwsArgumentError);
  });
}
