import '../../domain/road_graph.dart';
import '../../domain/routing/routing_constraints.dart';
import 'exact_topology_road_graph_compiler.dart';
import 'main_roads_network_load_result.dart';
import 'tandem_drive_constraint_layers.dart';
import 'tandem_drive_constraints.dart';
import 'tandem_drive_network.dart';

const tandemDriveFamily = 'main-roads:tandem-drive';

/// Explicitly verified associations between source restrictions and graph IDs.
///
/// The Network 1 list is a complete list of excluded layer-78 feature IDs.
/// Bridge and intersection mappings must cover every parsed record. No
/// proximity matching or interpretation of free text is performed.
class TandemDriveGraphConstraints {
  TandemDriveGraphConstraints({
    required Iterable<String> network1ExcludedFeatureIds,
    required this.network1ExclusionSource,
    required this.constraints,
    required this.roadLoadResult,
    required Map<TandemDriveBridge, Iterable<String>> bridgeEdges,
    required Map<TandemDriveIntersectionRestriction, Iterable<GraphTurn>>
        intersectionTurns,
  })  : network1ExcludedFeatureIds = Set.unmodifiable(
          network1ExcludedFeatureIds,
        ),
        bridgeEdges = Map.unmodifiable({
          for (final entry in bridgeEdges.entries)
            entry.key: List<String>.unmodifiable(entry.value),
        }),
        intersectionTurns = Map.unmodifiable({
          for (final entry in intersectionTurns.entries)
            entry.key: List<GraphTurn>.unmodifiable(entry.value),
        });

  final Set<String> network1ExcludedFeatureIds;
  final Object network1ExclusionSource;
  final TandemDriveConstraints constraints;
  final MainRoadsNetworkLoadResult roadLoadResult;
  final Map<TandemDriveBridge, List<String>> bridgeEdges;
  final Map<TandemDriveIntersectionRestriction, List<GraphTurn>>
      intersectionTurns;

  MainRoadsNetworkSourceContract get roadSourceContract =>
      roadLoadResult.sourceContract;

  /// The opaque condition token a caller must satisfy for a conditional bridge.
  static String bridgeCondition(TandemDriveBridge bridge) {
    final structure = bridge.structureNumber;
    final condition = bridge.condition;
    final conditionLength = condition?.length ?? -1;
    return 'main-roads:tandem-drive:bridge:'
        '${structure.length}:$structure:$conditionLength:$condition';
  }

  bool matchesRoadContract(MainRoadsNetworkSourceContract other) =>
      _sameRoadContract(roadSourceContract, other);

  bool matchesRoadLoadResult(MainRoadsNetworkLoadResult other) =>
      identical(roadLoadResult, other) &&
      matchesRoadContract(other.sourceContract);

  RoadGraph attach(
    RoadGraph graph, {
    required MainRoadsNetworkLoadResult roadLoadResult,
  }) {
    _verifyRoadSnapshot(graph, roadLoadResult);
    final contractsByLayerId = _verifyConstraintContracts();
    _verifySourceContracts(contractsByLayerId);
    if (graph.constraints.validNetworks.containsKey(tandemDriveFamily)) {
      throw ArgumentError('Tandem Drive constraints are already attached');
    }

    final edges = <String, List<RoutingConstraint>>{
      for (final entry in graph.constraints.edges.entries)
        entry.key: List.of(entry.value),
    };
    final turns = <GraphTurn, List<RoutingConstraint>>{
      for (final entry in graph.constraints.turns.entries)
        entry.key: List.of(entry.value),
    };
    _addRoadEligibility(graph, edges);
    _addBridgeConstraints(edges);
    _addTurnConstraints(turns);

    return RoadGraph(
      nodes: graph.nodes,
      edges: graph.edges,
      sourceSnapshot: roadLoadResult,
      constraints: RoutingConstraints(
        edges: edges,
        turns: turns,
        validNetworks: {
          ...graph.constraints.validNetworks,
          tandemDriveFamily: [for (var n = 1; n <= 10; n++) '$n'],
        },
      ),
    );
  }

  void _verifyRoadSnapshot(
    RoadGraph graph,
    MainRoadsNetworkLoadResult suppliedLoadResult,
  ) {
    if (!matchesRoadLoadResult(suppliedLoadResult) ||
        !identical(graph.sourceSnapshot, suppliedLoadResult)) {
      throw ArgumentError(
        'Graph and constraints must use the same road snapshot',
      );
    }
    if (roadSourceContract.layerId != mainRoadsNetworkLayerId ||
        roadSourceContract.layerName != mainRoadsNetworkLayerName) {
      throw ArgumentError(
          'Tandem Drive requires the registered layer-78 road source');
    }
    if (!ExactTopologyRoadGraphCompiler.compiledFrom(
        graph, suppliedLoadResult)) {
      final expectedGraph = const ExactTopologyRoadGraphCompiler().compile(
        suppliedLoadResult.segments,
        roadLoadResult: suppliedLoadResult,
      );
      if (!_sameGraphTopology(graph, expectedGraph)) {
        throw ArgumentError('Graph does not match the supplied road snapshot');
      }
    }
  }

  Map<int, MainRoadsNetworkSourceContract> _verifyConstraintContracts() {
    final expectedLayers = <int, String>{
      for (var index = 0;
          index < tandemDriveConstraintLayerPairs.length;
          index++) ...{
        tandemDriveConstraintLayerPairs[index].bridge:
            tandemDriveConstraintLayerName(index + 1, intersection: false),
        tandemDriveConstraintLayerPairs[index].intersection:
            tandemDriveConstraintLayerName(index + 1, intersection: true),
      },
    };
    final sourceContracts = constraints.sourceContracts;
    final suppliedLayerIds =
        sourceContracts.map((contract) => contract.layerId).toSet();
    final contractsByLayerId = {
      for (final contract in sourceContracts) contract.layerId: contract,
    };
    if (sourceContracts.length != expectedLayers.length ||
        suppliedLayerIds.length != expectedLayers.length ||
        !suppliedLayerIds.containsAll(expectedLayers.keys) ||
        sourceContracts.any(
          (contract) =>
              contract.layerName != expectedLayers[contract.layerId] ||
              !_sameCrsContract(contract, roadSourceContract),
        )) {
      throw ArgumentError(
        'Conflicting or incomplete constraint source contracts',
      );
    }
    return contractsByLayerId;
  }

  void _verifySourceContracts(
    Map<int, MainRoadsNetworkSourceContract> contractsByLayerId,
  ) {
    for (final bridge in constraints.bridges) {
      for (final source in bridge.sources) {
        _verifySourceContract(
          source.network.number,
          source.sourceContract,
          contractsByLayerId,
          intersection: false,
        );
      }
    }
    for (final restriction in constraints.intersectionRestrictions) {
      for (final source in restriction.sources) {
        _verifySourceContract(
          source.network.number,
          source.sourceContract,
          contractsByLayerId,
          intersection: true,
        );
      }
    }
  }

  void _verifySourceContract(
    int network,
    MainRoadsNetworkSourceContract sourceContract,
    Map<int, MainRoadsNetworkSourceContract> contractsByLayerId, {
    required bool intersection,
  }) {
    if (!isValidTandemDriveNetworkNumber(network)) {
      throw ArgumentError('Invalid Tandem Drive source network');
    }
    final layers = tandemDriveConstraintLayerPairs[network - 1];
    final expectedLayerId = intersection ? layers.intersection : layers.bridge;
    final verifiedContract = contractsByLayerId[expectedLayerId];
    if (verifiedContract == null ||
        sourceContract.layerId != expectedLayerId ||
        sourceContract.layerName !=
            tandemDriveConstraintLayerName(
              network,
              intersection: intersection,
            ) ||
        !_sameLayerContract(sourceContract, verifiedContract) ||
        !_sameCrsContract(sourceContract, roadSourceContract)) {
      throw ArgumentError('Conflicting road and constraint source contracts');
    }
  }

  void _addRoadEligibility(
    RoadGraph graph,
    Map<String, List<RoutingConstraint>> edges,
  ) {
    final foundFeatures = <String>{};
    for (final edge in graph.edges) {
      final provenance = edge.mainRoadsSource?.provenance;
      if (provenance == null) {
        throw ArgumentError('Tandem Drive compilation requires source edges');
      }
      foundFeatures.add(provenance.globalId);
      if (!isValidTandemDriveNetworkNumber(provenance.maxNetwork)) {
        throw ArgumentError('Invalid MAX_NETWORK for ${provenance.globalId}');
      }
      if (network1ExcludedFeatureIds.contains(provenance.globalId)) {
        edges.putIfAbsent(edge.id, () => []).add(
              RoutingConstraint(
                family: tandemDriveFamily,
                networks: const ['1'],
                source: network1ExclusionSource,
              ),
            );
      }
      final thresholdRestricted = <String>[
        for (var n = 2; n <= 10; n++)
          if (!tandemDriveMaxNetworkAllows(n, provenance.maxNetwork)) '$n',
      ];
      if (thresholdRestricted.isNotEmpty) {
        edges.putIfAbsent(edge.id, () => []).add(
              RoutingConstraint(
                family: tandemDriveFamily,
                networks: thresholdRestricted,
                source: provenance,
              ),
            );
      }
    }
    if (!foundFeatures.containsAll(network1ExcludedFeatureIds)) {
      throw ArgumentError('Network 1 exclusion references an unknown feature');
    }
  }

  void _addBridgeConstraints(
    Map<String, List<RoutingConstraint>> edges,
  ) {
    if (bridgeEdges.length != constraints.bridges.length ||
        !bridgeEdges.keys.toSet().containsAll(constraints.bridges)) {
      throw ArgumentError('Every source constraint must be explicitly mapped');
    }
    for (final bridge in constraints.bridges) {
      final ids = bridgeEdges[bridge]!;
      if (ids.isEmpty) throw ArgumentError('Bridge mapping must not be empty');
      final restriction = RoutingConstraint(
        family: tandemDriveFamily,
        networks: _networks(
          bridge.applicability.minNetwork,
          bridge.applicability.maxNetwork,
        ),
        source: bridge,
        condition: bridge.condition == null || bridge.condition!.trim().isEmpty
            ? null
            : bridgeCondition(bridge),
      );
      for (final id in ids) {
        edges.putIfAbsent(id, () => []).add(restriction);
      }
    }
  }

  void _addTurnConstraints(Map<GraphTurn, List<RoutingConstraint>> turns) {
    if (intersectionTurns.length !=
            constraints.intersectionRestrictions.length ||
        !intersectionTurns.keys
            .toSet()
            .containsAll(constraints.intersectionRestrictions)) {
      throw ArgumentError('Every source constraint must be explicitly mapped');
    }
    for (final intersection in constraints.intersectionRestrictions) {
      final movements = intersectionTurns[intersection]!;
      if (movements.isEmpty) {
        throw ArgumentError('Intersection mapping must not be empty');
      }
      final restriction = RoutingConstraint(
        family: tandemDriveFamily,
        networks: _networks(
          intersection.applicability.minNetwork,
          intersection.applicability.maxNetwork,
        ),
        source: intersection,
      );
      for (final turn in movements) {
        turns.putIfAbsent(turn, () => []).add(restriction);
      }
    }
  }
}

bool _sameGraphTopology(RoadGraph actual, RoadGraph expected) {
  if (actual.nodes.length != expected.nodes.length ||
      actual.edges.length != expected.edges.length) {
    return false;
  }
  for (final node in expected.nodes) {
    if (actual.nodeById(node.id) != node) return false;
  }
  for (final edge in expected.edges) {
    if (actual.edgeById(edge.id) != edge) return false;
  }
  return true;
}

Iterable<String> _networks(int min, int max) sync* {
  if (!isValidTandemDriveNetworkNumber(min) ||
      !isValidTandemDriveNetworkNumber(max) ||
      min > max) {
    throw ArgumentError('Networks must form a range within 1..10');
  }
  for (var n = min; n <= max; n++) {
    yield '$n';
  }
}

bool _sameRoadContract(
  MainRoadsNetworkSourceContract a,
  MainRoadsNetworkSourceContract b,
) =>
    a.layerId == b.layerId &&
    a.layerName == b.layerName &&
    _sameCrsContract(a, b);

bool _sameLayerContract(
  MainRoadsNetworkSourceContract a,
  MainRoadsNetworkSourceContract b,
) =>
    a.layerId == b.layerId &&
    a.layerName == b.layerName &&
    a.retrievedAt == b.retrievedAt &&
    _sameCrsContract(a, b);

bool _sameCrsContract(
  MainRoadsNetworkSourceContract a,
  MainRoadsNetworkSourceContract b,
) =>
    a.serviceUrl == b.serviceUrl &&
    a.sourceWkid == b.sourceWkid &&
    a.sourceLatestWkid == b.sourceLatestWkid &&
    a.requestedOutputWkid == b.requestedOutputWkid &&
    a.datumTransformationRequested == b.datumTransformationRequested &&
    a.datumTransformation == b.datumTransformation;
