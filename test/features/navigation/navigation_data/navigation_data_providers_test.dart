import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/state/navigation_data_providers.dart';
import 'package:roads_map/features/navigation/application/state/navigation_data_state.dart';
import 'package:roads_map/features/navigation/application/state/navigation_layer_catalogue_provider.dart';
import 'package:roads_map/features/navigation/application/state/routing_providers.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

import 'navigation_data_test_support.dart';

void main() {
  final catalogue = loadRealCatalogue();
  final service = FakeMainRoadsService(catalogue);
  final network3 = TandemDriveNetwork(3);
  final network4 = TandemDriveNetwork(4);

  late ControlledSource source;
  late ProviderContainer container;

  setUp(() {
    source = ControlledSource(buildSource(service, catalogue));
    container = ProviderContainer(
      overrides: [
        navigationDataRepositoryProvider.overrideWith(
          (ref) async => buildRepository(source),
        ),
        // Navigation retrieval must never touch the routing graph.
        roadGraphSourceProvider.overrideWithValue(
          () => throw StateError('road graph must not load'),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  NavigationDataState state() => container.read(navigationDataProvider);
  NavigationDataController controller() =>
      container.read(navigationDataProvider.notifier);

  Future<void> complete(int index, String tag, {bool roads = true}) async {
    if (roads) source.roadCalls[index].complete(fakeRoads(tag));
    await settle();
    source.sourceCalls[index].done.complete(fakeSources(tag));
    await settle();
  }

  test(
    'starts idle and retrieves nothing until a network is requested',
    () async {
      expect(state(), isA<NavigationDataIdle>());
      await settle();
      expect(source.roadCalls, isEmpty);
      expect(source.sourceCalls, isEmpty);
    },
  );

  test('moves from loading to ready with the requested network', () async {
    final future = controller().select(network3);
    expect(state(), isA<NavigationDataLoading>());
    await settle();
    await complete(0, 'a');
    await future;

    final ready = state() as NavigationDataReady;
    expect(ready.network.number, 3);
    expect(ready.data.bridges.sourceContract.layerName, 'a bridges');
  });

  test('exposes failure and recovers on retry', () async {
    final future = controller().select(network3);
    await settle();
    source.roadCalls[0].completeError(
      const MainRoadsNetworkRetrievalException('feature page 1', 'boom'),
    );
    await future;
    final failure = state() as NavigationDataFailure;
    expect(failure.network.number, 3);
    expect(failure.error, isA<MainRoadsNetworkRetrievalException>());

    final retry = controller().select(network3);
    await settle();
    source.roadCalls[1].complete(fakeRoads('ok'));
    await settle();
    source.sourceCalls[0].done.complete(fakeSources('ok'));
    await retry;
    expect(state(), isA<NavigationDataReady>());
  });

  test('3 -> 4 -> 3 returns to cached data without retrieval', () async {
    var f = controller().select(network3);
    await settle();
    await complete(0, 'three');
    await f;
    final three = (state() as NavigationDataReady).data;

    f = controller().select(network4);
    await settle();
    await complete(1, 'four', roads: false);
    await f;
    expect((state() as NavigationDataReady).network.number, 4);

    await controller().select(network3);
    expect((state() as NavigationDataReady).data, same(three));
    expect(source.sourceCalls, hasLength(2));
  });

  test('a superseded selection cannot overwrite the current one', () async {
    final first = controller().select(network3);
    await settle();
    final second = controller().select(network4);
    await settle();
    await complete(0, 'three'); // network 3 finishes late
    await first;
    expect(state(), isA<NavigationDataLoading>());

    await complete(1, 'four', roads: false);
    await second;
    expect((state() as NavigationDataReady).network.number, 4);
  });

  test('rebuilding invalidates pending requests and clears selection',
      () async {
    final stale = controller().select(network3);
    await settle();
    expect(source.roadCalls, hasLength(1));

    expect(
        container.refresh(navigationDataProvider), isA<NavigationDataIdle>());
    await controller().refresh();
    expect(source.roadCalls, hasLength(1));

    source.roadCalls[0].complete(fakeRoads('stale'));
    await settle();
    source.sourceCalls[0].done.complete(fakeSources('stale'));
    await stale;
    expect(state(), isA<NavigationDataIdle>());

    final selected = controller().select(network4);
    await settle();
    await complete(1, 'network 4', roads: false);
    await selected;
    expect((state() as NavigationDataReady).network.number, 4);

    final refreshed = controller().refresh();
    await settle();
    source.roadCalls[1].complete(fakeRoads('network 4 refreshed'));
    await settle();
    expect(source.sourceCalls.map((call) => call.network), [3, 4, 4]);
    await complete(2, 'network 4 refreshed', roads: false);
    await refreshed;
    expect((state() as NavigationDataReady).network.number, 4);
  });

  test(
    'refresh reloads the current network and is a no-op when idle',
    () async {
      await controller().refresh();
      expect(state(), isA<NavigationDataIdle>());

      var f = controller().select(network3);
      await settle();
      await complete(0, 'old');
      await f;

      f = controller().refresh();
      expect(state(), isA<NavigationDataLoading>());
      await settle();
      await complete(1, 'new');
      await f;
      final ready = state() as NavigationDataReady;
      expect(ready.data.roads.sourceContract.layerName, 'new');
    },
  );

  test('catalogue provider failure surfaces as a failure state', () async {
    final failing = ProviderContainer(
      overrides: [
        navigationLayerCatalogueProvider.overrideWith(
          (ref) async => throw StateError('no catalogue'),
        ),
      ],
    );
    addTearDown(failing.dispose);
    await failing.read(navigationDataProvider.notifier).select(network3);
    expect(failing.read(navigationDataProvider), isA<NavigationDataFailure>());
  });
}
