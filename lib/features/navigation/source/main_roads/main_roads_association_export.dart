import 'dart:convert';

import 'main_roads_association_diagnostics.dart';
import 'main_roads_network_load_result.dart';
import 'navigation_layer_catalogue.dart';

/// Exports observational diagnostics, not verified routing restrictions.
///
/// Unordered report collections and JSON object keys are sorted; source JSON
/// arrays retain their original order. Retrieval and assembly timestamps are
/// omitted because they are not dataset revision identifiers. Unsupported
/// source values and non-finite numbers cause a [FormatException].
String exportMainRoadsAssociationReport(MainRoadsAssociationReport report) {
  final data = report.data;
  final key = data.key;
  final collections = [
    (key.layers.bridges, data.bridges),
    (key.layers.intersections, data.intersections),
    (key.layers.withConditions, data.withConditions),
    (key.layers.withoutConditions, data.withoutConditions),
  ];
  final document = <String, Object?>{
    'schemaVersion': 1,
    'identity': {
      'identity': key.identity,
      'serviceUrl': key.serviceUrl,
      'network': key.network.number,
      'layerNetwork': key.layers.network.number,
      'roadLayerId': key.roadLayerId,
      'requestedOutputWkid': key.requestedOutputWkid,
      'datumTransformation': key.datumTransformation,
      'acceptedSourceWkids': key.acceptedSourceWkids,
      'layers': _sorted([
        for (final layer in key.layers.all) _layer(layer),
      ]),
    },
    'sources': {
      'roads': {
        'contract': _contract(data.roads.sourceContract),
        'pageCount': data.roads.pageCount,
        'expectedFeatureCount': data.roads.expectedFeatureCount,
        'retrievedFeatureCount': data.roads.retrievedFeatureCount,
      },
      'constraints': _sorted([
        for (final (layer, collection) in collections)
          {
            'kind': layer.kind.name,
            'contract': _contract(collection.sourceContract),
            'pageCount': collection.pageCount,
            'expectedFeatureCount': collection.expectedFeatureCount,
            'retrievedFeatureCount': collection.retrievedFeatureCount,
          },
      ]),
    },
    'graph': {
      'nodeCount': report.graph.nodes.length,
      'edgeCount': report.graph.edges.length,
    },
    'outcomes': {
      for (final outcome in AssociationOutcome.values)
        outcome.name: report.count(outcome),
    },
    'featureCount': report.features.length,
    'unsupportedSemanticsCount': report.unsupportedSemanticsCount,
    'features': _sorted([
      for (final diagnostic in report.features)
        {
          'kind': diagnostic.kind.name,
          'sourceContract': _contract(diagnostic.sourceContract),
          'feature': diagnostic.feature,
          'outcome': diagnostic.outcome.name,
          'reason': diagnostic.reason,
          'semanticsVerified': diagnostic.semanticsVerified,
          'location': diagnostic.location == null
              ? null
              : {
                  'latitude': diagnostic.location!.latitude,
                  'longitude': diagnostic.location!.longitude,
                },
          'edges': _sorted([
            for (final edge in diagnostic.edges)
              {
                'edgeIds': edge.edgeIds.toList()..sort(),
                'distanceMetres': edge.distanceMetres,
              },
          ]),
          'nodes': _sorted([
            for (final node in diagnostic.nodes)
              {
                'nodeId': node.nodeId,
                'distanceMetres': node.distanceMetres,
                'turns': _sorted([
                  for (final turn in node.turns)
                    {'incomingEdgeId': turn.$1, 'outgoingEdgeId': turn.$2},
                ]),
              },
          ]),
        },
    ]),
    'limitations': report.limitations.toList()..sort(),
  };
  return const JsonEncoder.withIndent('  ').convert(_canonical(document));
}

Map<String, Object?> _layer(NavigationSourceLayer layer) => {
      'kind': layer.kind.name,
      'layerId': layer.layerId,
      'layerName': layer.layerName,
      'serviceUrl': layer.serviceUrl,
    };

Map<String, Object?> _contract(MainRoadsNetworkSourceContract contract) => {
      'serviceUrl': contract.serviceUrl,
      'layerId': contract.layerId,
      'layerName': contract.layerName,
      'sourceWkid': contract.sourceWkid,
      'sourceLatestWkid': contract.sourceLatestWkid,
      'requestedOutputWkid': contract.requestedOutputWkid,
      'datumTransformationRequested': contract.datumTransformationRequested,
      'datumTransformation': contract.datumTransformation,
    };

List<Object?> _sorted(List<Object?> items) {
  final entries = [
    for (final item in items) (jsonEncode(_canonical(item)), item),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final entry in entries) entry.$2];
}

Object? _canonical(Object? value) {
  if (value == null || value is bool || value is String || value is int) {
    return value;
  }
  if (value is double && value.isFinite) return value;
  if (value is List) return value.map(_canonical).toList();
  if (value is Map) {
    if (value.keys.any((key) => key is! String)) {
      throw const FormatException('JSON object keys must be strings.');
    }
    final keys = value.keys.cast<String>().toList()..sort();
    return {for (final key in keys) key: _canonical(value[key])};
  }
  throw FormatException('Unsupported JSON value: ${value.runtimeType}.');
}
