import '../../domain/road_graph.dart';
import '../../domain/routing/routing_constraints.dart';
import 'main_roads_network_load_result.dart';
import 'tandem_drive_constraints.dart';

const tandemDriveFamily = 'main-roads:tandem-drive';

/// Explicitly verified associations between source restrictions and graph IDs.
///
/// The Network 1 list is a complete list of excluded layer-78 feature IDs.
/// Bridge and intersection mappings must cover every parsed record. No
/// proximity matching or interpretation of free text is performed.
class TandemDriveGraphConstraints {
  TandemDriveGraphConstraints({
    required Iterable<String> network1ExcludedFeatureIds,
    required this.constraints,
    required this.roadSourceContract,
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
  final TandemDriveConstraints constraints;
  final MainRoadsNetworkSourceContract roadSourceContract;
  final Map<TandemDriveBridge, List<String>> bridgeEdges;
  final Map<TandemDriveIntersectionRestriction, List<GraphTurn>>
      intersectionTurns;

  /// The opaque condition token a caller must satisfy for a conditional bridge.
  static String bridgeCondition(TandemDriveBridge bridge) =>
      'main-roads:tandem-drive:bridge:${bridge.structureNumber}';

  bool matchesRoadContract(MainRoadsNetworkSourceContract other) =>
      _sameContract(roadSourceContract, other);

  RoadGraph attach(RoadGraph graph) {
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
    final foundFeatures = <String>{};

    for (final source in [
      for (final bridge in constraints.bridges) ...bridge.sources,
      for (final restriction in constraints.intersectionRestrictions)
        ...restriction.sources,
    ]) {
      final contract = source.sourceContract;
      if (!_sameContract(contract, roadSourceContract)) {
        throw ArgumentError('Conflicting road and constraint source contracts');
      }
    }
    for (final edge in graph.edges) {
      final provenance = edge.mainRoadsSource?.provenance;
      if (provenance == null) {
        throw ArgumentError('Tandem Drive compilation requires source edges');
      }
      foundFeatures.add(provenance.globalId);
      if (provenance.maxNetwork < 1 || provenance.maxNetwork > 10) {
        throw ArgumentError('Invalid MAX_NETWORK for ${provenance.globalId}');
      }
      final restricted = <String>[
        if (network1ExcludedFeatureIds.contains(provenance.globalId)) '1',
        for (var n = 2; n <= 10; n++)
          if (n > provenance.maxNetwork) '$n',
      ];
      if (restricted.isNotEmpty) {
        edges.putIfAbsent(edge.id, () => []).add(
              RoutingConstraint(
                family: tandemDriveFamily,
                networks: restricted,
                source: provenance,
              ),
            );
      }
    }
    if (!foundFeatures.containsAll(network1ExcludedFeatureIds)) {
      throw ArgumentError('Network 1 exclusion references an unknown feature');
    }

    if (bridgeEdges.length != constraints.bridges.length ||
        !bridgeEdges.keys.toSet().containsAll(constraints.bridges) ||
        intersectionTurns.length !=
            constraints.intersectionRestrictions.length ||
        !intersectionTurns.keys.toSet().containsAll(
              constraints.intersectionRestrictions,
            )) {
      throw ArgumentError('Every source constraint must be explicitly mapped');
    }
    for (final bridge in constraints.bridges) {
      final ids = bridgeEdges[bridge]!;
      if (ids.isEmpty) throw ArgumentError('Bridge mapping must not be empty');
      final restriction = RoutingConstraint(
        family: tandemDriveFamily,
        networks: _networks(
            bridge.applicability.minNetwork, bridge.applicability.maxNetwork),
        source: bridge,
        condition: bridge.condition == null || bridge.condition!.trim().isEmpty
            ? null
            : bridgeCondition(bridge),
      );
      for (final id in ids) {
        edges.putIfAbsent(id, () => []).add(restriction);
      }
    }
    for (final intersection in constraints.intersectionRestrictions) {
      final movements = intersectionTurns[intersection]!;
      if (movements.isEmpty) {
        throw ArgumentError('Intersection mapping must not be empty');
      }
      final restriction = RoutingConstraint(
        family: tandemDriveFamily,
        networks: _networks(intersection.applicability.minNetwork,
            intersection.applicability.maxNetwork),
        source: intersection,
      );
      for (final turn in movements) {
        turns.putIfAbsent(turn, () => []).add(restriction);
      }
    }
    return RoadGraph(
      nodes: graph.nodes,
      edges: graph.edges,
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
}

Iterable<String> _networks(int min, int max) sync* {
  for (var n = min; n <= max; n++) {
    yield '$n';
  }
}

bool _sameContract(
  MainRoadsNetworkSourceContract a,
  MainRoadsNetworkSourceContract b,
) =>
    a.serviceUrl == b.serviceUrl &&
    a.sourceWkid == b.sourceWkid &&
    a.sourceLatestWkid == b.sourceLatestWkid &&
    a.requestedOutputWkid == b.requestedOutputWkid &&
    a.datumTransformationRequested == b.datumTransformationRequested &&
    a.datumTransformation == b.datumTransformation;
