import 'package:roads_map/features/navigation/application/routing/geo_math.dart';
import 'package:roads_map/features/navigation/application/routing/road_position_snapper.dart';
import 'package:roads_map/features/navigation/application/routing/route_anchors.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/road_node.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/features/navigation/domain/routing/route_result.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_constraints.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_policy.dart';
import 'package:roads_map/features/navigation/domain/source_coordinate.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_graph_constraints.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

const demoCondition = 'synthetic-bridge-permission';

/// Adapts the selected graph to the existing policy and constraint APIs.
class VisualizerModel {
  VisualizerModel(this.graph, this.engine, {required this.synthetic});

  final RoadGraph graph;
  final RoutingEngine engine;
  final bool synthetic;

  NetworkSelection selection(int network) =>
      NetworkSelection(tandemDriveFamily, '$network');

  RoutingConstraintContext? context(int network, bool satisfyCondition) =>
      graph.constraints.isEmpty
          ? null
          : RoutingConstraintContext(
              selection: selection(network),
              satisfiedConditions: satisfyCondition ? {demoCondition} : {},
            );

  RoutingPolicy policy(int network) => !graph.constraints.isEmpty
      ? const DistanceRoutingPolicy()
      : TandemDriveRoutingPolicy(TandemDriveNetwork(network));

  bool Function(RoadEdge) edgeFilter(int network, bool satisfyCondition) {
    final request = RouteRequest(
      start: const SourceCoordinate(latitude: 0, longitude: 0),
      destination: const SourceCoordinate(latitude: 0, longitude: 0),
      policy: policy(network),
    );
    final constraints = context(network, satisfyCondition);
    return (edge) =>
        request.policy.canTraverse(
          edge,
          TraversalContext(
            request: request,
            kind: TraversalKind.fullEdge,
            traversedMetres: edge.lengthMetres,
          ),
        ) &&
        (constraints == null ||
            graph.canTraverseEdge(
              edge.id,
              constraints.selection,
              satisfiedConditions: constraints.satisfiedConditions,
            ));
  }

  RouteResult route(RoadNode start, RoadNode end, int network, bool satisfied) {
    final request = RouteRequest(
      start: SourceCoordinate(
        latitude: start.latitude,
        longitude: start.longitude,
      ),
      destination: SourceCoordinate(
        latitude: end.latitude,
        longitude: end.longitude,
      ),
      policy: policy(network),
      constraintContext: context(network, satisfied),
    );
    final snapper = RoadPositionSnapper(engine.spatialIndex);
    final startSnap = snapper
        .snap(
          request.start,
          maxDistanceMetres: request.maxSnapDistanceMetres,
        )
        .position;
    final endSnap = snapper
        .snap(
          request.destination,
          maxDistanceMetres: request.maxSnapDistanceMetres,
        )
        .position;
    if (startSnap == null) {
      throw StateError('Selected start node ${start.id} could not be snapped.');
    }
    if (endSnap == null) {
      throw StateError(
          'Selected destination node ${end.id} could not be snapped.');
    }
    final anchors = RouteAnchors.build(engine.spatialIndex, startSnap, endSnap);
    void requireSelectedNode(
        String endpoint, RoadNode selected, String? actual) {
      if (actual != selected.id) {
        throw StateError(
          'Ambiguous snap for selected $endpoint node ${selected.id}: '
          '${actual == null ? 'snapped to edge interior' : 'snapped to node $actual'}.',
        );
      }
    }

    requireSelectedNode('start', start, anchors.startNodeId);
    requireSelectedNode('destination', end, anchors.destinationNodeId);
    return engine.route(request);
  }
}

/// Entirely invented geometry and restrictions; never attached to live data.
VisualizerModel syntheticDemo() {
  const nodes = [
    RoadNode(id: 'A', latitude: -31.90, longitude: 115.80),
    RoadNode(id: 'B', latitude: -31.90, longitude: 115.81),
    RoadNode(id: 'C', latitude: -31.90, longitude: 115.82),
    RoadNode(id: 'D', latitude: -31.89, longitude: 115.81),
  ];
  RoadEdge edge(String id, int from, int to) => RoadEdge(
        id: id,
        fromNodeId: nodes[from].id,
        toNodeId: nodes[to].id,
        lengthMetres: haversineMetres(
          SourceCoordinate(
              latitude: nodes[from].latitude, longitude: nodes[from].longitude),
          SourceCoordinate(
              latitude: nodes[to].latitude, longitude: nodes[to].longitude),
        ),
      );
  final ab = edge('AB', 0, 1);
  final bc = edge('BC', 1, 2);
  final ad = edge('AD', 0, 3);
  final dc = edge('DC', 3, 2);
  final bridge = RoutingConstraint(
    family: tandemDriveFamily,
    networks: [for (var n = 3; n <= 10; n++) '$n'],
    source: 'Synthetic conditional bridge',
    condition: demoCondition,
  );
  final turn = RoutingConstraint(
    family: tandemDriveFamily,
    networks: [for (var n = 6; n <= 10; n++) '$n'],
    source: 'Synthetic prohibited turn AB → BC',
  );
  final graph = RoadGraph(
    nodes: nodes,
    edges: [
      for (final e in [ab, bc, ad, dc]) ...[
        e,
        e.reversed(id: '${e.id} reverse')
      ],
    ],
    constraints: RoutingConstraints(
      validNetworks: {
        tandemDriveFamily: [for (var n = 1; n <= 10; n++) '$n']
      },
      edges: {
        'BC': [bridge],
        'BC reverse': [bridge]
      },
      turns: {
        ('AB', 'BC'): [turn]
      },
    ),
  );
  return VisualizerModel(graph, RoutingEngine(graph), synthetic: true);
}
