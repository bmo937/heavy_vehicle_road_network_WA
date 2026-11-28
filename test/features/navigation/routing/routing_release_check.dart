import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/road_node.dart';
import 'package:roads_map/features/navigation/domain/routing/route_failure.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_policy.dart';
import 'package:roads_map/features/navigation/domain/source_coordinate.dart';

class FixedPolicy extends RoutingPolicy {
  const FixedPolicy();

  @override
  bool canTraverse(RoadEdge edge, TraversalContext context) =>
      throw StateError('Policy must not be called for a malformed graph');

  @override
  double cost(RoadEdge edge, TraversalContext context) => 1;
}

void main() {
  const nodes = [
    RoadNode(id: 'a', latitude: 0, longitude: 0),
    RoadNode(id: 'b', latitude: 0, longitude: 0.01),
  ];
  for (final length in [double.nan, double.infinity]) {
    final graph = RoadGraph(
      nodes: nodes,
      edges: [
        RoadEdge(
          id: 'ab',
          fromNodeId: 'a',
          toNodeId: 'b',
          lengthMetres: length,
        ),
      ],
    );
    final engine = RoutingEngine(graph);
    if (engine.spatialIndex.edgeCount != 0 ||
        engine.spatialIndex.cellCount != 0) {
      throw StateError('Malformed graph was indexed');
    }
    for (final policy in [const DistanceRoutingPolicy(), const FixedPolicy()]) {
      try {
        engine.route(
          RouteRequest(
            start: const SourceCoordinate(latitude: 0, longitude: 0),
            destination: const SourceCoordinate(latitude: 0, longitude: 0.01),
            policy: policy,
          ),
        );
      } on RouteFailureException catch (error) {
        if (error.reason == RouteFailureReason.invalidGraphState) continue;
        rethrow;
      }
      throw StateError('Malformed graph was accepted');
    }
  }
}
