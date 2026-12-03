import 'dart:math';

import 'main_roads_network_segment.dart';

/// A complete GeoJSON FeatureCollection and the contract it was retrieved
/// under. The collection is a recursively immutable copy of the input.
class MainRoadsFeatureCollectionLoadResult {
  MainRoadsFeatureCollectionLoadResult({
    required Map<String, dynamic> featureCollection,
    required this.pageCount,
    required this.expectedFeatureCount,
    required this.retrievedFeatureCount,
    required this.sourceContract,
  }) : featureCollection = _freeze(featureCollection) as Map<String, dynamic>;

  final Map<String, dynamic> featureCollection;
  final int pageCount;
  final int expectedFeatureCount;
  final int retrievedFeatureCount;
  final MainRoadsNetworkSourceContract sourceContract;

  static Object? _freeze(Object? value) {
    if (value is List) return List.unmodifiable(value.map(_freeze));
    if (value is Map) {
      return Map<String, dynamic>.unmodifiable(
        value.map((key, item) => MapEntry(key as String, _freeze(item))),
      );
    }
    return value;
  }
}

/// CRS and source details for one complete Main Roads layer retrieval.
class MainRoadsNetworkSourceContract {
  const MainRoadsNetworkSourceContract({
    required this.serviceUrl,
    required this.layerId,
    required this.layerName,
    required this.sourceWkid,
    required this.sourceLatestWkid,
    required this.requestedOutputWkid,
    required this.retrievedAt,
    required this.datumTransformationRequested,
    required this.datumTransformation,
  });

  final String serviceUrl;
  final int layerId;
  final String layerName;

  /// The layer's source `wkid`, or `latestWkid` when the former is absent.
  final int sourceWkid;

  /// The layer's source `latestWkid`, when supplied.
  final int? sourceLatestWkid;

  final int requestedOutputWkid;
  final DateTime retrievedAt;
  final bool datumTransformationRequested;
  final String? datumTransformation;
}

/// Parsed segments and completeness/CRS evidence for one successful load.
class MainRoadsNetworkLoadResult {
  MainRoadsNetworkLoadResult({
    required Iterable<MainRoadsNetworkSegment> segments,
    required this.pageCount,
    required this.expectedFeatureCount,
    required this.retrievedFeatureCount,
    required this.sourceContract,
  }) : segments = List.unmodifiable(segments);

  // Value identity survives isolate copies, unlike object identity.
  final String _snapshotIdentity = _newSnapshotIdentity();

  static String _newSnapshotIdentity() {
    final random = Random.secure();
    return List.generate(32, (_) => random.nextInt(256))
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  /// Whether two load results are copies of the same snapshot across isolates.
  static bool sameSnapshot(
    MainRoadsNetworkLoadResult a,
    MainRoadsNetworkLoadResult b,
  ) =>
      a._snapshotIdentity == b._snapshotIdentity;

  final List<MainRoadsNetworkSegment> segments;
  final int pageCount;
  final int expectedFeatureCount;
  final int retrievedFeatureCount;
  final MainRoadsNetworkSourceContract sourceContract;
}
