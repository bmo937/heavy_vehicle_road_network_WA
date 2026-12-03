import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/graph_pathfinder.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/routing/route_failure.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_constraints.dart';
import 'package:roads_map/features/navigation/source/main_roads/exact_topology_road_graph_compiler.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_segment.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_road_graph_loader.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_constraints.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_graph_constraints.dart';

import 'tandem_drive_test_support.dart' as fixtures;

CompiledRoadGraphTransfer compileForTransfer(
  MainRoadsNetworkLoadResult snapshot,
) =>
    const ExactTopologyRoadGraphCompiler().compileForTransfer(snapshot);

class CountingRoadLoadResult extends MainRoadsNetworkLoadResult {
  CountingRoadLoadResult(MainRoadsNetworkLoadResult source)
      : super(
          segments: source.segments,
          pageCount: source.pageCount,
          expectedFeatureCount: source.expectedFeatureCount,
          retrievedFeatureCount: source.retrievedFeatureCount,
          sourceContract: source.sourceContract,
        );

  int segmentReads = 0;

  @override
  List<MainRoadsNetworkSegment> get segments {
    segmentReads++;
    return super.segments;
  }
}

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
    withMax(
        fixtures.segment('a', [
          [fixtures.c(115, -32), fixtures.c(116, -32)],
        ]),
        4),
    withMax(
        fixtures.segment('b', [
          [fixtures.c(116, -32), fixtures.c(117, -32)],
        ]),
        10),
  ];
  final roadSnapshot = fixtures.roadLoadResult(segments);
  const a = 'a:p0:v0-1:f';
  const b = 'b:p0:v0-1:f';
  const reverseA = 'a:p0:v0-1:r';
  const turn = (a, b);
  NetworkSelection network(int n) => NetworkSelection(tandemDriveFamily, '$n');
  TandemDriveGraphConstraints bind({
    required TandemDriveConstraints constraints,
    Iterable<String> excluded = const [],
    Object exclusionSource = 'Network 1 exclusion list',
    Map<TandemDriveBridge, Iterable<String>> bridgeEdges = const {},
    Map<TandemDriveIntersectionRestriction, Iterable<GraphTurn>>
        intersectionTurns = const {},
    MainRoadsNetworkLoadResult? snapshot,
  }) =>
      TandemDriveGraphConstraints(
        network1ExcludedFeatureIds: excluded,
        network1ExclusionSource: exclusionSource,
        constraints: constraints,
        roadLoadResult: snapshot ?? roadSnapshot,
        bridgeEdges: bridgeEdges,
        intersectionTurns: intersectionTurns,
      );
  RoadGraph compileBound(
    TandemDriveGraphConstraints bindings, {
    MainRoadsNetworkLoadResult? snapshot,
  }) =>
      compileLoadResult(snapshot ?? roadSnapshot, constraints: bindings).graph;

  test('road membership and Network 1 exclusions are independent', () {
    final exclusionEvidence = Object();
    final graph = compileBound(
      bind(
        excluded: ['a'],
        exclusionSource: exclusionEvidence,
        constraints: fixtures.compile({}, {}),
      ),
    );
    final restrictionsForA = graph.constraints.edges[a]!;
    expect(restrictionsForA.first.source, same(exclusionEvidence));
    expect(restrictionsForA.first.networks, {'1'});
    expect(restrictionsForA.last.networks, {'5', '6', '7', '8', '9', '10'});
    expect(graph.canTraverseEdge(a, network(1)), isFalse);
    expect(graph.canTraverseEdge(reverseA, network(1)), isFalse);
    expect(graph.canTraverseEdge(b, network(1)), isTrue);
    expect(graph.canTraverseEdge(a, network(2)), isTrue);
    expect(graph.canTraverseEdge(a, network(5)), isFalse);
    expect(graph.canTraverseEdge(b, network(2)), isTrue);
    expect(
      graph.canTraverseEdge(a, const NetworkSelection('another-family', '1')),
      isFalse,
    );
    expect(
      () => RoutingConstraints(
        edges: {
          a: [
            RoutingConstraint(
              family: 'unregistered-family',
              networks: ['3'],
              source: 'test',
            ),
          ],
        },
        validNetworks: {
          tandemDriveFamily: ['3']
        },
      ),
      throwsArgumentError,
    );
    expect(
      () => RoutingConstraints(
        edges: {
          a: [
            RoutingConstraint(
              family: tandemDriveFamily,
              networks: ['03'],
              source: 'test',
            ),
          ],
        },
        validNetworks: {
          tandemDriveFamily: ['3']
        },
      ),
      throwsArgumentError,
    );
    expect(
      compiler.compile(roadSnapshot.segments).canTraverseEdge(a, network(1)),
      isFalse,
    );
    expect(graph.canTraverseEdge('missing', network(1)), isFalse);
    expect(
      graph.canTraverseEdge(b, const NetworkSelection(tandemDriveFamily, '11')),
      isFalse,
    );
    expect(graph.canTraverseTurn(turn, network(2)), isTrue);
    expect(
      RoutingEngine(graph).graph,
      same(graph),
    );
    expect(
      () => GraphPathfinder(graph).search(
        seeds: [],
        goals: [],
        edgeCost: (_) => 1,
      ),
      throwsA(isA<RouteFailureException>().having(
        (error) => error.reason,
        'reason',
        RouteFailureReason.invalidRequest,
      )),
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
    final graph = compileBound(
      bind(
        constraints: parsed,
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
    final graph = compileBound(
      bind(
        constraints: parsed,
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
    final changedBridge = fixtures
        .compile({
          2: [fixtures.bridge(2, condition: 'Changed')]
        }, {})
        .bridges
        .single;
    expect(
      TandemDriveGraphConstraints.bridgeCondition(changedBridge),
      isNot(TandemDriveGraphConstraints.bridgeCondition(bridge)),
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

  test('bridge approval tokens encode structure and condition unambiguously',
      () {
    final parsed = fixtures.compile({
      2: [
        fixtures.bridge(
          2,
          structure: 'A:B',
          condition: 'C',
          globalId: 'bridge-first',
        ),
        fixtures.bridge(
          2,
          structure: 'A',
          condition: 'B:C',
          globalId: 'bridge-second',
        ),
      ],
    }, {});
    final first =
        parsed.bridges.firstWhere((bridge) => bridge.structureNumber == 'A:B');
    final second =
        parsed.bridges.firstWhere((bridge) => bridge.structureNumber == 'A');
    final graph = compileBound(
      bind(
        constraints: parsed,
        bridgeEdges: {
          first: [a],
          second: [b],
        },
      ),
    );
    final firstToken = TandemDriveGraphConstraints.bridgeCondition(first);
    final secondToken = TandemDriveGraphConstraints.bridgeCondition(second);
    expect(firstToken, isNot(secondToken));
    expect(
        graph.canTraverseEdge(a, network(2), satisfiedConditions: {firstToken}),
        isTrue);
    expect(
        graph.canTraverseEdge(b, network(2), satisfiedConditions: {firstToken}),
        isFalse);
  });

  test('rejects missing mappings, invalid turns and CRS mismatches', () {
    final parsed = fixtures.compile({}, {
      2: [fixtures.restriction(2, 'No turn')],
    });
    final restriction = parsed.intersectionRestrictions.single;
    TandemDriveGraphConstraints bindings({
      Map<TandemDriveIntersectionRestriction, Iterable<GraphTurn>>? movements,
      TandemDriveConstraints? sourceConstraints,
    }) =>
        bind(
          constraints: sourceConstraints ?? parsed,
          intersectionTurns: {
            if (movements != null)
              for (final entry in movements.entries) entry.key: entry.value,
          },
        );
    expect(() => compileBound(bindings()), throwsArgumentError);
    expect(
      () => compileBound(
        bindings(movements: {
          restriction: [(b, a)]
        }),
      ),
      throwsArgumentError,
    );
    expect(
      () => compileBound(
        bindings(
          movements: {
            restriction: [turn]
          },
          sourceConstraints: fixtures.compile(
            {},
            {},
            sourceWkid: 7844,
          ),
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => compileBound(
        bindings(
          sourceConstraints: fixtures.compile(
            {},
            {},
            sourceWkid: 7844,
          ),
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => fixtures.compile({}, {}, layerIdOffset: 1000),
      throwsFormatException,
    );
    expect(
      () => fixtures.compile({}, {}, wrongLayerName: 'Wrong layer name'),
      throwsFormatException,
    );
  });

  test('loader compilation verifies the road source contract', () {
    final parsed = fixtures.compile({}, {});
    final binding = bind(excluded: ['a'], constraints: parsed);
    final firstPassGraph = compileLoadResult(roadSnapshot).graph;
    expect(
      binding
          .attach(firstPassGraph, roadLoadResult: roadSnapshot)
          .canTraverseEdge(a, network(1)),
      isFalse,
    );
    final result = compileLoadResult(roadSnapshot, constraints: binding);
    expect(result.graph.canTraverseEdge(a, network(1)), isFalse);
    expect(result.graph.canTraverseEdge(b, network(1)), isTrue);
    final staleSnapshot = fixtures.roadLoadResult([
      withMax(
        fixtures.segment('a', [
          [fixtures.c(115, -32), fixtures.c(116.1, -32)],
        ]),
        4,
      ),
      segments.last,
    ]);
    expect(
      () => compileLoadResult(
        staleSnapshot,
        constraints: binding,
      ),
      throwsArgumentError,
    );
    final differentLayer = fixtures.roadSourceContract(layerId: 79);
    expect(binding.matchesRoadContract(differentLayer), isFalse);
    final differentCrs = fixtures.roadSourceContract(sourceWkid: 7844);
    expect(binding.matchesRoadContract(differentCrs), isFalse);
    expect(
      () => compileLoadResult(
        fixtures.roadLoadResult(segments, sourceContract: differentCrs),
        constraints: binding,
      ),
      throwsArgumentError,
    );
    final layer79 = fixtures.roadLoadResult(
      segments,
      sourceContract: fixtures.roadSourceContract(layerId: 79),
    );
    expect(
      () => compileBound(
        bind(
          constraints: fixtures.compile({}, {}),
          snapshot: layer79,
        ),
        snapshot: layer79,
      ),
      throwsArgumentError,
    );
    final staleGraph = compiler.compile(
      staleSnapshot.segments,
      roadLoadResult: staleSnapshot,
    );
    expect(
      () => compiler.compile(
        staleSnapshot.segments,
        roadLoadResult: roadSnapshot,
      ),
      throwsArgumentError,
    );
    final relabeledGraph = RoadGraph(
      nodes: staleGraph.nodes,
      edges: staleGraph.edges,
      sourceSnapshot: roadSnapshot,
    );
    expect(
      () => binding.attach(relabeledGraph, roadLoadResult: roadSnapshot),
      throwsArgumentError,
    );
    expect(
      () => binding.attach(staleGraph, roadLoadResult: staleSnapshot),
      throwsArgumentError,
    );
  });

  test('transferred graphs reject other snapshots before restoring trust',
      () async {
    final otherSnapshot = fixtures.roadLoadResult([
      withMax(
        fixtures.segment('a', [
          [fixtures.c(115, -32), fixtures.c(116.1, -32)],
        ]),
        4,
      ),
      segments.last,
    ], sourceContract: roadSnapshot.sourceContract);
    final equivalentSnapshot = fixtures.roadLoadResult(
      roadSnapshot.segments,
      sourceContract: roadSnapshot.sourceContract,
    );
    final transfer = await compute(compileForTransfer, otherSnapshot);

    expect(() => transfer.rebindTo(roadSnapshot), throwsArgumentError);
    expect(() => transfer.rebindTo(equivalentSnapshot), throwsArgumentError);
    final rebound = transfer.rebindTo(otherSnapshot);
    expect(
      ExactTopologyRoadGraphCompiler.compiledFrom(rebound, otherSnapshot),
      isTrue,
    );
    expect(
      ExactTopologyRoadGraphCompiler.compiledFrom(rebound, roadSnapshot),
      isFalse,
    );
    final binding = bind(constraints: fixtures.compile({}, {}));
    final relabeled = RoadGraph(
      nodes: rebound.nodes,
      edges: rebound.edges,
      sourceSnapshot: roadSnapshot,
    );
    expect(
      ExactTopologyRoadGraphCompiler.compiledFrom(relabeled, roadSnapshot),
      isFalse,
    );
    expect(
      () => binding.attach(relabeled, roadLoadResult: roadSnapshot),
      throwsArgumentError,
    );

    final originalTransfer = await compute(compileForTransfer, roadSnapshot);
    expect(() => originalTransfer.rebindTo(equivalentSnapshot),
        throwsArgumentError);
    final originalRebound = originalTransfer.rebindTo(roadSnapshot);
    expect(
      binding
          .attach(originalRebound, roadLoadResult: roadSnapshot)
          .canTraverseEdge(a, network(2)),
      isTrue,
    );
  });

  test('compiler-created graphs avoid redundant topology compilation', () {
    final snapshot = CountingRoadLoadResult(roadSnapshot);
    final binding =
        bind(constraints: fixtures.compile({}, {}), snapshot: snapshot);
    final graph = compileLoadResult(snapshot, constraints: binding).graph;
    expect(snapshot.segmentReads, 3);
    expect(graph.canTraverseEdge(a, network(2)), isTrue);

    final compiled = compileLoadResult(snapshot).graph;
    snapshot.segmentReads = 0;
    expect(
      binding
          .attach(compiled, roadLoadResult: snapshot)
          .canTraverseEdge(a, network(2)),
      isTrue,
    );
    expect(snapshot.segmentReads, 0);

    final external = RoadGraph(
      nodes: compiled.nodes,
      edges: compiled.edges,
      sourceSnapshot: snapshot,
    );
    snapshot.segmentReads = 0;
    expect(
      binding
          .attach(external, roadLoadResult: snapshot)
          .canTraverseEdge(a, network(2)),
      isTrue,
    );
    expect(snapshot.segmentReads, 2);
  });

  test('rejects unknown exclusions, invalid MAX_NETWORK and missing provenance',
      () {
    final noConstraints = fixtures.compile({}, {});
    expect(
      () =>
          compileBound(bind(excluded: ['unknown'], constraints: noConstraints)),
      throwsArgumentError,
    );

    final invalidSegments = [
      withMax(segments.first, 11),
      segments.last,
    ];
    final invalidSnapshot = fixtures.roadLoadResult(invalidSegments);
    expect(
      () => compileBound(
        bind(constraints: noConstraints, snapshot: invalidSnapshot),
        snapshot: invalidSnapshot,
      ),
      throwsArgumentError,
    );

    final compiled = compiler.compile(
      roadSnapshot.segments,
      roadLoadResult: roadSnapshot,
    );
    final withoutSource = RoadGraph(
      nodes: compiled.nodes,
      edges: [
        for (final edge in compiled.edges)
          if (edge.id == a)
            RoadEdge(
              id: edge.id,
              fromNodeId: edge.fromNodeId,
              toNodeId: edge.toNodeId,
              lengthMetres: edge.lengthMetres,
            )
          else
            edge,
      ],
      sourceSnapshot: roadSnapshot,
    );
    expect(
      () => bind(constraints: noConstraints).attach(
        withoutSource,
        roadLoadResult: roadSnapshot,
      ),
      throwsArgumentError,
    );
  });

  test('rejects empty bridge and intersection mappings', () {
    final parsedBridge = fixtures.compile({
      2: [fixtures.bridge(2)]
    }, {});
    final bridge = parsedBridge.bridges.single;
    expect(
      () => compileBound(
        bind(
          constraints: parsedBridge,
          bridgeEdges: {bridge: []},
        ),
      ),
      throwsArgumentError,
    );
    final parsedTurn = fixtures.compile({}, {
      2: [fixtures.restriction(2, 'No turn')],
    });
    final restriction = parsedTurn.intersectionRestrictions.single;
    expect(
      () => compileBound(
        bind(
          constraints: parsedTurn,
          intersectionTurns: {restriction: []},
        ),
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
    TandemDriveGraphConstraints binding(List<String> ids) => bind(
          constraints: parsed,
          bridgeEdges: {bridge: ids},
        );
    expect(() => compileBound(binding(['missing'])), throwsArgumentError);
    final ids = [b];
    final attached = binding(ids);
    ids.clear();
    final graph = compileBound(attached);
    expect(graph.canTraverseEdge(b, network(2)), isFalse);
    expect(() => graph.constraints.edges.clear(), throwsUnsupportedError);
    expect(() => graph.constraints.edges[b]!.clear(), throwsUnsupportedError);
    expect(
      () => graph.constraints.edges[b]!.single.networks.clear(),
      throwsUnsupportedError,
    );
  });
  test('preserves previously attached unrelated constraints', () {
    final original = compiler.compile(
      roadSnapshot.segments,
      roadLoadResult: roadSnapshot,
    );
    final generic = RoutingConstraint(
      family: 'other',
      networks: ['x'],
      source: 'original',
    );
    final graph = RoadGraph(
      nodes: original.nodes,
      edges: original.edges,
      sourceSnapshot: roadSnapshot,
      constraints: RoutingConstraints(edges: {
        b: [generic]
      }, validNetworks: {
        'other': ['x'],
      }),
    );
    final binding = bind(constraints: fixtures.compile({}, {}));
    final attached = binding.attach(graph, roadLoadResult: roadSnapshot);
    expect(attached.canTraverseEdge(b, const NetworkSelection('other', 'x')),
        isFalse);
    expect(attached.constraints.edges[b]!.first.source, 'original');
    expect(
      () => binding.attach(attached, roadLoadResult: roadSnapshot),
      throwsArgumentError,
    );
  });
}
