import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/road_spatial_index.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_policy.dart';

import 'routing_test_support.dart';

/// A synthetic [size] x [size] street grid (~0.5 km blocks) with two-way
/// roads: 40,000 directed edges for size 100. Deterministic, no randomness.
RoadGraph syntheticGrid(int size) {
  final f = GraphFixture();
  for (var x = 0; x < size; x++) {
    for (var y = 0; y < size; y++) {
      f.node('n$x-$y', east(x * 0.5, y * 0.005));
    }
  }
  for (var x = 0; x < size; x++) {
    for (var y = 0; y < size; y++) {
      if (x + 1 < size) f.road('h$x-$y', 'n$x-$y', 'n${x + 1}-$y');
      if (y + 1 < size) f.road('v$x-$y', 'n$x-$y', 'n$x-${y + 1}');
    }
  }
  return f.build();
}

class _DijkstraDistance extends DistanceRoutingPolicy {
  const _DijkstraDistance();
  @override
  double get minimumCostPerMetre => 0;
}

void main() {
  final graph = syntheticGrid(100);
  late RoutingEngine engine;
  setUpAll(() => engine = RoutingEngine(graph));

  RouteRequest request({RoutingPolicy? policy}) => RouteRequest(
        start: east(30.2, 0.1773),
        destination: east(40.3, 0.2621),
        policy: policy ?? const DistanceRoutingPolicy(),
      );

  test('graph is substantially larger than a unit-test toy', () {
    expect(graph.edges.length, greaterThan(39000));
    expect(engine.spatialIndex.edgeCount, graph.edges.length);
  });

  test('snapping considers only a bounded, local candidate set', () {
    final d = engine.route(request()).diagnostics;
    for (final snap in [d.startSnap, d.destinationSnap]) {
      expect(snap.candidateEdgesConsidered, greaterThan(0));
      expect(snap.candidateEdgesConsidered, lessThan(100));
      expect(
        snap.candidateEdgesConsidered,
        lessThan(graph.edges.length ~/ 400),
      );
    }
  });

  test('A* expands substantially fewer nodes than Dijkstra, same route', () {
    final astar = engine.route(request());
    final dijkstra = engine.route(request(policy: const _DijkstraDistance()));
    expect(astar.diagnostics.heuristicEnabled, isTrue);
    expect(dijkstra.diagnostics.heuristicEnabled, isFalse);
    expect(astar.distanceMetres, closeTo(dijkstra.distanceMetres, 1e-6));
    expect(
      astar.diagnostics.nodesExpanded,
      lessThan(dijkstra.diagnostics.nodesExpanded * 0.6),
    );
    expect(dijkstra.diagnostics.nodesExpanded, lessThanOrEqualTo(10000));
  });

  test('index is built once and reused, and results are deterministic', () {
    final index = engine.spatialIndex;
    final first = engine.route(request());
    final second = engine.route(request());
    expect(engine.spatialIndex, same(index));
    expect(index, isA<RoadSpatialIndex>());
    expect(second.edges.map((e) => e.id), first.edges.map((e) => e.id));
    expect(second.geometry, first.geometry);
    expect(second.diagnostics.nodesExpanded, first.diagnostics.nodesExpanded);
  });
}
