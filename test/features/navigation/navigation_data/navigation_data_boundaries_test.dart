import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:roads_map/providers/network_data_service.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

import 'navigation_data_test_support.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<Uri> requests = [];

  @override
  Future<ResponseBody> fetch(options, requestStream, cancelFuture) async {
    requests.add(options.uri);
    return ResponseBody.fromString(
      '{"type":"FeatureCollection","features":[]}',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'viewport retrieval stays bounding-box based and a single request',
    () async {
      final adapter = _RecordingAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      final bounds = LatLngBounds(
        southwest: const LatLng(-33, 115),
        northeast: const LatLng(-32, 116),
      );

      await fetchOnlineLayerData(31, bounds, dio: dio);

      expect(adapter.requests, hasLength(1));
      final query = adapter.requests.single.queryParameters;
      expect(query['geometry'], '115.0,-33.0,116.0,-32.0');
      expect(query.containsKey('resultOffset'), isFalse);
    },
  );

  test(
    'navigation retrieval sends no viewport geometry (see source tests)',
    () async {
      final catalogue = loadRealCatalogue();
      final service = FakeMainRoadsService(catalogue);
      await buildSource(
        service,
        catalogue,
      ).loadConstraintSources(TandemDriveNetwork(2));
      expect(
        service.requests.any((u) => u.queryParameters.containsKey('geometry')),
        isFalse,
      );
    },
  );

  test('widgets hold no Main Roads transport or navigation-source code', () {
    final offenders = <String>[];
    for (final entity in Directory('lib/widgets').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      if (text.contains('main_roads_network_client') ||
          text.contains('main_roads_network_loader') ||
          text.contains('main_roads_navigation_data_source') ||
          text.contains('navigation_data_repository')) {
        offenders.add(entity.path);
      }
    }
    expect(offenders, isEmpty);
  });

  test('map viewport code does not depend on the navigation-data pipeline', () {
    for (final dir in ['lib/providers', 'lib/services']) {
      for (final entity in Directory(dir).listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final text = entity.readAsStringSync();
        expect(text.contains('navigation_data'), isFalse, reason: entity.path);
      }
    }
  });

  test('the routing core does not depend on the navigation-data pipeline', () {
    for (final dir in [
      'lib/features/navigation/application/routing',
      'lib/features/navigation/domain',
    ]) {
      for (final entity in Directory(dir).listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final text = entity.readAsStringSync();
        expect(text.contains('navigation_data'), isFalse, reason: entity.path);
        expect(
          text.contains('navigation_network_data'),
          isFalse,
          reason: entity.path,
        );
        expect(
          text.contains('navigation_layer_catalogue'),
          isFalse,
          reason: entity.path,
        );
      }
    }
  });
}
