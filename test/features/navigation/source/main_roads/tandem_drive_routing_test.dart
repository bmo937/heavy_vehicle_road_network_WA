import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/routing/route_failure.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_policy.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

import '../../routing/routing_test_support.dart';

void main() {
  test('road eligibility includes MAX_NETWORK and excludes unknown metadata',
      () {
    final f = GraphFixture()
      ..node('A', east(0))
      ..node('B', east(1));
    final edge = f.road('ab', 'A', 'B', maxNetwork: 5);
    final request = RouteRequest(start: east(0), destination: east(1));
    const kinds = TraversalKind.values;
    for (final kind in kinds) {
      final context =
          TraversalContext(request: request, kind: kind, traversedMetres: 10);
      expect(
          TandemDriveRoutingPolicy(TandemDriveNetwork(5))
              .canTraverse(edge, context),
          isTrue);
      expect(
          TandemDriveRoutingPolicy(TandemDriveNetwork(6))
              .canTraverse(edge, context),
          isFalse);
      expect(
          TandemDriveRoutingPolicy(TandemDriveNetwork(1))
              .canTraverse(edge.reversed(id: 'reverse'), context),
          isTrue);
      expect(
          TandemDriveRoutingPolicy(TandemDriveNetwork(1)).canTraverse(
              const RoadEdge(
                  id: 'unknown',
                  fromNodeId: 'A',
                  toNodeId: 'B',
                  lengthMetres: 10),
              context),
          isFalse);
    }
    final bad = f.road('bad', 'A', 'B', maxNetwork: 11);
    final context = TraversalContext(
        request: request, kind: TraversalKind.fullEdge, traversedMetres: 10);
    expect(
        TandemDriveRoutingPolicy(TandemDriveNetwork(10))
            .canTraverse(bad, context),
        isFalse);
  });

  test('routing uses eligible alternative and preserves distance default', () {
    final f = GraphFixture()
      ..node('A', east(0))
      ..node('B', east(1))
      ..node('C', east(2))
      ..node('D', east(1, 0.01));
    f
      ..road('ab', 'A', 'B', maxNetwork: 4)
      ..road('bc', 'B', 'C', maxNetwork: 4)
      ..road('ad', 'A', 'D', maxNetwork: 10)
      ..road('dc', 'D', 'C', maxNetwork: 10);
    final engine = RoutingEngine(f.build());
    List<String> routeIds(RoutingPolicy policy) => engine
        .route(RouteRequest(
          start: east(0),
          destination: east(2),
          policy: policy,
        ))
        .edges
        .map((edge) => edge.id)
        .toList();
    expect(routeIds(TandemDriveRoutingPolicy(TandemDriveNetwork(4))),
        ['ab', 'bc']);
    expect(routeIds(TandemDriveRoutingPolicy(TandemDriveNetwork(5))),
        ['ad', 'dc']);
    expect(routeIds(const DistanceRoutingPolicy()), ['ab', 'bc']);
  });

  test('blocked partial edge cannot be used even for a same-edge route', () {
    final f = GraphFixture()
      ..node('A', east(0))
      ..node('B', east(1));
    f.road('ab', 'A', 'B', maxNetwork: 2);
    final engine = RoutingEngine(f.build());
    expect(
      () => engine.route(RouteRequest(
        start: east(0.25),
        destination: east(0.75),
        policy: TandemDriveRoutingPolicy(TandemDriveNetwork(3)),
      )),
      throwsA(isA<RouteFailureException>().having(
          (e) => e.reason, 'reason', RouteFailureReason.noTraversablePath)),
    );
    expect(
        engine
            .route(RouteRequest(
              start: east(0.25),
              destination: east(0.75),
              policy: TandemDriveRoutingPolicy(TandemDriveNetwork(2)),
            ))
            .edges
            .single
            .id,
        'ab');
  });
}
