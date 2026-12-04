import 'dart:convert';

import 'package:dio/dio.dart';

/// Investigation source (NOT the production service constant in lib/).
const String investigationBaseUrl =
    'https://gisservices.mainroads.wa.gov.au/arcgis/rest/services/OpenData/HVS_Networks_DataPortal/MapServer';

/// Thrown for request failures, ArcGIS error payloads and malformed responses.
/// A failure is never represented as an empty result.
class ProbeException implements Exception {
  final int layerId;
  final String message;
  const ProbeException(this.layerId, this.message);
  @override
  String toString() => 'ProbeException(layer $layerId): $message';
}

class LayerData {
  final int layerId;
  final Map<String, dynamic> metadata;
  final List<Map<String, dynamic>> rows;

  /// False when pagination stopped before the service reported the end.
  final bool complete;
  final int pages;
  final String? incompleteReason;
  const LayerData(this.layerId, this.metadata, this.rows, this.complete,
      this.pages, this.incompleteReason);
}

Dio buildProbeDio() => Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
      responseType: ResponseType.plain,
    ));

Uri layerUri(int layerId,
    {String? path,
    Map<String, String>? query,
    String baseUrl = investigationBaseUrl}) {
  final base = Uri.parse(baseUrl);
  return base.replace(
    pathSegments: [...base.pathSegments, '$layerId', if (path != null) path],
    queryParameters: query,
  );
}

Map<String, dynamic> _decode(int layerId, Response r) {
  if (r.statusCode != 200) {
    throw ProbeException(layerId, 'Unexpected status ${r.statusCode}');
  }
  try {
    final raw = r.data;
    final data = raw is String ? jsonDecode(raw) : raw;
    if (data is! Map) {
      throw const FormatException('Response is not a JSON object');
    }
    if (data['error'] != null) {
      final e = data['error'];
      throw ProbeException(
          layerId, 'ArcGIS error: ${e is Map ? e['message'] ?? e['code'] : e}');
    }
    return Map<String, dynamic>.from(data);
  } on FormatException catch (e) {
    throw ProbeException(layerId, 'Malformed response: ${e.message}');
  }
}

Future<Map<String, dynamic>> _get(Dio dio, int layerId, Uri uri) async {
  try {
    return _decode(layerId, await dio.getUri(uri));
  } on DioException catch (e) {
    throw ProbeException(layerId,
        'Request failed: ${e.type.name} status=${e.response?.statusCode}');
  }
}

/// GET [uri] and decode a JSON object; same failure handling as the other probes.
Future<Map<String, dynamic>> fetchJson(Dio dio, int layerId, Uri uri) =>
    _get(dio, layerId, uri);

Future<Map<String, dynamic>> fetchLayerMetadata(Dio dio, int layerId,
        {String baseUrl = investigationBaseUrl}) =>
    _get(dio, layerId,
        layerUri(layerId, query: {'f': 'json'}, baseUrl: baseUrl));

/// Collects independent metadata and bounded response samples, not a snapshot.
Future<Map<String, dynamic>> fetchLayer78IdentityEvidence(
  Dio dio, {
  String baseUrl = investigationBaseUrl,
  int sampleSize = 10,
}) async {
  if (sampleSize <= 0) throw ArgumentError.value(sampleSize, 'sampleSize');
  const id = 78;
  final evidence = <String, dynamic>{
    'layerId': id,
    'sampleSize': sampleSize,
    'sampleIsCompleteSnapshot': false,
    'note': 'Samples cannot establish identifier stability across revisions.',
  };

  Future<void> capture(String key, Future<Map<String, dynamic>> Function() f,
      {Map<String, dynamic> context = const {}}) async {
    try {
      evidence[key] = {'status': 'success', ...context, ...await f()};
    } on ProbeException catch (e) {
      evidence[key] = {'status': 'failed', ...context, 'error': e.message};
    }
  }

  Map<String, dynamic> metadataFields(Map<String, dynamic> data) => {
        for (final key in [
          'currentVersion',
          'name',
          'capabilities',
          'supportedQueryFormats',
          'objectIdField',
          'objectIdFieldName',
          'globalIdField',
          'globalIdFieldName',
          'uniqueIdField',
          'hasVersionedData',
          'editingInfo',
          'fields',
        ])
          if (data.containsKey(key)) key: data[key],
      };

  final serviceUri = Uri.parse(baseUrl).replace(queryParameters: {'f': 'json'});
  final layerMetadataUri = layerUri(id, query: {'f': 'json'}, baseUrl: baseUrl);
  await capture('serviceMetadata', () async {
    final data = await _get(dio, id, serviceUri);
    if (data['layers'] is! List) {
      throw const ProbeException(
          id, 'Malformed service metadata: missing layers');
    }
    return {...metadataFields(data), 'response': data};
  }, context: {
    'requestUri': serviceUri.toString(),
    'query': {'f': 'json'}
  });
  await capture('layerMetadata', () async {
    final data = await _get(dio, id, layerMetadataUri);
    if (data['id'] != id ||
        data['name'] is! String ||
        data['fields'] is! List) {
      throw const ProbeException(id, 'Malformed layer 78 metadata');
    }
    return {...metadataFields(data), 'response': data};
  }, context: {
    'requestUri': layerMetadataUri.toString(),
    'query': {'f': 'json'}
  });

  for (final format in ['json', 'geojson']) {
    final query = {
      'where': '1=1',
      'outFields': '*',
      'returnGeometry': 'true',
      'orderByFields': 'OBJECTID',
      'outSR': '4326',
      'resultOffset': '0',
      'resultRecordCount': '$sampleSize',
      'f': format,
    };
    final uri = layerUri(id, path: 'query', query: query, baseUrl: baseUrl);
    await capture(format == 'json' ? 'esriJsonSample' : 'geoJsonSample',
        () async {
      final data = await _get(dio, id, uri);
      final features = data['features'];
      if (features is! List ||
          (format == 'geojson' && data['type'] != 'FeatureCollection') ||
          (data.containsKey('exceededTransferLimit') &&
              data['exceededTransferLimit'] is! bool) ||
          (features.isEmpty && data['exceededTransferLimit'] == true) ||
          features.length > sampleSize) {
        throw const ProbeException(id, 'Malformed sampled query response');
      }
      final rows = <Map<String, dynamic>>[];
      for (final feature in features) {
        final attrs = feature is Map
            ? feature[format == 'json' ? 'attributes' : 'properties']
            : null;
        if (attrs is! Map ||
            (format == 'geojson' && feature['type'] != 'Feature')) {
          throw const ProbeException(id,
              'Sample feature has no attributes/properties or is not a GeoJSON Feature');
        }
        final geometry = feature['geometry'];
        if (geometry is! Map ||
            (format == 'json' && geometry['paths'] is! List) ||
            (format == 'geojson' &&
                (!['LineString', 'MultiLineString']
                        .contains(geometry['type']) ||
                    geometry['coordinates'] is! List))) {
          throw const ProbeException(
              id, 'Sample feature has malformed geometry');
        }
        rows.add({
          'objectId': attrs['OBJECTID'],
          'globalIdPresent': attrs.containsKey('GlobalID'),
          'globalId': attrs['GlobalID'],
          'observedAttributes': Map<String, dynamic>.from(attrs),
          if (format == 'geojson' && feature.containsKey('id'))
            'geoJsonFeatureId': feature['id'],
        });
      }
      final valid = rows
          .map((r) => r['globalId'])
          .whereType<String>()
          .map((v) => v.trim())
          .where((v) => v.isNotEmpty)
          .toList();
      return {
        'responseMetadata': {
          for (final entry in data.entries)
            if (entry.key != 'features') entry.key: entry.value,
        },
        'sampledFeatureCount': rows.length,
        'exceededTransferLimit': data['exceededTransferLimit'],
        'missingGlobalIdCount':
            rows.where((r) => r['globalIdPresent'] == false).length,
        'invalidGlobalIdCount': rows.where((r) {
          final v = r['globalId'];
          return r['globalIdPresent'] == true &&
              (v is! String || v.trim().isEmpty);
        }).length,
        'duplicateValidGlobalIdCount': valid.length - valid.toSet().length,
        'rows': rows,
      };
    }, context: {'requestUri': uri.toString(), 'query': query});
  }
  final esri = evidence['esriJsonSample'] as Map;
  final geo = evidence['geoJsonSample'] as Map;
  if (esri['status'] == 'success' && geo['status'] == 'success') {
    final esriRows = (esri['rows'] as List).cast<Map<String, dynamic>>();
    final geoRows = (geo['rows'] as List).cast<Map<String, dynamic>>();
    Map<int, List<Map<String, dynamic>>> byObjectId(
        List<Map<String, dynamic>> rows) {
      final result = <int, List<Map<String, dynamic>>>{};
      for (final row in rows) {
        final objectId = row['objectId'];
        if (objectId is int) {
          result.putIfAbsent(objectId, () => []).add(row);
        }
      }
      return result;
    }

    final esriById = byObjectId(esriRows);
    final geoById = byObjectId(geoRows);
    final ids = {...esriById.keys, ...geoById.keys}.toList()..sort();
    evidence['representationComparison'] = {
      'matchingBasis': 'Exact integer OBJECTID within these bounded samples '
          'only; not stable identity or proof of the same source revision.',
      'rowsWithNonIntegerObjectId': {
        'esriJson': esriRows.length -
            esriById.values.fold<int>(0, (n, rows) => n + rows.length),
        'geoJson': geoRows.length -
            geoById.values.fold<int>(0, (n, rows) => n + rows.length),
      },
      'objectIds': [
        for (final objectId in ids)
          {
            'objectId': objectId,
            'esriJsonRows': esriById[objectId] ?? [],
            'geoJsonRows': geoById[objectId] ?? [],
            'unambiguousMatch': esriById[objectId]?.length == 1 &&
                geoById[objectId]?.length == 1,
          }
      ],
    };
  }
  evidence['allRequestsSuccessful'] = [
    'serviceMetadata',
    'layerMetadata',
    'esriJsonSample',
    'geoJsonSample'
  ].every((key) => (evidence[key] as Map)['status'] == 'success');
  return evidence;
}

/// Fetches every attribute row (no geometry) using resultOffset/resultRecordCount.
/// Stops only when the service stops reporting `exceededTransferLimit` (or
/// returns an empty page). If [maxPages] is hit the result is marked incomplete.
/// Throws [ProbeException] on any failed or malformed page.
Future<LayerData> fetchAllAttributes(
  Dio dio,
  int layerId, {
  String baseUrl = investigationBaseUrl,
  int pageSize = 1000,
  int maxPages = 500,
  Duration delay = const Duration(milliseconds: 250),
}) async {
  final metadata = await fetchLayerMetadata(dio, layerId, baseUrl: baseUrl);
  final max = metadata['maxRecordCount'];
  final size = max is int && max > 0 && max < pageSize ? max : pageSize;

  final rows = <Map<String, dynamic>>[];
  var offset = 0;
  var pages = 0;
  while (true) {
    if (pages >= maxPages) {
      return LayerData(layerId, metadata, rows, false, pages,
          'maxPages ($maxPages) reached');
    }
    final uri = layerUri(layerId, path: 'query', baseUrl: baseUrl, query: {
      'where': '1=1',
      'outFields': '*',
      'returnGeometry': 'false',
      'orderByFields': 'OBJECTID',
      'resultOffset': '$offset',
      'resultRecordCount': '$size',
      'f': 'json',
    });
    final data = await _get(dio, layerId, uri);
    final features = data['features'];
    if (features is! List) {
      throw ProbeException(
          layerId, 'Malformed response: missing features list');
    }
    for (final f in features) {
      final a = f is Map ? f['attributes'] : null;
      if (a is! Map) {
        throw ProbeException(
            layerId, 'Malformed response: feature without attributes');
      }
      rows.add(Map<String, dynamic>.from(a));
    }
    pages++;
    offset += features.length;
    final more = data['exceededTransferLimit'] == true;
    if (features.isEmpty) {
      if (more) {
        return LayerData(layerId, metadata, rows, false, pages,
            'empty page while exceededTransferLimit was true');
      }
      break;
    }
    if (!more) break;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }
  return LayerData(layerId, metadata, rows, true, pages, null);
}
