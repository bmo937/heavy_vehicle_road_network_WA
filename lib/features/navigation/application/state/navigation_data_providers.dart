import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/dio_provider.dart';
import '../../source/main_roads/main_roads_navigation_data_source.dart';
import '../../source/main_roads/main_roads_network_client.dart';
import '../../source/main_roads/main_roads_network_loader.dart';
import '../../source/main_roads/tandem_drive_network.dart';
import '../navigation_data/navigation_data_repository.dart';
import 'navigation_data_state.dart';
import 'navigation_layer_catalogue_provider.dart';

/// The session cache. Override in tests to avoid network access.
final navigationDataRepositoryProvider =
    FutureProvider<NavigationDataRepository>((ref) async {
      final catalogue = await ref.watch(
        navigationLayerCatalogueProvider.future,
      );
      return NavigationDataRepository(
        source: MainRoadsNavigationDataSource(
          loader: MainRoadsNetworkLoader(
            client: MainRoadsNetworkClient(dio: ref.watch(dioProvider)),
          ),
          catalogue: catalogue,
        ),
      );
    });

/// Exposes network-scoped navigation data as [NavigationDataState].
///
/// Nothing is retrieved until a network is requested with [select]. It holds
/// no transport logic and is independent of the map viewport, the road graph
/// and routing.
final navigationDataProvider =
    NotifierProvider<NavigationDataController, NavigationDataState>(
      NavigationDataController.new,
    );

class NavigationDataController extends Notifier<NavigationDataState> {
  var _generation = 0;
  var _disposed = false;
  TandemDriveNetwork? _network;

  @override
  NavigationDataState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    return const NavigationDataIdle();
  }

  /// Makes [network] current, reusing session-cached data when present.
  Future<void> select(TandemDriveNetwork network) =>
      _request(network, refresh: false);

  /// Discards the current network's cached data and retrieves it again.
  /// Does nothing when no network has been selected.
  Future<void> refresh() async {
    final network = _network;
    if (network != null) await _request(network, refresh: true);
  }

  Future<void> _request(
    TandemDriveNetwork network, {
    required bool refresh,
  }) async {
    final generation = ++_generation;
    _network = network;
    state = NavigationDataLoading(network);
    try {
      final repository = await ref.read(
        navigationDataRepositoryProvider.future,
      );
      final data = await (refresh
          ? repository.refresh(network)
          : repository.load(network));
      if (_disposed || generation != _generation) return;
      state = NavigationDataReady(data);
    } catch (error, stackTrace) {
      if (_disposed || generation != _generation) return;
      state = NavigationDataFailure(network, error, stackTrace);
    }
  }
}
