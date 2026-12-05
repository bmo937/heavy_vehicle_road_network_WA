import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:roads_map/features/navigation/application/navigation_data/navigation_data_repository.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_navigation_data_source.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_loader.dart';
import 'package:roads_map/features/navigation/source/main_roads/navigation_layer_catalogue.dart';
import 'package:roads_map/features/navigation/source/main_roads/navigation_network_data.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

/// The real app catalogue, read from the asset file on disk.
NavigationLayerCatalogue loadRealCatalogue() =>
    NavigationLayerCatalogue.fromMenuAssetsJson(
      jsonDecode(File('assets/menu_assets.json').readAsStringSync())
          as Map<String, dynamic>,
    );

Map<String, dynamic> roadFeature(int objectId) => {
      'type': 'Feature',
      'properties': {
        'GlobalID': 'road-$objectId',
        'OBJECTID': objectId,
        'ROAD': 'H001',
        'ROAD_NAME': 'Test Road',
        'ROUTE_NE_ID': 100 + objectId,
        'START_SLK': 0.0,
        'END_SLK': 1.0,
        'START_TRUE_DIST': 0.0,
        'END_TRUE_DIST': 1.0,
        'NETWORK_TYPE': 'State Road',
        'NETWORK_CATEGORY': 'Network 1',
        'MAX_NETWORK': 1,
      },
      'geometry': {
        'type': 'LineString',
        'coordinates': [
          [115.0 + objectId, -32.0],
          [115.1 + objectId, -32.1],
        ],
      },
    };

Map<String, dynamic> sourceFeature(int layerId, int objectId) => {
      'type': 'Feature',
      'properties': {
        'GlobalID': 'layer-$layerId-$objectId',
        'OBJECTID': objectId,
        'CONDITION': 'raw $layerId',
      },
      'geometry': {
        'type': 'Point',
        'coordinates': [115.0, -32.0],
      },
    };

/// An in-memory ArcGIS MapServer for every catalogued layer and layer 78.
class FakeMainRoadsService implements HttpClientAdapter {
  FakeMainRoadsService(NavigationLayerCatalogue catalogue) {
    _layers[mainRoadsNetworkLayerId] = (
      name: mainRoadsNetworkLayerName,
      geometryType: 'esriGeometryPolyline',
    );
    for (var number = 1; number <= 10; number++) {
      for (final layer in catalogue.layersFor(TandemDriveNetwork(number)).all) {
        _layers[layer.layerId] = (
          name: layer.layerName,
          geometryType: layer.kind.geometryType,
        );
      }
    }
  }

  final Map<int, ({String name, String geometryType})> _layers = {};
  final List<Uri> requests = [];

  /// Number of features each layer holds. Defaults to one.
  final Map<int, int> featureCounts = {};

  /// Features the page endpoint reveals; fewer than the count simulates a
  /// service that silently truncates.
  final Map<int, int> revealedFeatures = {};

  int sourceWkid = 4283;
  int maxRecordCount = 1000;

  /// Return an HTTP status for a request to fail it.
  int? Function(Uri uri)? failure;

  /// Completes the first page request of a layer only when released.
  final Map<int, Completer<void>> gates = {};

  List<Uri> get queryRequests =>
      requests.where((u) => u.path.endsWith('/query')).toList();

  int pageRequestsFor(int layerId) => queryRequests
      .where(
        (u) =>
            u.pathSegments.contains('$layerId') &&
            u.queryParameters['f'] == 'geojson',
      )
      .length;

  int requestsFor(int layerId) =>
      requests.where((u) => u.pathSegments.contains('$layerId')).length;

  int _count(int layerId) => featureCounts[layerId] ?? 1;

  Map<String, dynamic> _feature(int layerId, int objectId) =>
      layerId == mainRoadsNetworkLayerId
          ? roadFeature(objectId)
          : sourceFeature(layerId, objectId);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = options.uri;
    requests.add(uri);
    final status = failure?.call(uri);
    if (status != null) return _json({'error': 'boom'}, status);

    final segments = uri.pathSegments;
    final queryIndex = segments.indexOf('query');
    final layerId = int.parse(
      segments[queryIndex == -1 ? segments.length - 1 : queryIndex - 1],
    );
    final layer = _layers[layerId]!;
    final query = uri.queryParameters;
    final total = _count(layerId);

    if (queryIndex == -1) {
      return _json({
        'id': layerId,
        'name': layer.name,
        'geometryType': layer.geometryType,
        'maxRecordCount': maxRecordCount,
        'extent': {
          'spatialReference': {'wkid': sourceWkid},
        },
      });
    }
    if (query['returnCountOnly'] == 'true') return _json({'count': total});
    if (query['returnIdsOnly'] == 'true') {
      return _json({
        'objectIds': [for (var i = 1; i <= total; i++) i],
      });
    }

    final gate = gates[layerId];
    if (gate != null) await gate.future;
    final visible = revealedFeatures[layerId] ?? total;
    final offset = int.parse(query['resultOffset']!);
    final size = int.parse(query['resultRecordCount']!);
    final end = (offset + size).clamp(0, visible);
    return _json({
      'type': 'FeatureCollection',
      'features': [for (var i = offset; i < end; i++) _feature(layerId, i + 1)],
      if (end < visible) 'exceededTransferLimit': true,
    });
  }

  ResponseBody _json(Object value, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(value),
        status,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );

  @override
  void close({bool force = false}) {}
}

MainRoadsNavigationDataSource buildSource(
  FakeMainRoadsService service,
  NavigationLayerCatalogue catalogue, {
  int pageSize = 1000,
  String? datumTransformation,
}) =>
    MainRoadsNavigationDataSource(
      loader: MainRoadsNetworkLoader(
        client: MainRoadsNetworkClient(
          dio: Dio(BaseOptions(responseType: ResponseType.plain))
            ..httpClientAdapter = service,
        ),
        pageSize: pageSize,
        interPageDelay: Duration.zero,
        datumTransformation: datumTransformation,
      ),
      catalogue: catalogue,
    );

MainRoadsNetworkSourceContract fakeContract(int layerId, String name) =>
    MainRoadsNetworkSourceContract(
      serviceUrl: 'test://service',
      layerId: layerId,
      layerName: name,
      sourceWkid: 4283,
      sourceLatestWkid: null,
      requestedOutputWkid: 4326,
      retrievedAt: DateTime.utc(2024),
      datumTransformationRequested: false,
      datumTransformation: null,
    );

MainRoadsFeatureCollectionLoadResult fakeCollection(int layerId, String name) =>
    MainRoadsFeatureCollectionLoadResult(
      featureCollection: {'type': 'FeatureCollection', 'features': <Object>[]},
      pageCount: 1,
      expectedFeatureCount: 0,
      retrievedFeatureCount: 0,
      sourceContract: fakeContract(layerId, name),
    );

/// A controllable [NavigationDataSource] over the real catalogue keys.
///
/// Every `loadRoads`/`loadConstraintSources` call is recorded and blocks on a
/// completer the test resolves, so concurrency can be orchestrated exactly.
class ControlledSource implements NavigationDataSource {
  ControlledSource(this.inner);

  final MainRoadsNavigationDataSource inner;
  final List<Completer<MainRoadsNetworkLoadResult>> roadCalls = [];
  final List<({int network, Completer<NavigationConstraintSources> done})>
      sourceCalls = [];

  @override
  NavigationNetworkKey keyFor(TandemDriveNetwork network) =>
      inner.keyFor(network);

  @override
  Future<MainRoadsNetworkLoadResult> loadRoads() {
    final completer = Completer<MainRoadsNetworkLoadResult>();
    roadCalls.add(completer);
    return completer.future;
  }

  @override
  Future<NavigationConstraintSources> loadConstraintSources(
    TandemDriveNetwork network,
  ) {
    final completer = Completer<NavigationConstraintSources>();
    sourceCalls.add((network: network.number, done: completer));
    return completer.future;
  }
}

MainRoadsNetworkLoadResult fakeRoads([String tag = 'roads']) =>
    MainRoadsNetworkLoadResult(
      segments: const [],
      pageCount: 1,
      expectedFeatureCount: 0,
      retrievedFeatureCount: 0,
      sourceContract: fakeContract(mainRoadsNetworkLayerId, tag),
    );

NavigationConstraintSources fakeSources(String tag) =>
    NavigationConstraintSources(
      bridges: fakeCollection(1, '$tag bridges'),
      intersections: fakeCollection(2, '$tag intersections'),
      withConditions: fakeCollection(3, '$tag with'),
      withoutConditions: fakeCollection(4, '$tag without'),
    );

Future<void> settle() => Future<void>.delayed(Duration.zero);

NavigationDataRepository buildRepository(ControlledSource source) =>
    NavigationDataRepository(source: source);
