import '../../application/routing/geo_math.dart';
import '../../application/routing/road_spatial_index.dart';
import '../../domain/road_edge.dart';
import '../../domain/road_graph.dart';
import '../../domain/routing/routing_constraints.dart';
import '../../domain/source_coordinate.dart';
import 'exact_topology_road_graph_compiler.dart';
import 'main_roads_network_client.dart';
import 'main_roads_network_load_result.dart';
import 'navigation_layer_catalogue.dart';
import 'navigation_network_data.dart';

enum AssociationOutcome {
  unique,
  ambiguous,
  unmatched,
  incompatible,
  provenanceMismatch
}

/// One physical source road slice and its directed graph edges.
class DiagnosticEdgeCandidate {
  DiagnosticEdgeCandidate(Iterable<String> edgeIds, this.distanceMetres)
      : edgeIds = List.unmodifiable(edgeIds.toList()..sort());

  final List<String> edgeIds;

  /// Null for exact shared polyline-segment candidates.
  final double? distanceMetres;
}

class DiagnosticNodeCandidate {
  DiagnosticNodeCandidate(
      this.nodeId, this.distanceMetres, Iterable<GraphTurn> turns)
      : turns = List.unmodifiable(turns);

  final String nodeId;
  final double distanceMetres;

  /// Connected directed movements, not prohibited or permitted turns.
  final List<GraphTurn> turns;
}

/// Observational source association. It is never a routing constraint.
class MainRoadsAssociationDiagnostic {
  MainRoadsAssociationDiagnostic({
    required this.kind,
    required this.sourceContract,
    required this.feature,
    required this.outcome,
    required this.reason,
    this.location,
    Iterable<DiagnosticEdgeCandidate> edges = const [],
    Iterable<DiagnosticNodeCandidate> nodes = const [],
  })  : edges = List.unmodifiable(edges),
        nodes = List.unmodifiable(nodes);

  final NavigationSourceLayerKind kind;
  final MainRoadsNetworkSourceContract sourceContract;

  /// The immutable original feature as retrieved, including source identifiers.
  final Object? feature;
  final AssociationOutcome outcome;
  final String reason;
  final SourceCoordinate? location;
  final List<DiagnosticEdgeCandidate> edges;
  final List<DiagnosticNodeCandidate> nodes;
  bool get semanticsVerified => false;
}

class MainRoadsAssociationReport {
  MainRoadsAssociationReport({
    required this.data,
    required this.graph,
    required Iterable<MainRoadsAssociationDiagnostic> features,
    required Iterable<String> limitations,
  })  : features = List.unmodifiable(features),
        limitations = List.unmodifiable(limitations);

  final NavigationNetworkData data;
  final RoadGraph graph;
  final List<MainRoadsAssociationDiagnostic> features;
  final List<String> limitations;
  int count(AssociationOutcome outcome) =>
      features.where((feature) => feature.outcome == outcome).length;
  int get unsupportedSemanticsCount =>
      features.where((feature) => !feature.semanticsVerified).length;
}

typedef _RoadSlice = (String, int, int, int);
typedef _PointKey = (double, double);
typedef _SegmentKey = (_PointKey, _PointKey);

/// Analyses candidates only. It never mutates the graph or constructs routing
/// constraints. The radius is a diagnostic search parameter, not proof.
class MainRoadsAssociationAnalyzer {
  const MainRoadsAssociationAnalyzer({this.radiusMetres = 30});
  final double radiusMetres;

  MainRoadsAssociationReport analyze(
      NavigationNetworkData data, RoadGraph graph) {
    if (!radiusMetres.isFinite || radiusMetres < 0 || radiusMetres > 10000) {
      throw ArgumentError.value(radiusMetres, 'radiusMetres');
    }
    final limitations = <String>[
      'No common authoritative revision identifier is available; same-revision data is not proven.',
      'Spatial candidates and source category names do not establish routing associations or semantics.',
      if (data.network.number == 1)
        'Network 1 requires a separately verified exclusion list; it is unavailable in this retrieval.',
    ];
    final road = data.roads.sourceContract;
    final roadMismatch = !identical(graph.sourceSnapshot, data.roads) ||
        !ExactTopologyRoadGraphCompiler.compiledFrom(graph, data.roads) ||
        data.roads.expectedFeatureCount != data.roads.retrievedFeatureCount ||
        data.roads.retrievedFeatureCount != data.roads.segments.length ||
        road.layerId != mainRoadsNetworkLayerId ||
        road.layerName != mainRoadsNetworkLayerName ||
        road.layerId != data.key.roadLayerId ||
        !_matchesKey(road, data.key) ||
        data.key.layers.network.number != data.network.number;
    final index = RoadSpatialIndex(graph);
    final incoming = <String, List<String>>{};
    final segments = <_SegmentKey, Set<String>>{};
    for (final edge in graph.edges) {
      incoming.putIfAbsent(edge.toNodeId, () => []).add(edge.id);
      final geometry = edge.mainRoadsSource?.geometry;
      if (geometry == null) continue;
      for (var i = 1; i < geometry.length; i++) {
        if (_pointKey(geometry[i - 1]) == _pointKey(geometry[i])) continue;
        segments
            .putIfAbsent(_segmentKey(geometry[i - 1], geometry[i]), () => {})
            .add(edge.id);
      }
    }
    final results = <MainRoadsAssociationDiagnostic>[];
    final datasets = [
      (data.key.layers.bridges, data.bridges),
      (data.key.layers.intersections, data.intersections),
      (data.key.layers.withConditions, data.withConditions),
      (data.key.layers.withoutConditions, data.withoutConditions),
    ];
    final distinctLayers =
        data.key.layers.all.map((layer) => layer.layerId).toSet().length == 4;
    final kindsMatch = data.key.layers.all
        .map((layer) => layer.kind)
        .toList()
        .asMap()
        .entries
        .every(
          (entry) => entry.value == NavigationSourceLayerKind.values[entry.key],
        );
    for (final (layer, collection) in datasets) {
      final contract = collection.sourceContract;
      final expectedName =
          'Tandem Drive Network ${data.network.number} ${layer.kind.assetLayerName}';
      final mismatch = roadMismatch ||
          !distinctLayers ||
          !kindsMatch ||
          layer.layerName != expectedName ||
          layer.layerId != contract.layerId ||
          layer.layerName != contract.layerName ||
          layer.serviceUrl != data.key.serviceUrl ||
          !_matchesKey(contract, data.key) ||
          !_sameCrs(road, contract);
      if (mismatch) {
        limitations.add(
          '${layer.kind.name} source provenance does not match the selected network or road contract.',
        );
      }
      final rawFeatures = collection.featureCollection['features'];
      if (collection.featureCollection['type'] != 'FeatureCollection' ||
          rawFeatures is! List ||
          collection.expectedFeatureCount != collection.retrievedFeatureCount ||
          (rawFeatures.length != collection.retrievedFeatureCount)) {
        results.add(MainRoadsAssociationDiagnostic(
          kind: layer.kind,
          sourceContract: contract,
          feature: collection.featureCollection,
          outcome: AssociationOutcome.incompatible,
          reason: 'Malformed or incomplete feature collection.',
        ));
        continue;
      }
      for (final raw in rawFeatures) {
        MainRoadsAssociationDiagnostic result(
          AssociationOutcome outcome,
          String reason, {
          SourceCoordinate? location,
          Iterable<DiagnosticEdgeCandidate> edges = const [],
          Iterable<DiagnosticNodeCandidate> nodes = const [],
        }) =>
            MainRoadsAssociationDiagnostic(
              kind: layer.kind,
              sourceContract: contract,
              feature: raw,
              outcome: outcome,
              reason: reason,
              location: location,
              edges: edges,
              nodes: nodes,
            );
        if (mismatch) {
          results.add(result(AssociationOutcome.provenanceMismatch,
              'Graph snapshot, network, layer, service or CRS contract does not match.'));
          continue;
        }
        if (index.graphIssue != null) {
          results.add(result(AssociationOutcome.incompatible,
              'Invalid graph: ${index.graphIssue}'));
          continue;
        }
        if (raw is! Map ||
            raw['type'] != 'Feature' ||
            raw['properties'] is! Map ||
            !_networkMatches(
                (raw['properties'] as Map)['NETWORK'], data.network.number)) {
          results.add(result(AssociationOutcome.incompatible,
              'Malformed feature or conflicting NETWORK.'));
          continue;
        }
        final geometry = raw['geometry'];
        if (geometry is! Map) {
          results.add(
              result(AssociationOutcome.incompatible, 'Missing geometry.'));
          continue;
        }
        if (layer.kind == NavigationSourceLayerKind.bridges ||
            layer.kind == NavigationSourceLayerKind.intersections) {
          final point = geometry['type'] == 'Point'
              ? _coordinate(geometry['coordinates'])
              : null;
          if (point == null) {
            results.add(result(AssociationOutcome.incompatible,
                'Expected a valid point geometry.'));
            continue;
          }
          final nearby = index.candidateEdges(point, radiusMetres);
          if (layer.kind == NavigationSourceLayerKind.bridges) {
            final distances = <_RoadSlice, double>{};
            final ids = <_RoadSlice, Set<String>>{};
            for (final i in nearby) {
              final edge = index.edgeAt(i);
              final slice = _slice(edge);
              if (slice == null) continue;
              final distance =
                  index.geometryAt(i).project(point).distanceMetres;
              if (distance <= radiusMetres) {
                ids.putIfAbsent(slice, () => {}).add(edge.id);
                if (!distances.containsKey(slice) ||
                    distance < distances[slice]!) {
                  distances[slice] = distance;
                }
              }
            }
            final candidates = [
              for (final slice in ids.keys)
                DiagnosticEdgeCandidate(ids[slice]!, distances[slice]),
            ]..sort((a, b) => a.edgeIds.first.compareTo(b.edgeIds.first));
            results.add(result(_outcome(candidates.length),
                'Physical road slices within $radiusMetres m; proximity does not verify a bridge binding.',
                location: point, edges: candidates));
          } else {
            final nodeIds = <String>{};
            for (final i in nearby) {
              final edge = index.edgeAt(i);
              nodeIds.addAll([edge.fromNodeId, edge.toNodeId]);
            }
            final candidates = <DiagnosticNodeCandidate>[];
            for (final id in nodeIds) {
              final node = graph.nodeById(id)!;
              final distance = haversineMetres(
                  point,
                  SourceCoordinate(
                      latitude: node.latitude, longitude: node.longitude));
              if (distance > radiusMetres) continue;
              final turns = <GraphTurn>[
                for (final inId in incoming[id] ?? <String>[])
                  for (final out in graph.outgoingEdges(id)) (inId, out.id),
              ]..sort((a, b) {
                  final first = a.$1.compareTo(b.$1);
                  return first != 0 ? first : a.$2.compareTo(b.$2);
                });
              candidates.add(DiagnosticNodeCandidate(id, distance, turns));
            }
            candidates.sort((a, b) => a.nodeId.compareTo(b.nodeId));
            results.add(result(_outcome(candidates.length),
                'Connected graph nodes within $radiusMetres m; movements are topology only.',
                location: point, nodes: candidates));
          }
        } else {
          final lines = _lines(geometry);
          if (lines == null) {
            results.add(result(AssociationOutcome.incompatible,
                'Expected valid LineString or MultiLineString geometry.'));
            continue;
          }
          final ids = <_RoadSlice, Set<String>>{};
          for (final line in lines) {
            for (var i = 1; i < line.length; i++) {
              if (_pointKey(line[i - 1]) == _pointKey(line[i])) continue;
              for (final id in segments[_segmentKey(line[i - 1], line[i])] ??
                  <String>{}) {
                final slice = _slice(graph.edgeById(id)!);
                if (slice != null) ids.putIfAbsent(slice, () => {}).add(id);
              }
            }
          }
          final candidates = [
            for (final entry in ids.entries)
              DiagnosticEdgeCandidate(entry.value, null),
          ]..sort((a, b) => a.edgeIds.first.compareTo(b.edgeIds.first));
          results.add(result(_outcome(candidates.length),
              'At least one consecutive segment coincides exactly; coverage and semantics are unverified.',
              edges: candidates));
        }
      }
    }
    if (roadMismatch) {
      limitations.add(
          'Road graph provenance does not match this navigation retrieval.');
    }
    if (index.graphIssue != null) {
      limitations.add('Graph geometry is invalid: ${index.graphIssue}');
    }
    return MainRoadsAssociationReport(
        data: data, graph: graph, features: results, limitations: limitations);
  }
}

AssociationOutcome _outcome(int count) => count == 0
    ? AssociationOutcome.unmatched
    : count == 1
        ? AssociationOutcome.unique
        : AssociationOutcome.ambiguous;

_RoadSlice? _slice(RoadEdge edge) {
  final source = edge.mainRoadsSource;
  return source == null
      ? null
      : (
          source.provenance.globalId,
          source.partIndex,
          source.startVertexIndex,
          source.endVertexIndex
        );
}

_PointKey _pointKey(SourceCoordinate p) => (p.longitude, p.latitude);
_SegmentKey _segmentKey(SourceCoordinate a, SourceCoordinate b) {
  final x = _pointKey(a), y = _pointKey(b);
  return x.$1 < y.$1 || (x.$1 == y.$1 && x.$2 <= y.$2) ? (x, y) : (y, x);
}

SourceCoordinate? _coordinate(Object? raw) {
  if (raw is! List ||
      raw.length < 2 ||
      raw.length > 3 ||
      raw.any((v) => v is! num || !v.isFinite)) {
    return null;
  }
  final lon = (raw[0] as num).toDouble(), lat = (raw[1] as num).toDouble();
  if (lon.abs() > 180 || lat.abs() > 90) return null;
  return SourceCoordinate(latitude: lat, longitude: lon);
}

List<List<SourceCoordinate>>? _lines(Map geometry) {
  final type = geometry['type'];
  final raw = geometry['coordinates'];
  if (raw is! List || (type != 'LineString' && type != 'MultiLineString')) {
    return null;
  }
  final parts = type == 'LineString' ? [raw] : raw;
  if (parts.isEmpty) return null;
  final lines = <List<SourceCoordinate>>[];
  for (final part in parts) {
    if (part is! List || part.length < 2) return null;
    final line = <SourceCoordinate>[];
    for (final item in part) {
      final point = _coordinate(item);
      if (point == null) return null;
      line.add(point);
    }
    lines.add(line);
  }
  return lines;
}

bool _networkMatches(Object? value, int network) {
  if (value == null) return true;
  if (value is num) return value.isFinite && value == network;
  if (value is! String) return false;
  final match =
      RegExp(r'^(?:Tandem Drive )?(?:Network )?(\d+)$', caseSensitive: false)
          .firstMatch(value.trim());
  return match != null && int.tryParse(match.group(1)!) == network;
}

bool _matchesKey(MainRoadsNetworkSourceContract c, NavigationNetworkKey key) =>
    c.serviceUrl == key.serviceUrl &&
    key.acceptedSourceWkids.contains(c.sourceWkid) &&
    (c.sourceLatestWkid == null || c.sourceLatestWkid == c.sourceWkid) &&
    c.requestedOutputWkid == key.requestedOutputWkid &&
    c.requestedOutputWkid == 4326 &&
    c.datumTransformation == key.datumTransformation &&
    c.datumTransformationRequested == (key.datumTransformation != null);

bool _sameCrs(
        MainRoadsNetworkSourceContract a, MainRoadsNetworkSourceContract b) =>
    a.serviceUrl == b.serviceUrl &&
    a.sourceWkid == b.sourceWkid &&
    a.sourceLatestWkid == b.sourceLatestWkid &&
    a.requestedOutputWkid == b.requestedOutputWkid &&
    a.datumTransformationRequested == b.datumTransformationRequested &&
    a.datumTransformation == b.datumTransformation;
