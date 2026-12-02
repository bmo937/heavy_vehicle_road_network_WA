import 'dart:async';

import '../../source/main_roads/main_roads_network_load_result.dart';
import '../../source/main_roads/main_roads_navigation_data_source.dart';
import '../../source/main_roads/navigation_network_data.dart';
import '../../source/main_roads/tandem_drive_network.dart';

/// A retrieval was superseded by [NavigationDataRepository.clear] and there is
/// no newer result to follow.
class NavigationDataSupersededException implements Exception {
  const NavigationDataSupersededException();

  @override
  String toString() => 'NavigationDataSupersededException';
}

typedef _Operation = ({int generation, Future<NavigationNetworkData> future});

/// Session cache of complete network-scoped navigation data.
///
/// * Data is cached per [NavigationNetworkKey], so switching networks and
///   returning to one reuses its already loaded data.
/// * Concurrent requests for a network share one in-flight retrieval.
/// * Only a fully assembled [NavigationNetworkData] is ever cached; a failure
///   at any layer or page publishes nothing.
/// * [refresh] and [clear] supersede in-flight retrievals. A superseded
///   retrieval never writes to the cache; its callers receive the newer
///   result instead.
///
/// The layer-78 road network is shared across networks and retrieved once per
/// load/refresh rather than once per network.
class NavigationDataRepository {
  NavigationDataRepository({required this.source, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final NavigationDataSource source;
  final DateTime Function() _clock;

  final Map<NavigationNetworkKey, NavigationNetworkData> _cache = {};
  final Map<NavigationNetworkKey, _Operation> _inFlight = {};
  final Map<NavigationNetworkKey, int> _generations = {};
  final Map<(NavigationNetworkKey, int), Future<NavigationNetworkData>>
      _successors = {};
  Future<MainRoadsNetworkLoadResult>? _roads;

  /// The cached data for [network], or null if it is not loaded.
  NavigationNetworkData? cached(TandemDriveNetwork network) =>
      _cache[source.keyFor(network)];

  /// Returns cached data, joins an in-flight retrieval, or starts one.
  Future<NavigationNetworkData> load(TandemDriveNetwork network) async {
    final key = source.keyFor(network);
    final hit = _cache[key];
    if (hit != null) return hit;
    final running = _inFlight[key];
    if (running != null) return running.future;
    return _start(key, network, forceRoads: false);
  }

  /// Discards [network]'s cached data and any in-flight retrieval, then
  /// retrieves everything again, including the road network.
  Future<NavigationNetworkData> refresh(TandemDriveNetwork network) async {
    final key = source.keyFor(network);
    _cache.remove(key);
    return _start(key, network, forceRoads: true);
  }

  /// Drops all cached data and supersedes every in-flight retrieval.
  void clear() {
    for (final key in {..._cache.keys, ..._inFlight.keys}) {
      _generations[key] = (_generations[key] ?? 0) + 1;
    }
    _cache.clear();
    _inFlight.clear();
    _successors.clear();
    _roads = null;
  }

  Future<NavigationNetworkData> _start(
    NavigationNetworkKey key,
    TandemDriveNetwork network, {
    required bool forceRoads,
  }) {
    final previous = _inFlight[key];
    final generation = (_generations[key] ?? 0) + 1;
    _generations[key] = generation;
    final future = _run(key, network, generation, forceRoads);
    _inFlight[key] = (generation: generation, future: future);
    if (previous != null) {
      _successors[(key, previous.generation)] = future;
    }
    unawaited(
      future.then<void>((_) {}, onError: (_) {}).then((_) {
        if (_inFlight[key]?.generation == generation) _inFlight.remove(key);
        _successors.remove((key, generation));
      }),
    );
    return future;
  }

  Future<NavigationNetworkData> _run(
    NavigationNetworkKey key,
    TandemDriveNetwork network,
    int generation,
    bool forceRoads,
  ) async {
    try {
      final roads = await _sharedRoads(force: forceRoads);
      final constraintSources = await source.loadConstraintSources(network);
      if (_generations[key] == generation) {
        final data = NavigationNetworkData(
          key: key,
          roads: roads,
          constraintSources: constraintSources,
          loadedAt: _clock().toUtc(),
        );
        _cache[key] = data;
        return data;
      }
    } catch (_) {
      if (_generations[key] == generation) rethrow;
    }
    return _followNewer(key, generation);
  }

  Future<NavigationNetworkData> _followNewer(
    NavigationNetworkKey key,
    int generation,
  ) async {
    final hit = _cache[key];
    if (hit != null) return hit;
    final successor = _successors[(key, generation)];
    if (successor != null) return successor;
    final running = _inFlight[key];
    if (running != null && running.generation > generation) {
      return running.future;
    }
    throw const NavigationDataSupersededException();
  }

  Future<MainRoadsNetworkLoadResult> _sharedRoads({required bool force}) {
    if (force) _roads = null;
    final existing = _roads;
    if (existing != null) return existing;
    final future = source.loadRoads();
    _roads = future;
    unawaited(
      future.then<void>(
        (_) {},
        onError: (_) {
          if (identical(_roads, future)) _roads = null;
        },
      ),
    );
    return future;
  }
}
