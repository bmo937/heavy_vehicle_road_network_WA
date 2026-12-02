import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/application/state/road_graph_state.dart';
import 'package:roads_map/features/navigation/application/state/route_state.dart';
import 'package:roads_map/features/navigation/application/state/routing_providers.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/routing/route_failure.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/features/navigation/domain/routing/route_result.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_constraints.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_road_graph_result.dart';

import '../routing/routing_test_support.dart';

MainRoadsRoadGraphResult _result(RoadGraph graph) => MainRoadsRoadGraphResult(
      graph: graph,
      sourceContract: MainRoadsNetworkSourceContract(
        serviceUrl: 'test://service',
        layerId: mainRoadsNetworkLayerId,
        layerName: mainRoadsNetworkLayerName,
        sourceWkid: 4283,
        sourceLatestWkid: null,
        requestedOutputWkid: 4326,
        retrievedAt: DateTime.utc(2024),
        datumTransformationRequested: false,
        datumTransformation: null,
      ),
      pageCount: 1,
      sourceFeatureCount: 2,
    );

RouteRequest _request({RoutingConstraintContext? context}) => RouteRequest(
      start: east(0),
      destination: east(2),
      constraintContext: context,
    );

ProviderContainer _container({
  required RoadGraphSource source,
  RoutingEngineFactory? engineFactory,
}) {
  final container = ProviderContainer(
    overrides: [
      roadGraphSourceProvider.overrideWithValue(source),
      if (engineFactory != null)
        routingEngineFactoryProvider.overrideWithValue(engineFactory),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

class _RecordingEngine extends Fake implements RoutingEngine {
  _RecordingEngine(this.onRoute);

  final RouteResult Function(RouteRequest) onRoute;
  final requests = <RouteRequest>[];

  @override
  RouteResult route(RouteRequest request) {
    requests.add(request);
    return onRoute(request);
  }
}

void main() {
  group('road graph state', () {
    test('moves from loading to ready with a single engine', () async {
      final completer = Completer<MainRoadsRoadGraphResult>();
      var loads = 0;
      final container = _container(
        source: () {
          loads++;
          return completer.future;
        },
      );

      expect(container.read(roadGraphProvider), isA<RoadGraphLoading>());
      completer.complete(_result(lineGraph()));
      await _settle();

      final ready = container.read(roadGraphProvider) as RoadGraphReady;
      expect(ready.engine.graph, same(ready.result.graph));
      container.read(roadGraphProvider);
      await container.read(routeProvider.notifier).calculate(_request());
      expect(loads, 1);
    });

    test('moves from loading to failure retaining the error', () async {
      const error = MainRoadsNetworkRetrievalException('test', 'offline');
      final container = _container(source: () async => throw error);

      expect(container.read(roadGraphProvider), isA<RoadGraphLoading>());
      await _settle();

      final failure = container.read(roadGraphProvider) as RoadGraphFailure;
      expect(failure.error, same(error));
    });

    test('reload recovers from failure', () async {
      var attempts = 0;
      final container = _container(
        source: () async {
          if (attempts++ == 0) throw StateError('first load fails');
          return _result(lineGraph());
        },
      );
      container.read(roadGraphProvider);
      await _settle();
      expect(container.read(roadGraphProvider), isA<RoadGraphFailure>());

      container.read(roadGraphProvider.notifier).reload();
      expect(container.read(roadGraphProvider), isA<RoadGraphLoading>());
      await _settle();
      expect(container.read(roadGraphProvider), isA<RoadGraphReady>());
    });

    test('same-turn reloads start only the latest source load', () async {
      var loads = 0;
      final result = _result(lineGraph());
      final container = _container(
        source: () async {
          loads++;
          return result;
        },
      );
      final notifier = container.read(roadGraphProvider.notifier);
      notifier.reload();
      notifier.reload();

      expect(loads, 0);
      await _settle();

      expect(loads, 1);
      expect((container.read(roadGraphProvider) as RoadGraphReady).result,
          same(result));
    });

    test('disposing before the initial yield does not start a load', () async {
      var loads = 0;
      final container = _container(
        source: () async {
          loads++;
          return _result(lineGraph());
        },
      );
      container.read(roadGraphProvider);
      container.dispose();

      await _settle();

      expect(loads, 0);
    });
  });

  group('route state', () {
    Future<ProviderContainer> readyContainer({
      RoadGraph? graph,
      RoutingEngineFactory? engineFactory,
    }) async {
      final container = _container(
        source: () async => _result(graph ?? lineGraph()),
        engineFactory: engineFactory,
      );
      container.read(roadGraphProvider);
      await _settle();
      return container;
    }

    test('starts idle', () async {
      final container = await readyContainer();
      expect(container.read(routeProvider), isA<RouteIdle>());
    });

    test('reports calculating then success', () async {
      final container = await readyContainer();
      final states = <RouteState>[];
      container.listen(routeProvider, (_, next) => states.add(next));
      final request = _request();

      await container.read(routeProvider.notifier).calculate(request);

      expect(states.first, isA<RouteCalculating>());
      expect((states.first as RouteCalculating).request, same(request));
      final success = states.last as RouteSuccess;
      expect(success.result.request, same(request));
      expect(success.result.distanceMetres, greaterThan(0));
    });

    test('keeps the typed routing failure', () async {
      final container = await readyContainer();
      final request = RouteRequest(start: east(0), destination: east(2, 5));

      await container.read(routeProvider.notifier).calculate(request);

      final failure = container.read(routeProvider) as RouteFailure;
      expect(failure.request, same(request));
      expect(failure.failure.endpoint, RouteEndpoint.destination);
      expect(
        failure.reason,
        anyOf(
          RouteFailureReason.destinationNotMatched,
          RouteFailureReason.snapDistanceExceeded,
        ),
      );
    });

    test('represents unexpected engine errors separately', () async {
      final engine = _RecordingEngine((_) => throw StateError('boom'));
      final container = await readyContainer(engineFactory: (_) => engine);

      await container.read(routeProvider.notifier).calculate(_request());

      expect(container.read(routeProvider), isA<RouteUnexpectedError>());
    });

    test('does not attempt routing while the graph is loading', () async {
      final completer = Completer<MainRoadsRoadGraphResult>();
      final engine = _RecordingEngine((_) => throw StateError('unreachable'));
      final container = _container(
        source: () => completer.future,
        engineFactory: (_) => engine,
      );

      await container.read(routeProvider.notifier).calculate(_request());

      final state = container.read(routeProvider) as RouteGraphUnavailable;
      expect(state.graphState, isA<RoadGraphLoading>());
      expect(engine.requests, isEmpty);
    });

    test('does not attempt routing after a graph load failure', () async {
      var engineBuilt = false;
      final container = _container(
        source: () async => throw StateError('offline'),
        engineFactory: (_) {
          engineBuilt = true;
          throw StateError('unreachable');
        },
      );
      container.read(roadGraphProvider);
      await _settle();

      await container.read(routeProvider.notifier).calculate(_request());

      final state = container.read(routeProvider) as RouteGraphUnavailable;
      expect(state.graphState, isA<RoadGraphFailure>());
      expect(engineBuilt, isFalse);
    });

    test('delegates the unchanged request to the routing engine', () async {
      final real = RoutingEngine(lineGraph());
      final request = _request(
        context: RoutingConstraintContext(
          selection: const NetworkSelection('family', '1'),
          satisfiedConditions: {'token'},
        ),
      );
      final sentinel = real.route(_request());
      final engine = _RecordingEngine((_) => sentinel);
      final container = await readyContainer(engineFactory: (_) => engine);

      await container.read(routeProvider.notifier).calculate(request);

      expect(engine.requests.single, same(request));
      final success = container.read(routeProvider) as RouteSuccess;
      expect(success.result, same(sentinel));
    });

    test('later request supersedes an in-flight one', () async {
      final container = await readyContainer();
      final notifier = container.read(routeProvider.notifier);
      final first = _request();
      final second = RouteRequest(start: east(0), destination: east(1));

      final firstDone = notifier.calculate(first);
      await notifier.calculate(second);
      await firstDone;

      final success = container.read(routeProvider) as RouteSuccess;
      expect(success.result.request, same(second));
    });

    test('rebuild invalidates an in-flight calculation', () async {
      final result = RoutingEngine(lineGraph()).route(_request());
      final engine = _RecordingEngine((_) => result);
      final container = await readyContainer(engineFactory: (_) => engine);
      final notifier = container.read(routeProvider.notifier);

      final pending = notifier.calculate(_request());
      expect(container.read(routeProvider), isA<RouteCalculating>());
      expect(container.refresh(routeProvider), isA<RouteIdle>());
      expect(container.read(routeProvider.notifier), same(notifier));
      await pending;

      expect(container.read(routeProvider), isA<RouteIdle>());
      expect(engine.requests, isEmpty);

      await notifier.calculate(_request());
      expect(container.read(routeProvider), isA<RouteSuccess>());
      expect(engine.requests, hasLength(1));
    });

    test('graph reload invalidates an in-flight calculation', () async {
      final result = _result(lineGraph());
      final replacement = Completer<MainRoadsRoadGraphResult>();
      var loads = 0;
      final engine = _RecordingEngine(
        (_) => RoutingEngine(result.graph).route(_request()),
      );
      final container = _container(
        source: () => loads++ == 0 ? Future.value(result) : replacement.future,
        engineFactory: (_) => engine,
      );
      container.read(roadGraphProvider);
      await _settle();
      final notifier = container.read(routeProvider.notifier);

      final pending = notifier.calculate(_request());
      expect(container.read(routeProvider), isA<RouteCalculating>());
      container.read(roadGraphProvider.notifier).reload();
      expect(container.read(routeProvider), isA<RouteIdle>());
      await pending;

      expect(engine.requests, isEmpty);
      expect(container.read(routeProvider), isA<RouteIdle>());
      replacement.completeError(StateError('reload failed'));
      await _settle();
      expect(container.read(roadGraphProvider), isA<RoadGraphFailure>());
      expect(container.read(routeProvider), isA<RouteIdle>());
    });

    test('graph reload clears a completed route and accepts a replacement',
        () async {
      final replacement = Completer<MainRoadsRoadGraphResult>();
      var loads = 0;
      final container = _container(
        source: () => loads++ == 0
            ? Future.value(_result(lineGraph()))
            : replacement.future,
      );
      container.read(roadGraphProvider);
      await _settle();
      final notifier = container.read(routeProvider.notifier);
      await notifier.calculate(_request());
      expect(container.read(routeProvider), isA<RouteSuccess>());

      container.read(roadGraphProvider.notifier).reload();
      expect(container.read(routeProvider), isA<RouteIdle>());
      await notifier.calculate(_request());
      expect(container.read(routeProvider), isA<RouteGraphUnavailable>());

      replacement.complete(_result(lineGraph()));
      await _settle();
      expect(container.read(roadGraphProvider), isA<RoadGraphReady>());
      expect(container.read(routeProvider), isA<RouteIdle>());
      await notifier.calculate(_request());
      expect(container.read(routeProvider), isA<RouteSuccess>());
    });
  });

  group('constraint safety', () {
    RoadGraph constrainedGraph() {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(1))
        ..node('C', east(2));
      f
        ..road('ab', 'A', 'B')
        ..road('bc', 'B', 'C');
      final base = f.build();
      return RoadGraph(
        nodes: base.nodes,
        edges: base.edges,
        constraints: RoutingConstraints(
          validNetworks: {
            'family': ['1'],
          },
        ),
      );
    }

    Future<ProviderContainer> constrained() async {
      final container = _container(
        source: () async => _result(constrainedGraph()),
      );
      container.read(roadGraphProvider);
      await _settle();
      return container;
    }

    test('constrained graph without a context fails closed', () async {
      final container = await constrained();

      await container.read(routeProvider.notifier).calculate(_request());

      final failure = container.read(routeProvider) as RouteFailure;
      expect(failure.reason, RouteFailureReason.invalidRequest);
    });

    test('unregistered selection on an unconstrained graph fails closed',
        () async {
      final container = _container(source: () async => _result(lineGraph()));
      container.read(roadGraphProvider);
      await _settle();
      final request = _request(
        context: RoutingConstraintContext(
          selection: const NetworkSelection('main-roads:tandem-drive', '1'),
        ),
      );

      await container.read(routeProvider.notifier).calculate(request);

      final failure = container.read(routeProvider) as RouteFailure;
      expect(failure.reason, RouteFailureReason.invalidRequest);
    });
  });
}
