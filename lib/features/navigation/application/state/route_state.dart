import '../../domain/routing/route_failure.dart';
import '../../domain/routing/route_request.dart';
import '../../domain/routing/route_result.dart';
import 'road_graph_state.dart';

/// Application state of the latest route request.
sealed class RouteState {
  const RouteState();
}

/// No route has been requested.
class RouteIdle extends RouteState {
  const RouteIdle();
}

class RouteCalculating extends RouteState {
  const RouteCalculating(this.request);

  final RouteRequest request;
}

class RouteSuccess extends RouteState {
  const RouteSuccess(this.result);

  final RouteResult result;
}

/// The routing engine rejected the request with a typed failure.
class RouteFailure extends RouteState {
  const RouteFailure(this.request, this.failure);

  final RouteRequest request;
  final RouteFailureException failure;

  RouteFailureReason get reason => failure.reason;
}

/// The request was not attempted because the graph was not ready.
/// [graphState] is [RoadGraphLoading] or [RoadGraphFailure].
class RouteGraphUnavailable extends RouteState {
  const RouteGraphUnavailable(this.request, this.graphState);

  final RouteRequest request;
  final RoadGraphState graphState;
}

/// An unexpected non-routing error occurred while calculating.
class RouteUnexpectedError extends RouteState {
  const RouteUnexpectedError(this.request, this.error, this.stackTrace);

  final RouteRequest request;
  final Object error;
  final StackTrace stackTrace;
}
