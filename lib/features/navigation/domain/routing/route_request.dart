import '../source_coordinate.dart';
import 'routing_policy.dart';
import 'routing_constraints.dart';

/// A request for a route between two coordinates.
///
/// Coordinates are validated when the request is routed, so an invalid one
/// produces a typed routing failure rather than a constructor exception.
class RouteRequest {
  const RouteRequest({
    required this.start,
    required this.destination,
    this.maxSnapDistanceMetres = defaultMaxSnapDistanceMetres,
    this.policy = const DistanceRoutingPolicy(),
    this.constraintContext,
  });

  static const double defaultMaxSnapDistanceMetres = 500;

  final SourceCoordinate start;
  final SourceCoordinate destination;

  /// Furthest a coordinate may be from the road it is matched to.
  final double maxSnapDistanceMetres;

  /// Traversal rules and costs for this request.
  final RoutingPolicy policy;

  /// Required for graphs with registered network constraints.
  final RoutingConstraintContext? constraintContext;
}
