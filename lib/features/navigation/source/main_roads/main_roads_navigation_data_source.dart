import 'main_roads_network_client.dart';
import 'main_roads_network_load_result.dart';
import 'main_roads_network_loader.dart';
import 'navigation_layer_catalogue.dart';
import 'navigation_network_data.dart';
import 'tandem_drive_network.dart';

/// Retrieves the complete datasets needed for navigation on one network.
abstract interface class NavigationDataSource {
  /// The identity of [network]'s retrieval under this source's contract.
  /// Throws if the network cannot be resolved to a verified layer set.
  NavigationNetworkKey keyFor(TandemDriveNetwork network);

  /// Retrieves the complete layer-78 road network.
  Future<MainRoadsNetworkLoadResult> loadRoads();

  /// Retrieves [network]'s complete Bridges, Intersections, With Conditions
  /// and Without Conditions layers. Any failure fails the whole call.
  Future<NavigationConstraintSources> loadConstraintSources(
    TandemDriveNetwork network,
  );
}

/// Main Roads navigation retrieval built on [MainRoadsNetworkLoader].
///
/// Every layer, regardless of size, goes through
/// [MainRoadsNetworkLoader.loadFeatureCollection], so pagination, truncation,
/// OBJECTID stability and CRS checks are identical to the layer-78 loader.
/// Retrieval never uses a viewport or bounding box; map display keeps its own
/// viewport retrieval.
class MainRoadsNavigationDataSource implements NavigationDataSource {
  const MainRoadsNavigationDataSource({
    required this.loader,
    required this.catalogue,
  });

  final MainRoadsNetworkLoader loader;
  final NavigationLayerCatalogue catalogue;

  @override
  NavigationNetworkKey keyFor(TandemDriveNetwork network) {
    final layers = _layersFor(network);
    return NavigationNetworkKey(
      serviceUrl: _normaliseUrl(loader.client.serviceUrl),
      network: network,
      roadLayerId: mainRoadsNetworkLayerId,
      layers: layers,
      requestedOutputWkid: loader.requestedOutputWkid,
      datumTransformation: loader.datumTransformation,
      acceptedSourceWkids: loader.acceptedSourceWkids,
    );
  }

  @override
  Future<MainRoadsNetworkLoadResult> loadRoads() => loader.load();

  @override
  Future<NavigationConstraintSources> loadConstraintSources(
    TandemDriveNetwork network,
  ) async {
    final layers = _layersFor(network);
    final bridges = await _load(layers.bridges);
    final intersections = await _load(layers.intersections);
    final withConditions = await _load(layers.withConditions);
    final withoutConditions = await _load(layers.withoutConditions);
    return NavigationConstraintSources(
      bridges: bridges,
      intersections: intersections,
      withConditions: withConditions,
      withoutConditions: withoutConditions,
    );
  }

  Future<MainRoadsFeatureCollectionLoadResult> _load(
    NavigationSourceLayer layer,
  ) =>
      loader.loadFeatureCollection(
        layerId: layer.layerId,
        layerName: layer.layerName,
        geometryType: layer.kind.geometryType,
      );

  NavigationNetworkLayers _layersFor(TandemDriveNetwork network) {
    final layers = catalogue.layersFor(network);
    final expected = _normaliseUrl(loader.client.serviceUrl);
    for (final layer in layers.all) {
      if (_normaliseUrl(layer.serviceUrl) != expected) {
        throw MainRoadsNetworkRetrievalException(
          'navigation layer catalogue',
          'layer ${layer.layerId} is catalogued under a different service '
              'than the configured Main Roads service',
        );
      }
    }
    return layers;
  }

  static String _normaliseUrl(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}
