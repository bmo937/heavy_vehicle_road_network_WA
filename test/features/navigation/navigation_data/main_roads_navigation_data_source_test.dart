import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_navigation_data_source.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_loader.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

import 'navigation_data_test_support.dart';

void main() {
  final catalogue = loadRealCatalogue();
  final network3 = TandemDriveNetwork(3);
  final layers3 = catalogue.layersFor(network3);

  late FakeMainRoadsService service;

  setUp(() => service = FakeMainRoadsService(catalogue));

  test(
    'retrieves the four source categories distinctly (single page)',
    () async {
      final sources = await buildSource(
        service,
        catalogue,
      ).loadConstraintSources(network3);

      expect(sources.bridges.sourceContract.layerId, layers3.bridges.layerId);
      expect(
        sources.intersections.sourceContract.layerId,
        layers3.intersections.layerId,
      );
      expect(
        sources.withConditions.sourceContract.layerId,
        layers3.withConditions.layerId,
      );
      expect(
        sources.withoutConditions.sourceContract.layerId,
        layers3.withoutConditions.layerId,
      );
      for (final result in [
        sources.bridges,
        sources.intersections,
        sources.withConditions,
        sources.withoutConditions,
      ]) {
        expect(result.pageCount, 1);
        expect(result.retrievedFeatureCount, 1);
      }
      // Source features are kept verbatim per category, not merged.
      final withProps =
          (sources.withConditions.featureCollection['features'] as List)
              .single['properties'];
      expect(withProps['CONDITION'], 'raw ${layers3.withConditions.layerId}');
    },
  );

  test('multi-page retrieval collects every feature and terminates', () async {
    service.featureCounts[layers3.bridges.layerId] = 5;
    final sources = await buildSource(
      service,
      catalogue,
      pageSize: 2,
    ).loadConstraintSources(network3);

    expect(sources.bridges.retrievedFeatureCount, 5);
    expect(sources.bridges.expectedFeatureCount, 5);
    expect(sources.bridges.pageCount, 3);
    expect(service.pageRequestsFor(layers3.bridges.layerId), 3);
    final ids = [
      for (final f in sources.bridges.featureCollection['features'] as List)
        f['properties']['OBJECTID'],
    ];
    expect(ids, [1, 2, 3, 4, 5]);
  });

  test('the service record limit caps the page size', () async {
    service
      ..maxRecordCount = 2
      ..featureCounts[layers3.intersections.layerId] = 5;
    final sources = await buildSource(
      service,
      catalogue,
    ).loadConstraintSources(network3);
    expect(sources.intersections.retrievedFeatureCount, 5);
    expect(sources.intersections.pageCount, 3);
  });

  test('an empty layer is a successful complete retrieval', () async {
    service.featureCounts[layers3.withoutConditions.layerId] = 0;
    final sources = await buildSource(
      service,
      catalogue,
    ).loadConstraintSources(network3);
    expect(sources.withoutConditions.retrievedFeatureCount, 0);
  });

  test('never treats a silently truncated layer as complete', () async {
    service
      ..featureCounts[layers3.bridges.layerId] = 5
      ..revealedFeatures[layers3.bridges.layerId] = 3;
    await expectLater(
      buildSource(
        service,
        catalogue,
        pageSize: 2,
      ).loadConstraintSources(network3),
      throwsA(isA<MainRoadsNetworkRetrievalException>()),
    );
  });

  test('fails the whole retrieval when an intermediate page fails', () async {
    service.featureCounts[layers3.intersections.layerId] = 5;
    service.failure = (uri) =>
        uri.pathSegments.contains('${layers3.intersections.layerId}') &&
                uri.queryParameters['resultOffset'] == '2'
            ? 500
            : null;
    await expectLater(
      buildSource(
        service,
        catalogue,
        pageSize: 2,
      ).loadConstraintSources(network3),
      throwsA(isA<MainRoadsNetworkRetrievalException>()),
    );
    // Layers after the failing one were never requested.
    expect(service.requestsFor(layers3.withConditions.layerId), 0);
  });

  test('a failing layer fails the road retrieval too', () async {
    service.failure = (uri) =>
        uri.pathSegments.contains('$mainRoadsNetworkLayerId') ? 503 : null;
    await expectLater(
      buildSource(service, catalogue).loadRoads(),
      throwsA(isA<MainRoadsNetworkRetrievalException>()),
    );
  });

  test('retrieves the complete road layer', () async {
    service.featureCounts[mainRoadsNetworkLayerId] = 3;
    final roads = await buildSource(
      service,
      catalogue,
      pageSize: 2,
    ).loadRoads();
    expect(roads.segments, hasLength(3));
    expect(roads.pageCount, 2);
  });

  test('enforces the source CRS contract on every layer', () async {
    service.sourceWkid = 3857;
    await expectLater(
      buildSource(service, catalogue).loadConstraintSources(network3),
      throwsA(isA<MainRoadsNetworkCrsException>()),
    );
  });

  test('records the CRS and datum transformation contract per layer', () async {
    final sources = await buildSource(
      service,
      catalogue,
      datumTransformation: '1234',
    ).loadConstraintSources(network3);
    final contract = sources.bridges.sourceContract;
    expect(contract.sourceWkid, 4283);
    expect(contract.requestedOutputWkid, 4326);
    expect(contract.datumTransformation, '1234');
    expect(
      service.queryRequests
          .where((u) => u.queryParameters['f'] == 'geojson')
          .every(
            (u) =>
                u.queryParameters['outSR'] == '4326' &&
                u.queryParameters['datumTransformation'] == '1234',
          ),
      isTrue,
    );
  });

  test('is independent of any viewport: no spatial filter is sent', () async {
    final source = buildSource(service, catalogue);
    await source.loadRoads();
    await source.loadConstraintSources(network3);
    for (final uri in service.requests) {
      for (final key in ['geometry', 'geometryType', 'inSR', 'spatialRel']) {
        expect(uri.queryParameters.containsKey(key), isFalse, reason: '$uri');
      }
    }
  });

  test('only the requested network layers are retrieved', () async {
    await buildSource(service, catalogue).loadConstraintSources(network3);
    final requested = {
      for (final uri in service.requests)
        int.parse(uri.pathSegments[uri.pathSegments.indexOf('MapServer') + 1]),
    };
    expect(requested, layers3.all.map((l) => l.layerId).toSet());
  });

  group('keyFor', () {
    test('differs by network', () {
      final source = buildSource(service, catalogue);
      expect(
        source.keyFor(TandemDriveNetwork(3)),
        source.keyFor(TandemDriveNetwork(3)),
      );
      expect(
        source.keyFor(TandemDriveNetwork(3)),
        isNot(source.keyFor(TandemDriveNetwork(4))),
      );
    });

    test('differs by CRS/datum-transformation contract', () {
      final plain = buildSource(service, catalogue).keyFor(network3);
      final transformed = buildSource(
        service,
        catalogue,
        datumTransformation: '1234',
      ).keyFor(network3);
      expect(plain, isNot(transformed));
    });

    test('rejects a catalogue listing layers under another service', () {
      final source = MainRoadsNavigationDataSource(
        loader: MainRoadsNetworkLoader(
          client: MainRoadsNetworkClient(
            dio: Dio(),
            serviceUrl: 'https://example.test/arcgis/rest/services/X/MapServer',
          ),
        ),
        catalogue: catalogue,
      );
      expect(
        () => source.keyFor(network3),
        throwsA(isA<MainRoadsNetworkRetrievalException>()),
      );
    });
  });
}
