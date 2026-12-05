import '../../domain/source_coordinate.dart';
import 'main_roads_network_load_result.dart';
import 'tandem_drive_constraint_layers.dart';
import 'tandem_drive_network.dart';

/// A complete GeoJSON layer for one network and one constraint kind.
///
/// The caller is responsible for retrieving a complete, consistent snapshot
/// and for using the same CRS/datum transformation for every batch.
class TandemDriveConstraintBatch {
  TandemDriveConstraintBatch({
    required this.network,
    required this.sourceContract,
    required this.featureCollection,
  }) {
    if (sourceContract.serviceUrl.trim().isEmpty ||
        sourceContract.layerId < 0 ||
        sourceContract.requestedOutputWkid != 4326 ||
        sourceContract.sourceWkid <= 0 ||
        (sourceContract.datumTransformationRequested !=
            (sourceContract.datumTransformation?.trim().isNotEmpty ?? false))) {
      throw ArgumentError('Invalid source or CRS contract');
    }
  }

  final TandemDriveNetwork network;
  final MainRoadsNetworkSourceContract sourceContract;
  final Map<String, dynamic> featureCollection;
}

/// An immutable copy of a source feature and its layer provenance.
class TandemDriveConstraintSource {
  TandemDriveConstraintSource._({
    required this.network,
    required this.sourceContract,
    required this.feature,
  });

  final TandemDriveNetwork network;
  final MainRoadsNetworkSourceContract sourceContract;
  final Map<String, dynamic> feature;
}

class TandemDriveBridge {
  TandemDriveBridge._(this.structureNumber, this.location, this.condition,
      this.applicability, Iterable<TandemDriveConstraintSource> sources)
      : sources = List.unmodifiable(sources);

  final String structureNumber;
  final SourceCoordinate location;
  final String? condition;
  final TandemDriveNetworkInterval applicability;
  final List<TandemDriveConstraintSource> sources;
}

class TandemDriveIntersectionRestriction {
  TandemDriveIntersectionRestriction._(
      this.nodeId,
      this.location,
      this.condition,
      this.applicability,
      Iterable<TandemDriveConstraintSource> sources)
      : sources = List.unmodifiable(sources);

  final String nodeId;
  final SourceCoordinate location;
  final String? condition;
  final TandemDriveNetworkInterval applicability;
  final List<TandemDriveConstraintSource> sources;
}

class TandemDriveConstraints {
  TandemDriveConstraints._(
      Iterable<TandemDriveBridge> bridges,
      Iterable<TandemDriveIntersectionRestriction> restrictions,
      Iterable<MainRoadsNetworkSourceContract> sourceContracts)
      : bridges = List.unmodifiable(bridges),
        intersectionRestrictions = List.unmodifiable(restrictions),
        sourceContracts = List.unmodifiable(sourceContracts);

  final List<TandemDriveBridge> bridges;
  final List<TandemDriveIntersectionRestriction> intersectionRestrictions;
  final List<MainRoadsNetworkSourceContract> sourceContracts;
}

/// Compiles complete network 1–10 snapshots without interpreting conditions.
class TandemDriveConstraintCompiler {
  const TandemDriveConstraintCompiler();

  TandemDriveConstraints compile({
    required Iterable<TandemDriveConstraintBatch> bridges,
    required Iterable<TandemDriveConstraintBatch> intersections,
  }) {
    final bridgeBatches = bridges.toList();
    final intersectionBatches = intersections.toList();
    final batches = [...bridgeBatches, ...intersectionBatches];
    if (batches.isNotEmpty) {
      final contract = batches.first.sourceContract;
      for (final batch in batches.skip(1)) {
        final other = batch.sourceContract;
        if (other.serviceUrl != contract.serviceUrl ||
            other.sourceWkid != contract.sourceWkid ||
            other.sourceLatestWkid != contract.sourceLatestWkid ||
            other.requestedOutputWkid != contract.requestedOutputWkid ||
            other.datumTransformationRequested !=
                contract.datumTransformationRequested ||
            other.datumTransformation != contract.datumTransformation) {
          throw const FormatException('Conflicting source CRS contracts');
        }
      }
    }
    final bridgeGroups = <String, _Group>{};
    final restrictionGroups = <(String, String?), _Group>{};
    final nodes = <String, _Record>{};

    for (final record in _records(bridgeBatches, 'bridge')) {
      final id = _identifier(record.properties['STR_NO'], 'STR_NO');
      final group = bridgeGroups.putIfAbsent(id, () => _Group(record));
      group.add(record, const [
        'ROAD',
        'ROAD_NAME',
        'START_SLK',
        'START_TRUE_DIST',
        'STR_NAME',
        'CROSSING_NAME',
        'ROUTE_NE_ID',
        'CONDITION',
        'LONGITUDE',
        'LATITUDE',
      ]);
    }
    for (final record in _records(intersectionBatches, 'intersection')) {
      final id = _identifier(record.properties['NO_NODE_ID'], 'NO_NODE_ID');
      final condition = _condition(record.properties);
      final previous = nodes[id];
      if (previous != null) {
        _checkConsistent(previous, record, const [
          'NODE_NAME',
          'NODE_DESCR',
          'NODE_TYPE',
        ]);
      } else {
        nodes[id] = record;
      }
      final group =
          restrictionGroups.putIfAbsent((id, condition), () => _Group(record));
      group.add(record, const ['NODE_NAME', 'NODE_DESCR', 'NODE_TYPE']);
    }

    return TandemDriveConstraints._(
      bridgeGroups.entries.map((entry) {
        final group = entry.value;
        return TandemDriveBridge._(
          entry.key,
          group.first.location,
          _condition(group.first.properties),
          group.interval,
          group.sources,
        );
      }),
      restrictionGroups.entries.map((entry) {
        final group = entry.value;
        return TandemDriveIntersectionRestriction._(
          entry.key.$1,
          group.first.location,
          entry.key.$2,
          group.interval,
          group.sources,
        );
      }),
      [
        for (final batch in bridgeBatches) batch.sourceContract,
        for (final batch in intersectionBatches) batch.sourceContract,
      ],
    );
  }
}

Iterable<_Record> _records(
    Iterable<TandemDriveConstraintBatch> batches, String kind) sync* {
  final byNetwork = <int, TandemDriveConstraintBatch>{};
  for (final batch in batches) {
    if (byNetwork.containsKey(batch.network.number)) {
      throw FormatException('Duplicate $kind network ${batch.network.number}');
    }
    byNetwork[batch.network.number] = batch;
  }
  if (byNetwork.length != 10) {
    throw FormatException(
        'Complete $kind batches for networks 1..10 are required');
  }
  for (var network = 1; network <= 10; network++) {
    final batch = byNetwork[network]!;
    final layers = tandemDriveConstraintLayerPairs[network - 1];
    final expectedLayerId =
        kind == 'bridge' ? layers.bridge : layers.intersection;
    final expectedLayerName = tandemDriveConstraintLayerName(
      network,
      intersection: kind == 'intersection',
    );
    if (batch.sourceContract.layerId != expectedLayerId ||
        batch.sourceContract.layerName != expectedLayerName) {
      throw FormatException(
        'Conflicting $kind layer for network $network',
      );
    }
    final collection = batch.featureCollection;
    if (collection['type'] != 'FeatureCollection' ||
        collection['features'] is! List) {
      throw FormatException(
          'Invalid $kind FeatureCollection for network $network');
    }
    final seenIds = <String>{};
    for (final raw in collection['features'] as List) {
      final feature = _freeze(raw);
      if (feature is! Map<String, dynamic> ||
          feature['type'] != 'Feature' ||
          feature['properties'] is! Map<String, dynamic>) {
        throw FormatException('Invalid $kind feature for network $network');
      }
      final properties = feature['properties'] as Map<String, dynamic>;
      final declaredNetwork = properties['NETWORK'];
      if (declaredNetwork is num && declaredNetwork != network) {
        throw FormatException('Conflicting NETWORK in $kind feature');
      }
      if (declaredNetwork is String) {
        final match = RegExp(
          r'^(?:Tandem Drive )?(?:Network )?(\d+)$',
          caseSensitive: false,
        ).firstMatch(declaredNetwork.trim());
        if (match == null) {
          throw FormatException('Invalid NETWORK in $kind feature');
        }
        if (int.parse(match.group(1)!) != network) {
          throw FormatException('Conflicting NETWORK in $kind feature');
        }
      } else if (declaredNetwork != null && declaredNetwork is! num) {
        throw FormatException('Invalid NETWORK in $kind feature');
      }
      final geometry = feature['geometry'];
      if (geometry is! Map<String, dynamic> ||
          geometry['type'] != 'Point' ||
          geometry['coordinates'] is! List) {
        throw FormatException('Invalid $kind point geometry');
      }
      final coordinates = geometry['coordinates'] as List;
      if (coordinates.length < 2 ||
          coordinates.length > 3 ||
          coordinates.any((value) => value is! num || !value.isFinite)) {
        throw FormatException('Invalid $kind point coordinates');
      }
      final lon = (coordinates[0] as num).toDouble();
      final lat = (coordinates[1] as num).toDouble();
      if (!lon.isFinite ||
          !lat.isFinite ||
          lon < -180 ||
          lon > 180 ||
          lat < -90 ||
          lat > 90) {
        throw FormatException('Invalid $kind point coordinates');
      }
      final globalId = _identifier(properties['GlobalID'], 'GlobalID');
      if (!seenIds.add(globalId)) {
        throw FormatException('Duplicate GlobalID $globalId in $kind layer');
      }
      _condition(properties);
      yield _Record(
        properties,
        SourceCoordinate(latitude: lat, longitude: lon),
        coordinates,
        TandemDriveConstraintSource._(
          network: batch.network,
          sourceContract: batch.sourceContract,
          feature: feature,
        ),
      );
    }
  }
}

Object? _freeze(Object? value) {
  if (value == null || value is String || value is bool || value is int) {
    return value;
  }
  if (value is double && value.isFinite) return value;
  if (value is List) return List.unmodifiable(value.map(_freeze));
  if (value is Map) {
    if (value.keys.any((key) => key is! String)) {
      throw const FormatException('Source object keys must be strings');
    }
    return Map<String, dynamic>.unmodifiable(
        value.map((key, item) => MapEntry(key as String, _freeze(item))));
  }
  throw const FormatException('Invalid JSON source value');
}

String _identifier(Object? value, String field) {
  if (value is String && value.trim().isNotEmpty) return value;
  if (value is int) return value.toString();
  if (value is double &&
      value.isFinite &&
      value.abs() <= 9007199254740991 &&
      value == value.truncateToDouble()) {
    return value.toInt().toString();
  }
  throw FormatException('Missing or invalid $field');
}

String? _condition(Map<String, dynamic> properties) {
  final value = properties['CONDITION'];
  if (value != null && value is! String) {
    throw const FormatException('Invalid CONDITION');
  }
  return value as String?;
}

class _Record {
  _Record(this.properties, this.location, this.coordinates, this.source);
  final Map<String, dynamic> properties;
  final SourceCoordinate location;
  final List coordinates;
  final TandemDriveConstraintSource source;
}

class _Group {
  _Group(this.first);
  final _Record first;
  final List<TandemDriveConstraintSource> sources = [];
  final Set<int> networks = {};

  void add(_Record record, List<String> fields) {
    _checkConsistent(first, record, fields);
    if (!networks.add(record.source.network.number)) {
      throw FormatException(
          'Duplicate constraint in network ${record.source.network.number}');
    }
    sources.add(record.source);
  }

  TandemDriveNetworkInterval get interval =>
      TandemDriveNetworkInterval.fromNetworks(networks);
}

void _checkConsistent(_Record first, _Record other, List<String> fields) {
  if (first.location != other.location ||
      first.coordinates.length != other.coordinates.length ||
      (first.coordinates.length == 3 &&
          first.coordinates[2] != other.coordinates[2])) {
    throw const FormatException('Conflicting constraint locations');
  }
  for (final field in fields) {
    if (first.properties[field] != other.properties[field]) {
      throw FormatException('Conflicting constraint field $field');
    }
  }
}
