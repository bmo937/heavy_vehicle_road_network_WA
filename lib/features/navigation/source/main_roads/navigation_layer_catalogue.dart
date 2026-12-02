import 'tandem_drive_network.dart';

/// The four source dataset categories Main Roads publishes per network.
///
/// These are source categories only; no routing semantics are attached.
enum NavigationSourceLayerKind {
  bridges('bridges', 'esriGeometryPoint', 'Bridges'),
  intersections('intersections', 'esriGeometryPoint', 'Intersections'),
  withConditions('with_conditions', 'esriGeometryPolyline', 'With Conditions'),
  withoutConditions(
    'without_conditions',
    'esriGeometryPolyline',
    'Without Conditions',
  );

  const NavigationSourceLayerKind(
    this.assetFeatureType,
    this.geometryType,
    this.assetLayerName,
  );

  /// The `featureType` value used by `assets/menu_assets.json`.
  final String assetFeatureType;

  /// The ArcGIS geometry type the layer metadata must report.
  final String geometryType;

  /// The category suffix used by `assets/menu_assets.json` layer names.
  final String assetLayerName;
}

/// One Main Roads layer: its service id, exact service name and URL.
class NavigationSourceLayer {
  const NavigationSourceLayer({
    required this.layerId,
    required this.layerName,
    required this.kind,
    required this.serviceUrl,
  });

  final int layerId;
  final String layerName;
  final NavigationSourceLayerKind kind;

  /// The MapServer URL the catalogue lists the layer under.
  final String serviceUrl;
}

/// The four source layers of one network.
class NavigationNetworkLayers {
  const NavigationNetworkLayers({
    required this.network,
    required this.bridges,
    required this.intersections,
    required this.withConditions,
    required this.withoutConditions,
  });

  final TandemDriveNetwork network;
  final NavigationSourceLayer bridges;
  final NavigationSourceLayer intersections;
  final NavigationSourceLayer withConditions;
  final NavigationSourceLayer withoutConditions;

  List<NavigationSourceLayer> get all => [
        bridges,
        intersections,
        withConditions,
        withoutConditions,
      ];
}

class NavigationLayerCatalogueException implements Exception {
  const NavigationLayerCatalogueException(this.message);

  final String message;

  @override
  String toString() => 'NavigationLayerCatalogueException: $message';
}

/// Resolves a Tandem Drive network to its Main Roads source layers.
///
/// This reads the app's existing layer catalogue (`assets/menu_assets.json`)
/// rather than keeping a second hard-coded list. It fails closed: a missing,
/// duplicated or inconsistent entry rejects the whole catalogue.
class NavigationLayerCatalogue {
  NavigationLayerCatalogue._(Map<int, NavigationNetworkLayers> networks)
      : _networks = Map.unmodifiable(networks);

  /// Parses the decoded JSON of `assets/menu_assets.json`.
  factory NavigationLayerCatalogue.fromMenuAssetsJson(
    Map<String, dynamic> json,
  ) {
    final layers = json['layers'];
    if (layers is! List) {
      throw const NavigationLayerCatalogueException('"layers" is missing');
    }
    final groups = <int, List<Map<String, dynamic>>>{};
    for (final layer in layers.whereType<Map>()) {
      final members = layer['groupMembers'];
      if (members is! List) continue;
      for (final member in members.whereType<Map>()) {
        final match = _networkGroupName.firstMatch('${member['name']}');
        final subLayers = member['subLayers'];
        if (match == null || subLayers is! List) continue;
        final number = int.parse(match.group(1)!);
        if (!isValidTandemDriveNetworkNumber(number)) continue;
        if (groups.containsKey(number)) {
          throw NavigationLayerCatalogueException(
            'Network $number is listed more than once',
          );
        }
        groups[number] = [
          for (final subLayer in subLayers.whereType<Map>())
            Map<String, dynamic>.from(subLayer),
        ];
      }
    }

    final networks = <int, NavigationNetworkLayers>{};
    for (var number = 1; number <= 10; number++) {
      final entries = groups[number];
      if (entries == null) {
        throw NavigationLayerCatalogueException('Network $number is missing');
      }
      networks[number] = NavigationNetworkLayers(
        network: TandemDriveNetwork(number),
        bridges: _layerOf(number, entries, NavigationSourceLayerKind.bridges),
        intersections: _layerOf(
          number,
          entries,
          NavigationSourceLayerKind.intersections,
        ),
        withConditions: _layerOf(
          number,
          entries,
          NavigationSourceLayerKind.withConditions,
        ),
        withoutConditions: _layerOf(
          number,
          entries,
          NavigationSourceLayerKind.withoutConditions,
        ),
      );
    }
    _rejectSharedLayerIds(networks.values);
    return NavigationLayerCatalogue._(networks);
  }

  static final RegExp _networkGroupName = RegExp(
    r'^Tandem Drive Network (\d+)$',
  );

  final Map<int, NavigationNetworkLayers> _networks;

  NavigationNetworkLayers layersFor(TandemDriveNetwork network) =>
      _networks[network.number]!;

  static NavigationSourceLayer _layerOf(
    int number,
    List<Map<String, dynamic>> entries,
    NavigationSourceLayerKind kind,
  ) {
    final matches = entries
        .where((entry) => entry['featureType'] == kind.assetFeatureType)
        .toList();
    if (matches.length != 1) {
      throw NavigationLayerCatalogueException(
        'Network $number must list exactly one ${kind.name} layer, '
        'found ${matches.length}',
      );
    }
    final entry = matches.single;
    final id = entry['id'];
    final name = entry['name'];
    final url = entry['url'];
    if (id is! int || name is! String || url is! String) {
      throw NavigationLayerCatalogueException(
        'Network $number ${kind.name} layer has a malformed id, name or url',
      );
    }
    final expectedName = 'Tandem Drive Network $number ${kind.assetLayerName}';
    if (name != expectedName) {
      throw NavigationLayerCatalogueException(
        'Layer "$name" must be named "$expectedName"',
      );
    }
    final expectedGeometry = kind == NavigationSourceLayerKind.bridges ||
            kind == NavigationSourceLayerKind.intersections
        ? 'point'
        : 'polyline';
    if (entry['geometryType'] != expectedGeometry) {
      throw NavigationLayerCatalogueException(
        'Layer "$name" must have $expectedGeometry geometry',
      );
    }
    final serviceUrl = _serviceUrl(url, id);
    if (serviceUrl == null) {
      throw NavigationLayerCatalogueException(
        'Layer "$name" url does not address layer $id',
      );
    }
    return NavigationSourceLayer(
      layerId: id,
      layerName: name,
      kind: kind,
      serviceUrl: serviceUrl,
    );
  }

  /// Returns the MapServer URL when [url] addresses layer [id] directly.
  static String? _serviceUrl(String url, int id) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty || segments.last != '$id') return null;
    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      pathSegments: segments.sublist(0, segments.length - 1),
    ).toString();
  }

  static void _rejectSharedLayerIds(Iterable<NavigationNetworkLayers> all) {
    final seen = <int>{};
    for (final layers in all) {
      for (final layer in layers.all) {
        if (!seen.add(layer.layerId)) {
          throw NavigationLayerCatalogueException(
            'Layer ${layer.layerId} is listed for more than one network',
          );
        }
      }
    }
  }
}
