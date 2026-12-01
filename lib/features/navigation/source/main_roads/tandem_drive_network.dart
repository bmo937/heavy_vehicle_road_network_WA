import '../../domain/road_edge.dart';
import '../../domain/routing/routing_policy.dart';

/// A selected Main Roads Tandem Drive network, numbered 1 through 10.
class TandemDriveNetwork {
  TandemDriveNetwork(this.number) {
    if (number < 1 || number > 10) {
      throw RangeError.range(number, 1, 10, 'number');
    }
  }

  final int number;
}

/// An inclusive, contiguous range of Tandem Drive networks.
class TandemDriveNetworkInterval {
  TandemDriveNetworkInterval.fromNetworks(Iterable<int> networks) {
    final values = networks.toSet().toList()..sort();
    if (values.isEmpty || values.first < 1 || values.last > 10) {
      throw ArgumentError('Networks must be non-empty and in the range 1..10');
    }
    if (values.length != values.last - values.first + 1) {
      throw ArgumentError('Networks must form a contiguous interval: $values');
    }
    minNetwork = values.first;
    maxNetwork = values.last;
  }

  late final int minNetwork;
  late final int maxNetwork;

  bool appliesTo(TandemDriveNetwork network) =>
      network.number >= minNetwork && network.number <= maxNetwork;
}

/// Applies MAX_NETWORK only to Main Roads edges; unknown edges are excluded.
class TandemDriveRoutingPolicy extends RoutingPolicy {
  TandemDriveRoutingPolicy(this.network);

  final TandemDriveNetwork network;

  @override
  bool canTraverse(RoadEdge edge, TraversalContext context) {
    final maxNetwork = edge.mainRoadsSource?.provenance.maxNetwork;
    return maxNetwork != null &&
        maxNetwork >= 1 &&
        maxNetwork <= 10 &&
        network.number <= maxNetwork;
  }

  @override
  double cost(RoadEdge edge, TraversalContext context) =>
      context.traversedMetres;

  @override
  double get minimumCostPerMetre => 1;
}
