import '../../source/main_roads/main_roads_road_graph_result.dart';
import '../routing/routing_engine.dart';

/// Application state of the production road graph.
sealed class RoadGraphState {
  const RoadGraphState();
}

class RoadGraphLoading extends RoadGraphState {
  const RoadGraphLoading();
}

/// The graph loaded and compiled; [engine] is the single shared routing
/// engine for [result.graph].
class RoadGraphReady extends RoadGraphState {
  const RoadGraphReady({required this.result, required this.engine});

  final MainRoadsRoadGraphResult result;
  final RoutingEngine engine;
}

/// Loading or compilation failed. The original [error] is retained
/// (typically a `MainRoadsNetworkLoadException`); no partial graph exists.
class RoadGraphFailure extends RoadGraphState {
  const RoadGraphFailure(this.error, this.stackTrace);

  final Object error;
  final StackTrace stackTrace;
}
