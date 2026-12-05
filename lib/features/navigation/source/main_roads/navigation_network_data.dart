import 'main_roads_network_load_result.dart';
import 'navigation_layer_catalogue.dart';
import 'tandem_drive_network.dart';

/// Identifies one complete, network-scoped navigation retrieval.
///
/// Two keys are equal only when they address the same service, network,
/// layers, output CRS, datum transformation and accepted source CRS contract.
/// Anything that changes what the retrieved coordinates mean changes the key,
/// so data from different networks or source contracts is never confused.
class NavigationNetworkKey {
  NavigationNetworkKey({
    required this.serviceUrl,
    required this.network,
    required this.roadLayerId,
    required this.layers,
    required this.requestedOutputWkid,
    required String? datumTransformation,
    required Iterable<int> acceptedSourceWkids,
  })  : datumTransformation = _normalise(datumTransformation),
        acceptedSourceWkids = List.unmodifiable(
          acceptedSourceWkids.toSet().toList()..sort(),
        );

  final String serviceUrl;
  final TandemDriveNetwork network;
  final int roadLayerId;
  final NavigationNetworkLayers layers;
  final int requestedOutputWkid;
  final String? datumTransformation;
  final List<int> acceptedSourceWkids;

  /// A canonical encoding of every identity component.
  late final String identity = [
    serviceUrl,
    'network=${network.number}',
    'roads=$roadLayerId',
    for (final layer in layers.all) '${layer.kind.name}=${layer.layerId}',
    'outSR=$requestedOutputWkid',
    'datum=${datumTransformation ?? ''}',
    'wkids=${acceptedSourceWkids.join(',')}',
  ].join('|');

  static String? _normalise(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  @override
  bool operator ==(Object other) =>
      other is NavigationNetworkKey && other.identity == identity;

  @override
  int get hashCode => identity.hashCode;

  @override
  String toString() => 'NavigationNetworkKey($identity)';
}

/// The complete Main Roads point/restriction source layers for one network.
///
/// The four categories stay distinct. They are source datasets: nothing here
/// interprets conditions or associates them with a road graph.
class NavigationConstraintSources {
  const NavigationConstraintSources({
    required this.bridges,
    required this.intersections,
    required this.withConditions,
    required this.withoutConditions,
  });

  final MainRoadsFeatureCollectionLoadResult bridges;
  final MainRoadsFeatureCollectionLoadResult intersections;
  final MainRoadsFeatureCollectionLoadResult withConditions;
  final MainRoadsFeatureCollectionLoadResult withoutConditions;
}

/// Everything retrieved for one network, published only when every layer
/// was retrieved completely.
class NavigationNetworkData {
  NavigationNetworkData({
    required this.key,
    required this.roads,
    required this.constraintSources,
    required this.loadedAt,
  });

  final NavigationNetworkKey key;

  /// The complete layer-78 road network (shared across networks; the
  /// per-network eligibility lives in each segment's attributes).
  final MainRoadsNetworkLoadResult roads;
  final NavigationConstraintSources constraintSources;

  /// When assembly completed. Main Roads exposes no dataset revision, so this
  /// and the per-layer source contracts are the only revision evidence.
  final DateTime loadedAt;

  TandemDriveNetwork get network => key.network;

  MainRoadsFeatureCollectionLoadResult get bridges => constraintSources.bridges;
  MainRoadsFeatureCollectionLoadResult get intersections =>
      constraintSources.intersections;
  MainRoadsFeatureCollectionLoadResult get withConditions =>
      constraintSources.withConditions;
  MainRoadsFeatureCollectionLoadResult get withoutConditions =>
      constraintSources.withoutConditions;

  /// The contract of every retrieved layer, roads first.
  List<MainRoadsNetworkSourceContract> get sourceContracts => [
        roads.sourceContract,
        bridges.sourceContract,
        intersections.sourceContract,
        withConditions.sourceContract,
        withoutConditions.sourceContract,
      ];
}
