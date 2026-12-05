import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_loader.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_tandem_drive_constraint_loader.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final ResponseBody Function(RequestOptions) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object value, {int statusCode = 200}) =>
    ResponseBody.fromString(
      jsonEncode(value),
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

Map<String, dynamic> _bridge(int layerId, int network, String structure) => {
      'type': 'Feature',
      'properties': {
        'GlobalID': 'bridge-$layerId',
        'OBJECTID': layerId,
        'NETWORK': network,
        'STR_NO': structure,
        'CONDITION': 'Retain source wording',
        'ROAD': 'H001',
      },
      'geometry': {
        'type': 'Point',
        'coordinates': [115.0, -32.0],
      },
    };

Map<String, dynamic> _intersection(int layerId, int network) => {
      'type': 'Feature',
      'properties': {
        'GlobalID': 'intersection-$layerId',
        'OBJECTID': layerId,
        'NETWORK': network,
        'NO_NODE_ID': 123.0,
        'NODE_NAME': 'Test junction',
        'CONDITION': 'No left turn',
      },
      'geometry': {
        'type': 'Point',
        'coordinates': [116.0, -33.0],
      },
    };

class _Transport {
  _Transport({
    this.features = const {},
    this.failedLayer,
    this.wrongMetadataIdLayer,
    this.partialCountLayer,
    this.sourceWkidByLayer = const {},
  });

  final Map<int, List<Map<String, dynamic>>> features;
  final int? failedLayer;
  final int? wrongMetadataIdLayer;
  final int? partialCountLayer;
  final Map<int, int> sourceWkidByLayer;

  ResponseBody call(RequestOptions options) {
    final path = options.uri.path;
    final match = RegExp(r'/MapServer/(\d+)(?:/query)?$').firstMatch(path);
    if (match == null) {
      return _json({'error': 'unexpected path'}, statusCode: 404);
    }
    final layerId = int.parse(match.group(1)!);
    if (layerId == failedLayer) return _json({}, statusCode: 503);

    if (!path.endsWith('/query')) {
      final network = (layerId - 29) ~/ 5 + 1;
      final isBridge = (layerId - 29) % 5 == 0;
      return _json({
        'id': layerId == wrongMetadataIdLayer ? layerId + 1 : layerId,
        'name':
            'Tandem Drive Network $network ${isBridge ? 'Bridges' : 'Intersections'}',
        'geometryType': 'esriGeometryPoint',
        'maxRecordCount': 1000,
        'extent': {
          'spatialReference': {
            'wkid': sourceWkidByLayer[layerId] ?? 4283,
            'latestWkid': 4283,
          },
        },
      });
    }

    final query = options.uri.queryParameters;
    final rows = features[layerId] ?? const <Map<String, dynamic>>[];
    if (query['returnCountOnly'] == 'true') {
      return _json({
        'count': rows.length + (layerId == partialCountLayer ? 1 : 0),
      });
    }
    if (query['returnIdsOnly'] == 'true') {
      return _json({
        'objectIds': [
          for (final feature in rows) feature['properties']['OBJECTID'],
        ],
      });
    }
    return _json({
      'type': 'FeatureCollection',
      'features': query['resultOffset'] == '0' ? rows : [],
    });
  }
}

MainRoadsTandemDriveConstraintLoader _loader(
  _Transport transport, {
  String? datumTransformation,
}) {
  final client = MainRoadsNetworkClient(
    dio: Dio(BaseOptions(responseType: ResponseType.plain))
      ..httpClientAdapter = _Adapter(transport.call),
    serviceUrl: 'https://example.test/MapServer',
  );
  return MainRoadsTandemDriveConstraintLoader(
    loader: MainRoadsNetworkLoader(
      client: client,
      datumTransformation: datumTransformation,
      interPageDelay: Duration.zero,
    ),
  );
}

void main() {
  group('MainRoadsTandemDriveConstraintLoader', () {
    test(
      'loads complete layers, compiles constraints, and retains contracts',
      () async {
        final transport = _Transport(
          features: {
            34: [_bridge(34, 2, 'B-1')],
            39: [_bridge(39, 3, 'B-1')],
            30: [_intersection(30, 1)],
            35: [_intersection(35, 2)],
          },
        );
        final result = await _loader(
          transport,
          datumTransformation: '{"wkid":1234}',
        ).load();

        expect(result.constraints.bridges, hasLength(1));
        final bridge = result.constraints.bridges.single;
        expect(bridge.structureNumber, 'B-1');
        expect(
          [bridge.applicability.minNetwork, bridge.applicability.maxNetwork],
          [2, 3],
        );
        expect(bridge.sources.map((source) => source.network.number), [2, 3]);
        expect(bridge.sources.first.sourceContract.layerId, 34);
        expect(
          bridge.sources.first.sourceContract.layerName,
          'Tandem Drive Network 2 Bridges',
        );
        expect(bridge.sources.first.sourceContract.sourceWkid, 4283);
        expect(bridge.sources.first.sourceContract.sourceLatestWkid, 4283);
        expect(bridge.sources.first.sourceContract.requestedOutputWkid, 4326);
        expect(
          bridge.sources.first.sourceContract.datumTransformationRequested,
          isTrue,
        );
        expect(
          bridge.sources.first.sourceContract.datumTransformation,
          '{"wkid":1234}',
        );
        expect(bridge.sources.first.feature['geometry'], {
          'type': 'Point',
          'coordinates': [115.0, -32.0],
        });
        expect(
          (bridge.sources.first.feature['properties'] as Map)['CONDITION'],
          'Retain source wording',
        );

        final restriction = result.constraints.intersectionRestrictions.single;
        expect(
          [
            restriction.applicability.minNetwork,
            restriction.applicability.maxNetwork,
          ],
          [1, 2],
        );
        expect(restriction.condition, 'No left turn');
        expect(restriction.sources.first.sourceContract.layerId, 30);
        expect(result.sourceContracts, hasLength(20));
        expect(
          result.sourceContracts.map((contract) => contract.layerId).toSet(),
          hasLength(20),
        );
        expect(
          result.sourceContracts.every(
            (contract) => contract.datumTransformation == '{"wkid":1234}',
          ),
          isTrue,
        );
        expect(
          result.sourceContracts
              .where(
                (contract) => contract.layerId == 44 || contract.layerId == 45,
              )
              .length,
          2,
        );
        expect(() => result.sourceContracts.clear(), throwsUnsupportedError);
      },
    );

    test(
      'rejects transport failures and incomplete layer pagination',
      () async {
        await expectLater(
          _loader(_Transport(failedLayer: 45)).load(),
          throwsA(isA<MainRoadsNetworkRetrievalException>()),
        );
        await expectLater(
          _loader(_Transport(partialCountLayer: 45)).load(),
          throwsA(isA<MainRoadsNetworkRetrievalException>()),
        );
      },
    );

    test(
      'rejects wrong layer identity and incompatible CRS contracts',
      () async {
        await expectLater(
          _loader(_Transport(wrongMetadataIdLayer: 29)).load(),
          throwsA(isA<MainRoadsNetworkRetrievalException>()),
        );
        await expectLater(
          _loader(_Transport(sourceWkidByLayer: {30: 7844})).load(),
          throwsA(isA<MainRoadsNetworkCrsException>()),
        );
      },
    );

    test('rejects mismatched network labels and compiler gaps', () async {
      await expectLater(
        _loader(
          _Transport(
            features: {
              29: [_bridge(29, 2, 'B-1')],
            },
          ),
        ).load(),
        throwsA(isA<FormatException>()),
      );
      await expectLater(
        _loader(
          _Transport(
            features: {
              29: [_bridge(29, 1, 'B-1')],
              39: [_bridge(39, 3, 'B-1')],
            },
          ),
        ).load(),
        throwsArgumentError,
      );
      final malformed = _bridge(29, 1, 'B-1')
        ..['geometry'] = {
          'type': 'Point',
          'coordinates': [181, 0],
        };
      await expectLater(
        _loader(
          _Transport(
            features: {
              29: [malformed],
            },
          ),
        ).load(),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
