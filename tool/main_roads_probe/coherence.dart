import 'dart:convert';

import 'package:dio/dio.dart';

import 'arcgis_client.dart';

const _declarationPaths = <String>[
  'currentVersion',
  'capabilities',
  'supportedQueryFormats',
  'editingInfo',
  'editingInfo.lastEditDate',
  'hasVersionedData',
  'isDataVersioned',
  'isDataArchived',
  'supportsHistoricMoment',
  'archivingInfo.supportsQueryWithHistoricMoment',
  'advancedQueryCapabilities.supportsQueryWithHistoricMoment',
  'advancedQueryCapabilities.supportsQueryWithResultType',
  'advancedQueryCapabilities.supportsPagination',
  'advancedQueryCapabilities.supportsOrderBy',
  'advancedQueryCapabilities.supportsStatistics',
  'supportsQueryWithHistoricMoment',
  'supportsQueryWithResultType',
  'supportsPagination',
  'supportsOrderBy',
  'supportsStatistics',
  'syncEnabled',
  'syncCapabilities',
  'extractChangesCapabilities',
  'supportsDisconnectedEditing',
  'singleFusedMapCache',
  'tileInfo',
  'isDataReplicaTracked',
  'dataSource',
  'objectIdField',
  'objectIdFieldName',
  'uniqueIdField',
  'indexes',
];

/// Explicitly distinguishes missing declarations from false or malformed ones.
Map<String, dynamic> coherenceDeclarations(Map<String, dynamic>? response) {
  final result = <String, dynamic>{};
  for (final path in _declarationPaths) {
    dynamic value = response;
    var present = response != null;
    var malformedParent = false;
    for (final part in path.split('.')) {
      if (value is! Map) {
        malformedParent = true;
        present = false;
        break;
      }
      if (!value.containsKey(part)) {
        present = false;
        break;
      }
      value = value[part];
    }
    result[path] = present
        ? {'status': 'present', 'value': value}
        : {
            'status': response == null
                ? 'unavailable'
                : malformedParent
                    ? 'malformed parent'
                    : 'absent'
          };
  }
  return result;
}

bool _declaresTrue(Map<String, dynamic>? metadata, String name) {
  final advanced = metadata?['advancedQueryCapabilities'];
  final archiving = metadata?['archivingInfo'];
  final values = [
    if (advanced is Map && advanced.containsKey(name)) advanced[name],
    if (archiving is Map && archiving.containsKey(name)) archiving[name],
    if (metadata?.containsKey(name) == true) metadata?[name],
  ];
  return values.isNotEmpty && values.every((v) => v == true);
}

bool _isRevisionEvidenceHeader(String name) =>
    RegExp(r'(revision|generation|replica|snapshot|historic|version)',
            caseSensitive: false)
        .hasMatch(name);

bool _isAuthenticationHeader(String name) {
  final lower = name.toLowerCase();
  if (RegExp(
          r'(authorization|cookie|api[-_]?key|access[-_]?token|auth[-_]?token|esri[-_]?token)')
      .hasMatch(lower)) {
    return true;
  }
  return lower.contains('token') && !_isRevisionEvidenceHeader(name);
}

/// Compares JSON values without treating object-key ordering as a change.
String _canonical(Object? value) {
  Object? normalize(Object? v) {
    if (v is Map) {
      final keys = v.keys.map((e) => e.toString()).toList()..sort();
      return {for (final k in keys) k: normalize(v[k])};
    }
    if (v is List) return v.map(normalize).toList();
    return v;
  }

  return jsonEncode(normalize(value));
}

bool _validPolylineGeometry(Object? value) {
  if (value is! Map || value['paths'] is! List) return false;
  final paths = value['paths'] as List;
  if (paths.isEmpty) return false;
  for (final path in paths) {
    if (path is! List || path.length < 2) return false;
    for (final point in path) {
      if (point is! List ||
          point.length < 2 ||
          point.take(2).any(
              (coordinate) => coordinate is! num || !coordinate.isFinite)) {
        return false;
      }
    }
  }
  return true;
}

/// All operations are read-only and bounded except the authoritative ID set.
Future<Map<String, dynamic>> fetchLayer78CoherenceEvidence(
  Dio dio, {
  String baseUrl = investigationBaseUrl,
  int pageSize = 10,
}) async {
  if (pageSize <= 0 || pageSize > 100) {
    throw ArgumentError.value(pageSize, 'pageSize');
  }
  final requests = <String, dynamic>{};
  final serviceUri = Uri.parse(baseUrl).replace(queryParameters: {'f': 'json'});
  final metadataUri = layerUri(78, query: {'f': 'json'}, baseUrl: baseUrl);

  Future<Map<String, dynamic>?> capture(String name, Uri uri) async {
    final evidence = <String, dynamic>{
      'requestUri': uri.toString(),
      'query': uri.queryParameters,
      'startedAtUtc': DateTime.now().toUtc().toIso8601String(),
    };
    requests[name] = evidence;
    Object? rawResponse;
    try {
      final response = await dio.getUri<dynamic>(
        uri,
        options: Options(validateStatus: (_) => true),
      );
      evidence['statusCode'] = response.statusCode;
      rawResponse = response.data;
      dynamic headerValue(List<String>? values) {
        if (values == null) return null;
        return values.length == 1 ? values.single : List<String>.from(values);
      }

      List<String>? headerValues(String name) {
        for (final entry in response.headers.map.entries) {
          if (entry.key.toLowerCase() == name) return entry.value;
        }
        return null;
      }

      evidence['headers'] = {
        for (final key in [
          'date',
          'etag',
          'last-modified',
          'cache-control',
          'expires',
          'age',
          'vary',
        ])
          key: headerValue(headerValues(key)),
        for (final entry in response.headers.map.entries)
          if (_isRevisionEvidenceHeader(entry.key) &&
              !_isAuthenticationHeader(entry.key))
            entry.key: List<String>.from(entry.value),
      };
      final raw = rawResponse;
      dynamic decoded;
      try {
        decoded = raw is String ? jsonDecode(raw) : raw;
      } on FormatException catch (e) {
        evidence['status'] = 'failed';
        evidence['error'] = 'Malformed JSON: ${e.message}';
        evidence['rawResponse'] = raw;
        return null;
      }
      evidence['response'] = decoded;
      if (response.statusCode != 200 ||
          decoded is! Map ||
          decoded['error'] != null) {
        evidence['status'] = 'failed';
        evidence['error'] = 'HTTP error, ArcGIS error, or non-object response';
        return null;
      }
      evidence['status'] = 'success';
      return Map<String, dynamic>.from(decoded);
    } on DioException catch (e) {
      evidence['status'] = 'failed';
      evidence['statusCode'] = e.response?.statusCode;
      evidence['error'] = 'Request failed: ${e.type.name}';
      return null;
    } on Object catch (e) {
      evidence['status'] = 'failed';
      evidence['error'] = 'Response processing failed: ${e.runtimeType}';
      if (rawResponse != null) evidence['rawResponse'] = rawResponse;
      return null;
    } finally {
      evidence['finishedAtUtc'] = DateTime.now().toUtc().toIso8601String();
    }
  }

  Uri query(Map<String, String> parameters) => layerUri(78,
      path: 'query',
      baseUrl: baseUrl,
      query: {'where': '1=1', ...parameters, 'f': 'json'});

  final serviceBefore = await capture('serviceBefore', serviceUri);
  final layerBefore = await capture('layerBefore', metadataUri);
  final capabilities = layerBefore?['capabilities'];
  final canQuery = layerBefore?['id'] == 78 &&
      capabilities is String &&
      capabilities.split(',').any((v) => v.trim().toLowerCase() == 'query');
  final canPage = canQuery &&
      _declaresTrue(layerBefore, 'supportsPagination') &&
      _declaresTrue(layerBefore, 'supportsOrderBy');
  Map<String, dynamic>? count;
  Map<String, dynamic>? idsBefore;
  Map<String, dynamic>? idsAfter;
  Map<String, dynamic>? page;
  Map<String, dynamic>? repeat;
  Map<String, dynamic>? secondPage;
  final historicRequestNames = <String>[];
  if (canQuery) {
    count = await capture('count', query({'returnCountOnly': 'true'}));
    idsBefore = await capture('idsBefore', query({'returnIdsOnly': 'true'}));
    if (canPage) {
      Map<String, String> pageParameters(int offset) => {
            'outFields': '*',
            'returnGeometry': 'true',
            'orderByFields': 'OBJECTID',
            'resultOffset': '$offset',
            'resultRecordCount': '$pageSize',
          };
      page = await capture('page0', query(pageParameters(0)));
      secondPage = await capture('page1', query(pageParameters(pageSize)));
      repeat = await capture('page0Repeat', query(pageParameters(0)));
    }
    idsAfter = await capture('idsAfter', query({'returnIdsOnly': 'true'}));
  }

  // An advertised historic-moment query is exercised only with a source
  // lastEditDate. This is a query parameter, not a source-issued snapshot token.
  final editingInfo = layerBefore?['editingInfo'];
  final lastEdit = editingInfo is Map ? editingInfo['lastEditDate'] : null;
  if (canQuery &&
      _declaresTrue(layerBefore, 'supportsQueryWithHistoricMoment') &&
      lastEdit is int &&
      lastEdit >= 0) {
    historicRequestNames.addAll(['historicCount', 'historicIds']);
    await capture(
        'historicCount',
        query({
          'returnCountOnly': 'true',
          'historicMoment': '$lastEdit',
        }));
    await capture(
        'historicIds',
        query({
          'returnIdsOnly': 'true',
          'historicMoment': '$lastEdit',
        }));
    if (canPage) {
      historicRequestNames.add('historicPage0');
      await capture(
          'historicPage0',
          query({
            'outFields': '*',
            'returnGeometry': 'true',
            'orderByFields': 'OBJECTID',
            'resultOffset': '0',
            'resultRecordCount': '$pageSize',
            'historicMoment': '$lastEdit',
          }));
    }
  }
  final serviceAfter = await capture('serviceAfter', serviceUri);
  final layerAfter = await capture('layerAfter', metadataUri);

  List<int>? validIds(Map<String, dynamic>? data) {
    final raw = data?['objectIds'];
    if (raw is! List ||
        raw.any((v) => v is! int || v < 0) ||
        data?['exceededTransferLimit'] == true ||
        (data?.containsKey('exceededTransferLimit') == true &&
            data?['exceededTransferLimit'] is! bool)) {
      return null;
    }
    final values = raw.cast<int>().toList()..sort();
    return values.toSet().length == values.length ? values : null;
  }

  final beforeIds = validIds(idsBefore);
  final afterIds = validIds(idsAfter);
  final expectedCount = count?['count'];
  final countValid = expectedCount is int &&
      expectedCount >= 0 &&
      (count?.containsKey('exceededTransferLimit') != true ||
          count?['exceededTransferLimit'] == false);
  final idsConsistent = countValid &&
      beforeIds != null &&
      afterIds != null &&
      beforeIds.length == expectedCount &&
      _canonical(beforeIds) == _canonical(afterIds);

  bool validPage(Map<String, dynamic>? data, int offset, List<int>? orderedIds,
      {required bool idsAreConsistent}) {
    final features = data?['features'];
    if (!idsAreConsistent ||
        orderedIds == null ||
        features is! List ||
        features.length > pageSize ||
        (data?.containsKey('exceededTransferLimit') == true &&
            data?['exceededTransferLimit'] is! bool)) {
      return false;
    }
    final end = (offset + pageSize).clamp(0, orderedIds.length);
    final expected =
        offset >= orderedIds.length ? <int>[] : orderedIds.sublist(offset, end);
    final actual = <int>[];
    for (final feature in features) {
      if (feature is! Map ||
          feature['attributes'] is! Map ||
          !_validPolylineGeometry(feature['geometry'])) {
        return false;
      }
      final attrs = feature['attributes'] as Map;
      final id = attrs['OBJECTID'];
      if (id is! int) return false;
      actual.add(id);
    }
    if (_canonical(actual) != _canonical(expected)) return false;
    final more = end < orderedIds.length;
    if (data?['exceededTransferLimit'] == true && !more) return false;
    if (data?['exceededTransferLimit'] == false && more) return false;
    return true;
  }

  final pagesValid =
      validPage(page, 0, beforeIds, idsAreConsistent: idsConsistent) &&
          validPage(secondPage, pageSize, beforeIds,
              idsAreConsistent: idsConsistent) &&
          validPage(repeat, 0, beforeIds, idsAreConsistent: idsConsistent);
  final repeated = pagesValid && _canonical(page) == _canonical(repeat);
  final metadataAvailable = serviceBefore != null &&
      serviceAfter != null &&
      layerBefore != null &&
      layerAfter != null;
  final metadataSame = metadataAvailable &&
      _canonical(serviceBefore) == _canonical(serviceAfter) &&
      _canonical(layerBefore) == _canonical(layerAfter);
  final historicFailures = historicRequestNames
      .where((name) => (requests[name] as Map?)?['status'] != 'success')
      .toList();
  Map<String, dynamic>? historicResponse(String name) {
    final response = (requests[name] as Map?)?['response'];
    return response is Map ? Map<String, dynamic>.from(response) : null;
  }

  final historicCountData = historicResponse('historicCount');
  final historicIdsData = historicResponse('historicIds');
  final historicPageData = historicResponse('historicPage0');
  final historicCount = historicCountData?['count'];
  final historicCountValid = historicCount is int &&
      historicCount >= 0 &&
      (historicCountData?.containsKey('exceededTransferLimit') != true ||
          historicCountData?['exceededTransferLimit'] == false);
  final historicIds = validIds(historicIdsData);
  final historicIdsConsistent = historicCountValid &&
      historicIds != null &&
      historicIds.length == historicCount;
  final historicPageValid = !historicRequestNames.contains('historicPage0') ||
      validPage(historicPageData, 0, historicIds,
          idsAreConsistent: historicIdsConsistent);
  final historicResponseFailures = <String>[
    if (historicRequestNames.contains('historicCount') && !historicCountValid)
      'historicCount',
    if (historicRequestNames.contains('historicIds') && !historicIdsConsistent)
      'historicIds',
    if (!historicPageValid) 'historicPage0',
  ];
  final historicQueriesSuccessful =
      historicFailures.isEmpty && historicResponseFailures.isEmpty;
  return {
    'layerId': 78,
    'pageSize': pageSize,
    'requests': requests,
    'declarations': {
      'serviceBefore': coherenceDeclarations(serviceBefore),
      'layerBefore': coherenceDeclarations(layerBefore),
      'serviceAfter': coherenceDeclarations(serviceAfter),
      'layerAfter': coherenceDeclarations(layerAfter),
    },
    'queryCapability': canQuery ? 'declared' : 'absent, false, or malformed',
    'paginationAndOrdering':
        canPage ? 'declared' : 'absent, false, or malformed',
    'metadataComparison': !metadataAvailable
        ? 'inconclusive'
        : metadataSame
            ? 'unchanged'
            : 'changed',
    'objectIdCountConsistency': idsConsistent ? 'observed' : 'inconclusive',
    'boundedPageConsistency': pagesValid ? 'observed' : 'inconclusive',
    'immediateRepeatability': repeated ? 'observed' : 'inconclusive',
    'historicQueryOutcome': historicRequestNames.isEmpty
        ? 'not attempted'
        : historicFailures.isNotEmpty
            ? 'failed'
            : historicResponseFailures.isNotEmpty
                ? 'inconclusive'
                : 'successful',
    'historicRequestFailures': historicFailures,
    'historicResponseFailures': historicResponseFailures,
    'historicResponseValidation': historicRequestNames.isEmpty
        ? 'not attempted'
        : historicResponseFailures.isEmpty
            ? 'observed'
            : 'inconclusive',
    'retrievalCoverage':
        idsConsistent && pagesValid && beforeIds.length <= pageSize * 2
            ? 'all features represented in bounded pages'
            : 'bounded sample only or inconclusive',
    'sourceRevisionPinning': 'not established',
    'immutableSnapshotCoherence': 'not established',
    'historicMomentNote': 'A source lastEditDate is not a snapshot token. '
        'Historic query acceptance alone does not establish immutable retention '
        'or a coherent complete retrieval.',
    'decision': idsConsistent &&
            pagesValid &&
            repeated &&
            metadataSame &&
            historicQueriesSuccessful
        ? 'observational repeatability and ID/count consistency only'
        : 'unsupported or inconclusive',
  };
}
