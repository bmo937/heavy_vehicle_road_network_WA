import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/source/main_roads/exact_topology_road_graph_compiler.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_loader.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_road_graph_loader.dart';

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

ResponseBody _json(Object value) => ResponseBody.fromString(
      jsonEncode(value),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

Map<String, dynamic> _feature(
  String globalId,
  int objectId,
  List<List<double>> coordinates, {
  int maxNetwork = 1,
  String category = 'Network 1',
}) =>
    {
      'type': 'Feature',
      'properties': {
        'GlobalID': globalId,
        'OBJECTID': objectId,
        'ROAD': 'H001',
        'ROAD_NAME': 'Test Road',
        'ROUTE_NE_ID': 123,
        'START_SLK': 0.0,
        'END_SLK': 1.0,
        'START_TRUE_DIST': 0.0,
        'END_TRUE_DIST': 1.0,
        'NETWORK_TYPE': 'State Road',
        'NETWORK_CATEGORY': category,
        'MAX_NETWORK': maxNetwork,
      },
      'geometry': {'type': 'LineString', 'coordinates': coordinates},
    };

final _a = [
  [115.0, -32.0],
  [115.1, -32.1],
];
final _b = [
  [115.1, -32.1],
  [115.2, -32.2],
];

MainRoadsRoadGraphLoader _graphLoader({
  List<Map<String, dynamic>>? features,
  int wkid = 4283,
  int? count,
  String? datumTransformation,
  bool failMetadata = false,
}) {
  final all = features ?? [];
  final adapter = _Adapter((options) {
    final query = options.uri.queryParameters;
    if (options.uri.path.endsWith('/78')) {
      if (failMetadata) {
        return ResponseBody.fromString('boom', 500);
      }
      return _json({
        'id': 78,
        'name': mainRoadsNetworkLayerName,
        'geometryType': 'esriGeometryPolyline',
        'maxRecordCount': 1000,
        'extent': {
          'spatialReference': {'wkid': wkid},
        },
      });
    }
    if (query['returnCountOnly'] == 'true') {
      return _json({'count': count ?? all.length});
    }
    if (query['returnIdsOnly'] == 'true') {
      return _json({
        'objectIds': all.map((f) => f['properties']['OBJECTID']).toList(),
      });
    }
    return _json({
      'type': 'FeatureCollection',
      'features': query['resultOffset'] == '0' ? all : [],
    });
  });
  return MainRoadsRoadGraphLoader(
    loader: MainRoadsNetworkLoader(
      client: MainRoadsNetworkClient(
        dio: Dio(BaseOptions(responseType: ResponseType.plain))
          ..httpClientAdapter = adapter,
        serviceUrl: 'https://example.com/MapServer',
      ),
      datumTransformation: datumTransformation,
      interPageDelay: Duration.zero,
    ),
  );
}

void main() {
  group('MainRoadsRoadGraphLoader', () {
    test(
      'compiles a successful load deterministically with shared topology',
      () async {
        final features = [_feature('g1', 1, _a), _feature('g2', 2, _b)];
        final result = await _graphLoader(features: features).load();
        final again = await _graphLoader(features: features).load();

        final shared = exactCoordinateNodeId(longitude: 115.1, latitude: -32.1);
        expect(
          result.graph.nodes.map((n) => n.id).toList(),
          again.graph.nodes.map((n) => n.id).toList(),
        );
        expect(
          result.graph.edges.map((e) => e.id).toList(),
          again.graph.edges.map((e) => e.id).toList(),
        );
        expect(result.graph.nodes, hasLength(3));
        expect(result.graph.nodes.map((n) => n.id), contains(shared));
        expect(result.graph.edges, hasLength(4));
        expect(result.sourceFeatureCount, 2);

        // Same graph as the compiler applied directly to the same segments.
        final loaded = await _graphLoader(features: features).loader.load();
        final direct = const ExactTopologyRoadGraphCompiler().compile(
          loaded.segments,
        );
        expect(
          result.graph.edges.map((e) => e.id).toList(),
          direct.edges.map((e) => e.id).toList(),
        );
        expect(
          result.graph.nodes.map((n) => n.id).toList(),
          direct.nodes.map((n) => n.id).toList(),
        );
      },
    );

    test('does not join nearby but non-identical coordinates', () async {
      final near = [
        [115.1000001, -32.1],
        [115.2, -32.2],
      ];
      final result = await _graphLoader(
        features: [_feature('g1', 1, _a), _feature('g2', 2, near)],
      ).load();
      expect(result.graph.nodes, hasLength(4));
    });

    test('retains the full source contract', () async {
      final result = await _graphLoader(
        features: [_feature('g1', 1, _a)],
        datumTransformation: '1234',
      ).load();
      final contract = result.sourceContract;
      expect(contract.serviceUrl, 'https://example.com/MapServer');
      expect(contract.layerId, 78);
      expect(contract.layerName, mainRoadsNetworkLayerName);
      expect(contract.sourceWkid, 4283);
      expect(contract.sourceLatestWkid, isNull);
      expect(contract.requestedOutputWkid, 4326);
      expect(contract.retrievedAt.isUtc, isTrue);
      expect(contract.datumTransformationRequested, isTrue);
      expect(contract.datumTransformation, '1234');
    });

    test('result collections are immutable', () async {
      final loaded =
          await _graphLoader(features: [_feature('g1', 1, _a)]).loader.load();
      expect(() => loaded.segments.clear(), throwsUnsupportedError);
      final result = compileLoadResult(loaded);
      final nodeId = result.graph.nodes.first.id;
      expect(
        () => result.graph.outgoingEdges(nodeId).clear(),
        throwsUnsupportedError,
      );
    });

    test('retrieval failure produces no graph', () async {
      await expectLater(
        _graphLoader(failMetadata: true).load(),
        throwsA(isA<MainRoadsNetworkRetrievalException>()),
      );
    });

    test('CRS validation failure produces no graph', () async {
      await expectLater(
        _graphLoader(wkid: 2000, features: [_feature('g1', 1, _a)]).load(),
        throwsA(isA<MainRoadsNetworkCrsException>()),
      );
    });

    test('parser failure produces no graph', () async {
      final bad = _feature('g1', 1, _a)..['geometry'] = null;
      await expectLater(
        _graphLoader(features: [bad]).load(),
        throwsA(isA<MainRoadsNetworkParseException>()),
      );
    });

    test('duplicate source features are rejected without a graph', () async {
      await expectLater(
        _graphLoader(features: [_feature('dup', 1, _a), _feature('dup', 2, _b)])
            .load(),
        throwsA(isA<MainRoadsNetworkLoadException>()),
      );
    });

    test('incomplete retrieval is rejected without a graph', () async {
      await expectLater(
        _graphLoader(features: [_feature('g1', 1, _a)], count: 2).load(),
        throwsA(isA<MainRoadsNetworkRetrievalException>()),
      );
    });

    test('does not reinterpret MAX_NETWORK or network metadata', () async {
      final result = await _graphLoader(
        features: [
          _feature('g1', 1, _a, maxNetwork: 1, category: 'Network 1'),
          _feature('g2', 2, _b, maxNetwork: 10, category: 'Network 10'),
        ],
      ).load();
      expect(result.graph.edges, hasLength(4));
      for (final edge in result.graph.edges) {
        final source = edge.mainRoadsSource!.provenance;
        final expectedMax = source.globalId == 'g1' ? 1 : 10;
        expect(source.maxNetwork, expectedMax);
        expect(
          source.networkCategory,
          source.globalId == 'g1' ? 'Network 1' : 'Network 10',
        );
      }
    });
  });
}
