import '../../source/main_roads/navigation_network_data.dart';
import '../../source/main_roads/tandem_drive_network.dart';

/// Application state of the network-scoped navigation source data.
sealed class NavigationDataState {
  const NavigationDataState();
}

/// No network has been requested; nothing is retrieved until one is.
class NavigationDataIdle extends NavigationDataState {
  const NavigationDataIdle();
}

class NavigationDataLoading extends NavigationDataState {
  const NavigationDataLoading(this.network);

  final TandemDriveNetwork network;
}

/// [data] is the complete, atomically assembled dataset for [network].
class NavigationDataReady extends NavigationDataState {
  const NavigationDataReady(this.data);

  final NavigationNetworkData data;

  TandemDriveNetwork get network => data.network;
}

/// Retrieval of [network] failed. The original [error] is retained
/// (typically a `MainRoadsNetworkLoadException`); no partial data exists.
class NavigationDataFailure extends NavigationDataState {
  const NavigationDataFailure(this.network, this.error, this.stackTrace);

  final TandemDriveNetwork network;
  final Object error;
  final StackTrace stackTrace;
}
