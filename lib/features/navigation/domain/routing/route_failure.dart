import 'routing_diagnostics.dart';

enum RouteFailureReason {
  /// The graph has no edges to route over.
  graphUnavailable,

  /// The graph violates an invariant routing relies on.
  invalidGraphState,

  /// A request value other than a coordinate (e.g. snap distance) is invalid.
  invalidRequest,

  /// A coordinate is non-finite or outside WGS84 bounds.
  invalidCoordinate,

  /// No road geometry lies near the coordinate.
  startNotMatched,
  destinationNotMatched,

  /// Roads exist near the coordinate but none within the maximum snap distance.
  snapDistanceExceeded,

  /// Even ignoring policy, the destination cannot be reached from the start.
  disconnected,

  /// The destination is reachable in the graph but the policy forbids every
  /// route.
  noTraversablePath,

  /// The policy returned a negative, infinite or NaN cost.
  invalidPolicy,
}

/// Which end of the request a failure concerns.
enum RouteEndpoint { start, destination }

/// A routing failure. Routing never returns an empty successful route.
class RouteFailureException implements Exception {
  const RouteFailureException(
    this.reason,
    this.message, {
    this.endpoint,
    this.diagnostics,
  });

  final RouteFailureReason reason;
  final String message;
  final RouteEndpoint? endpoint;

  /// Measurements gathered before the failure, when available.
  final RoutingDiagnostics? diagnostics;

  @override
  String toString() => 'RouteFailureException(${reason.name}): $message';
}
