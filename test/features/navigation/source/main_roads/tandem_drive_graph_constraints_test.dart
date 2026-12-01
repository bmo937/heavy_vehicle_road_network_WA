import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_constraints.dart';
import 'package:roads_map/features/navigation/source/main_roads/exact_topology_road_graph_compiler.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_segment.dart';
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
}
