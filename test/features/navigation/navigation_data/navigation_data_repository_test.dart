import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/navigation_data/navigation_data_repository.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/navigation_network_data.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

import 'navigation_data_test_support.dart';

void main() {
  final catalogue = loadRealCatalogue();
  final service = FakeMainRoadsService(catalogue);
  final network3 = TandemDriveNetwork(3);
  final network4 = TandemDriveNetwork(4);

  late ControlledSource source;
  late NavigationDataRepository repository;

  setUp(() {
    source = ControlledSource(buildSource(service, catalogue));
    repository = buildRepository(source);
  });

  /// Completes the road and constraint calls of the call at [index].
  Future<void> finish(int index, String tag, {bool roads = true}) async {
    if (roads && index < source.roadCalls.length) {
      final call = source.roadCalls[index];
      if (!call.isCompleted) call.complete(fakeRoads(tag));
    }
    await settle();
    source.sourceCalls[index].done.complete(fakeSources(tag));
    await settle();
  }

  test('loads, publishes and caches complete data for a network', () async {
    final future = repository.load(network3);
    await settle();
    await finish(0, 'a');
    final data = await future;

    expect(data.network.number, 3);
    expect(data.key.layers.bridges.layerId, 39);
    expect(data.roads.sourceContract.layerName, 'a');
    expect(data.bridges.sourceContract.layerName, 'a bridges');
    expect(data.withConditions.sourceContract.layerName, 'a with');
    expect(data.withoutConditions.sourceContract.layerName, 'a without');
    expect(repository.cached(network3), same(data));
  });

  test(
    'a second request for a cached network does not download again',
    () async {
      final first = repository.load(network3);
      await settle();
      await finish(0, 'a');
      await first;

      final again = await repository.load(network3);
      expect(again, same(await first));
      expect(source.sourceCalls, hasLength(1));
      expect(source.roadCalls, hasLength(1));
    },
  );

  test(
    'nested GeoJSON mutations cannot corrupt cached source datasets',
    () async {
      final inputs = [
        for (var layer = 1; layer <= 4; layer++)
          {
            'type': 'FeatureCollection',
            'features': [
              {
                ...sourceFeature(layer, 1),
                'properties': {
                  'OBJECTID': 1,
                  'CONDITION': 'raw $layer',
                  'details': {
                    'values': [null, true, 2, 'unchanged'],
                  },
                },
                'geometry': {
                  'type': 'LineString',
                  'coordinates': [
                    [115.0, -32.0],
                    [115.1, -32.1],
                  ],
                },
              },
            ],
          },
      ];
      final collections = [
        for (var i = 0; i < inputs.length; i++)
          MainRoadsFeatureCollectionLoadResult(
            featureCollection: inputs[i],
            pageCount: 1,
            expectedFeatureCount: 1,
            retrievedFeatureCount: 1,
            sourceContract: fakeContract(i + 1, 'source $i'),
          ),
      ];
      final future = repository.load(network3);
      await settle();
      source.roadCalls.single.complete(fakeRoads());
      await settle();
      source.sourceCalls.single.done.complete(
        NavigationConstraintSources(
          bridges: collections[0],
          intersections: collections[1],
          withConditions: collections[2],
          withoutConditions: collections[3],
        ),
      );
      final data = await future;
      final datasets = [
        data.bridges,
        data.intersections,
        data.withConditions,
        data.withoutConditions,
      ];
      for (var i = 0; i < datasets.length; i++) {
        final dataset = datasets[i];
        final collection = dataset.featureCollection;
        final features = collection['features'] as List;
        final feature = features.single as Map;
        final properties = feature['properties'] as Map;
        final details = properties['details'] as Map;
        final values = details['values'] as List;
        final geometry = feature['geometry'] as Map;
        final coordinates = geometry['coordinates'] as List;
        final point = coordinates.first as List;

        expect(() => collection.clear(), throwsUnsupportedError);
        expect(() => features.clear(), throwsUnsupportedError);
        expect(() => feature.clear(), throwsUnsupportedError);
        expect(
            () => properties['CONDITION'] = 'changed', throwsUnsupportedError);
        expect(() => details.clear(), throwsUnsupportedError);
        expect(() => values.clear(), throwsUnsupportedError);
        expect(() => geometry.clear(), throwsUnsupportedError);
        expect(() => coordinates.clear(), throwsUnsupportedError);
        expect(() => point[0] = 0.0, throwsUnsupportedError);

        final originalFeatures = inputs[i]['features'] as List;
        final originalFeature = originalFeatures.single as Map;
        (originalFeature['properties'] as Map).clear();
        final originalGeometry = originalFeature['geometry'] as Map;
        final originalCoordinates = originalGeometry['coordinates'] as List;
        (originalCoordinates.first as List)[0] = 0.0;
        originalFeatures.clear();
        inputs[i].clear();

        expect(features, hasLength(1));
        expect(properties['OBJECTID'], 1);
        expect(properties['CONDITION'], 'raw ${i + 1}');
        expect(values, [null, true, 2, 'unchanged']);
        expect(coordinates, [
          [115.0, -32.0],
          [115.1, -32.1],
        ]);
        expect(dataset.expectedFeatureCount, 1);
        expect(dataset.retrievedFeatureCount, 1);
        expect(dataset.pageCount, 1);
        expect(dataset.sourceContract, same(collections[i].sourceContract));
      }

      expect(await repository.load(network3), same(data));
      expect(repository.cached(network3), same(data));
      expect(source.sourceCalls, hasLength(1));
      expect(source.roadCalls, hasLength(1));
    },
  );

  test(
    'network 3 -> 4 -> 3 reuses network 3 and shares the road download',
    () async {
      final three = repository.load(network3);
      await settle();
      await finish(0, 'three');
      final threeData = await three;

      final four = repository.load(network4);
      await settle();
      await finish(1, 'four', roads: false);
      final fourData = await four;

      expect(fourData, isNot(same(threeData)));
      expect(fourData.network.number, 4);
      expect(fourData.roads, same(threeData.roads));
      expect(fourData.key, isNot(threeData.key));
      expect(fourData.bridges.sourceContract.layerName, 'four bridges');

      final back = await repository.load(network3);
      expect(back, same(threeData));
      expect(source.sourceCalls.map((c) => c.network), [3, 4]);
      expect(source.roadCalls, hasLength(1));
    },
  );

  test('concurrent requests for one network share one retrieval', () async {
    final a = repository.load(network3);
    final b = repository.load(network3);
    final c = repository.load(network3);
    await settle();
    expect(source.roadCalls, hasLength(1));

    await finish(0, 'shared');
    expect(source.sourceCalls, hasLength(1));
    final results = await Future.wait([a, b, c]);
    expect(results[1], same(results[0]));
    expect(results[2], same(results[0]));
  });

  test(
    'concurrent requests for different networks load independently',
    () async {
      final a = repository.load(network3);
      final b = repository.load(network4);
      await settle();
      expect(source.roadCalls, hasLength(1)); // roads are shared
      source.roadCalls[0].complete(fakeRoads('r'));
      await settle();
      expect(source.sourceCalls.map((c) => c.network), [3, 4]);
      source.sourceCalls[0].done.complete(fakeSources('a'));
      source.sourceCalls[1].done.complete(fakeSources('b'));
      expect((await a).network.number, 3);
      expect((await b).network.number, 4);
    },
  );

  test('a failure publishes nothing and a later request retries', () async {
    final failing = repository.load(network3);
    await settle();
    source.roadCalls[0].complete(fakeRoads('a'));
    await settle();
    source.sourceCalls[0].done.completeError(
      const MainRoadsNetworkRetrievalException('feature page 2', 'boom'),
    );
    await expectLater(
      failing,
      throwsA(isA<MainRoadsNetworkRetrievalException>()),
    );
    expect(repository.cached(network3), isNull);

    final retry = repository.load(network3);
    await settle();
    expect(source.sourceCalls, hasLength(2));
    await finish(1, 'b');
    expect((await retry).roads.sourceContract.layerName, 'a');
  });

  test('a failed road retrieval is not cached for later loads', () async {
    final failing = repository.load(network3);
    await settle();
    source.roadCalls[0].completeError(
      const MainRoadsNetworkRetrievalException('feature page 1', 'boom'),
    );
    await expectLater(
      failing,
      throwsA(isA<MainRoadsNetworkRetrievalException>()),
    );
    expect(source.sourceCalls, isEmpty);

    final retry = repository.load(network3);
    await settle();
    expect(source.roadCalls, hasLength(2));
    source.roadCalls[1].complete(fakeRoads('ok'));
    await settle();
    await finish(0, 'ok', roads: false);
    expect((await retry).roads.sourceContract.layerName, 'ok');
  });

  test('refresh discards cached data and reloads everything', () async {
    final first = repository.load(network3);
    await settle();
    await finish(0, 'old');
    await first;

    final refreshed = repository.refresh(network3);
    expect(repository.cached(network3), isNull);
    await settle();
    expect(source.roadCalls, hasLength(2));
    await finish(1, 'new');
    final data = await refreshed;

    expect(data.roads.sourceContract.layerName, 'new');
    expect(repository.cached(network3), same(data));
    expect(await repository.load(network3), same(data));
  });

  test('a superseded retrieval never overwrites newer data', () async {
    final stale = repository.load(network3);
    await settle();
    final fresh = repository.refresh(network3);
    await settle();
    expect(source.roadCalls, hasLength(2));
    expect(source.sourceCalls, isEmpty); // both still waiting on roads

    // The newer retrieval completes first.
    source.roadCalls[1].complete(fakeRoads('fresh'));
    await settle();
    source.sourceCalls[0].done.complete(fakeSources('fresh'));
    final freshData = await fresh;

    // The stale retrieval finishes afterwards.
    source.roadCalls[0].complete(fakeRoads('stale'));
    await settle();
    source.sourceCalls[1].done.complete(fakeSources('stale'));

    expect(await stale, same(freshData));
    expect(repository.cached(network3), same(freshData));
    expect(freshData.bridges.sourceContract.layerName, 'fresh bridges');
  });

  test('a stale failure after refresh is ignored', () async {
    final stale = repository.load(network3);
    await settle();
    final fresh = repository.refresh(network3);
    await settle();

    source.roadCalls[0].completeError(
      const MainRoadsNetworkRetrievalException('stale', 'boom'),
    );
    source.roadCalls[1].complete(fakeRoads('fresh'));
    await settle();
    source.sourceCalls[0].done.complete(fakeSources('fresh'));

    final freshData = await fresh;
    expect(await stale, same(freshData));
  });

  test('a stale caller observes a failed refresh after it is cleaned up',
      () async {
    final stale = repository.load(network3);
    await settle();
    final fresh = repository.refresh(network3);
    await settle();

    final failure = StateError('refresh failed');
    source.roadCalls[1].complete(fakeRoads('fresh'));
    await settle();
    source.sourceCalls[0].done.completeError(failure);
    await expectLater(fresh, throwsA(same(failure)));
    await settle();

    final retry = repository.load(network3);
    await settle();
    source.sourceCalls[1].done.complete(fakeSources('retry'));
    final retryData = await retry;
    expect(repository.cached(network3), same(retryData));

    source.roadCalls[0].complete(fakeRoads('stale'));
    await settle();
    source.sourceCalls[2].done.complete(fakeSources('stale'));
    await expectLater(stale, throwsA(same(failure)));
    expect(repository.cached(network3), same(retryData));
  });

  test('clear supersedes in-flight retrievals without publishing', () async {
    final pending = repository.load(network3);
    final observed = expectLater(
      pending,
      throwsA(isA<NavigationDataSupersededException>()),
    );
    await settle();
    repository.clear();
    source.roadCalls[0].complete(fakeRoads('a'));
    await settle();
    source.sourceCalls[0].done.complete(fakeSources('a'));
    await observed;
    expect(repository.cached(network3), isNull);
  });
}
