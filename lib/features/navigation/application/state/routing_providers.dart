import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/dio_provider.dart';
import '../../domain/routing/route_failure.dart';
import '../../domain/routing/route_request.dart';
import '../../source/main_roads/main_roads_network_client.dart';
import '../../source/main_roads/main_roads_network_loader.dart';
import '../../source/main_roads/main_roads_road_graph_loader.dart';
import '../../source/main_roads/main_roads_road_graph_result.dart';
import '../../source/main_roads/main_roads_routing.dart';
import '../routing/routing_engine.dart';
import 'road_graph_state.dart';
import 'route_state.dart';

/// Loads the production graph. Override in tests to avoid network access.
typedef RoadGraphSource = Future<MainRoadsRoadGraphResult> Function();

/// Builds the routing engine for a loaded graph. Override in tests to observe
/// delegation.
typedef RoutingEngineFactory = RoutingEngine Function(
  MainRoadsRoadGraphResult result,
);

/// The production source: layer 78 compiled with exact-topology semantics.
///
/// No verified bridge/intersection-to-graph bindings exist in the production
/// pipeline, so the graph carries no Tandem Drive constraints and requests
/// must not supply a constraint context (the engine rejects one for an
/// unregistered selection rather than routing unconstrained).
final roadGraphSourceProvider = Provider<RoadGraphSource>((ref) {
  final loader = MainRoadsRoadGraphLoader(
    loader: MainRoadsNetworkLoader(
      client: MainRoadsNetworkClient(dio: ref.watch(dioProvider)),
    ),
  );
  return loader.load;
});

final routingEngineFactoryProvider = Provider<RoutingEngineFactory>(
  (ref) => (result) => result.createRoutingEngine(),
);

/// Loads the graph once on first read and keeps one engine for the app.
final roadGraphProvider =
    NotifierProvider<RoadGraphNotifier, RoadGraphState>(RoadGraphNotifier.new);

class RoadGraphNotifier extends Notifier<RoadGraphState> {
  var _generation = 0;
  var _disposed = false;

  @override
  RoadGraphState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _load(++_generation);
    return const RoadGraphLoading();
  }

  /// Discards any failure (or in-flight load) and loads again.
  void reload() {
    state = const RoadGraphLoading();
    _load(++_generation);
  }

  Future<void> _load(int generation) async {
    final RoadGraphState next;
    // Never publish state synchronously from within build().
    await Future<void>.microtask(() {});
    if (_disposed || generation != _generation) return;
    try {
      final result = await ref.read(roadGraphSourceProvider)();
      if (_disposed || generation != _generation) return;
      next = RoadGraphReady(
        result: result,
        engine: ref.read(routingEngineFactoryProvider)(result),
      );
    } catch (error, stackTrace) {
      if (_disposed || generation != _generation) return;
      state = RoadGraphFailure(error, stackTrace);
      return;
    }
    if (_disposed || generation != _generation) return;
    state = next;
  }
}

/// Routes through the shared engine; holds no routing logic itself.
final routeProvider =
    NotifierProvider<RouteController, RouteState>(RouteController.new);

class RouteController extends Notifier<RouteState> {
  var _generation = 0;
  var _disposed = false;

  @override
  RouteState build() {
    _generation++;
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    ref.listen(roadGraphProvider, (_, __) => reset());
    return const RouteIdle();
  }

  /// Submits [request] unchanged, including its constraint context, to the
  /// engine. A later request supersedes an earlier in-flight one.
  Future<void> calculate(RouteRequest request) async {
    final generation = ++_generation;
    final graphState = ref.read(roadGraphProvider);
    if (graphState is! RoadGraphReady) {
      state = RouteGraphUnavailable(request, graphState);
      return;
    }
    state = RouteCalculating(request);
    // Let listeners observe the calculating state before the synchronous
    // engine call runs.
    await Future<void>.delayed(Duration.zero);
    if (_disposed || generation != _generation) return;
    try {
      final result = graphState.engine.route(request);
      if (_disposed || generation != _generation) return;
      state = RouteSuccess(result);
    } on RouteFailureException catch (failure) {
      if (_disposed || generation != _generation) return;
      state = RouteFailure(request, failure);
    } catch (error, stackTrace) {
      if (_disposed || generation != _generation) return;
      state = RouteUnexpectedError(request, error, stackTrace);
    }
  }

  void reset() {
    _generation++;
    state = const RouteIdle();
  }
}
