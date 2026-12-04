import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/main_roads_probe/coherence.dart';
import '../../tool/main_roads_probe/report.dart';
import '../../tool/main_roads_probe/summary.dart';

class FixtureAdapter implements HttpClientAdapter {
  FixtureAdapter({
    this.pagination = true,
    this.changedMetadata = false,
    this.changedRepeat = false,
    this.contradictoryTransfer = false,
    this.historic = false,
    this.historicInArchivingInfo = false,
    this.historicFailure = false,
    this.historicCountResponse,
    this.historicIdsResponse,
    this.historicPageResponse,
    this.repeatedHeaders = false,
    this.geometry = const {
      'paths': [
        [
          [0.0, 0.0],
          [1.0, 1.0]
        ]
      ]
    },
  });

  final Object? pagination;
  final bool changedMetadata;
  final bool changedRepeat;
  final bool contradictoryTransfer;
  final bool historic;
  final bool historicInArchivingInfo;
  final bool historicFailure;
  final Object? historicCountResponse;
  final Object? historicIdsResponse;
  final Object? historicPageResponse;
  final bool repeatedHeaders;
  final Object? geometry;
  int metadataCalls = 0;
  int pageZeroCalls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? data,
      Future<void>? cancel) async {
    final uri = options.uri;
    Object body;
    if (uri.path.endsWith('/MapServer')) {
      body = {'currentVersion': 11.1};
    } else if (!uri.path.endsWith('/query')) {
      metadataCalls++;
      body = {
        'id': 78,
        'capabilities': 'Query,Map,Data',
        'editingInfo': {
          'lastEditDate': changedMetadata && metadataCalls > 1 ? 2 : 1
        },
        'advancedQueryCapabilities': {
          if (pagination != null) 'supportsPagination': pagination,
          'supportsOrderBy': true,
          if (!historicInArchivingInfo)
            'supportsQueryWithHistoricMoment': historic,
        },
        'archivingInfo': {
          'supportsQueryWithHistoricMoment': historicInArchivingInfo,
        },
      };
    } else if (historicFailure &&
        uri.queryParameters.containsKey('historicMoment')) {
      body = {
        'error': {'message': 'historic query unavailable'}
      };
    } else if (uri.queryParameters.containsKey('historicMoment') &&
        uri.queryParameters['returnCountOnly'] == 'true' &&
        historicCountResponse != null) {
      body = historicCountResponse!;
    } else if (uri.queryParameters.containsKey('historicMoment') &&
        uri.queryParameters['returnIdsOnly'] == 'true' &&
        historicIdsResponse != null) {
      body = historicIdsResponse!;
    } else if (uri.queryParameters.containsKey('historicMoment') &&
        uri.queryParameters.containsKey('resultOffset') &&
        historicPageResponse != null) {
      body = historicPageResponse!;
    } else if (uri.queryParameters['returnCountOnly'] == 'true') {
      body = {'count': 3};
    } else if (uri.queryParameters['returnIdsOnly'] == 'true') {
      body = {
        'objectIds': [3, 1, 2]
      };
    } else {
      final offset = int.parse(uri.queryParameters['resultOffset']!);
      if (offset == 0) pageZeroCalls++;
      final ids = offset == 0 ? [1, 2] : [3];
      body = {
        'features': [
          for (final id in ids)
            {
              'attributes': {
                'OBJECTID': id,
                'name': changedRepeat && pageZeroCalls > 1 ? 'changed' : 'same'
              },
              if (geometry != null) 'geometry': geometry,
            }
        ],
        'exceededTransferLimit': contradictoryTransfer ? false : offset == 0,
      };
    }
    return ResponseBody.fromString(jsonEncode(body), 200, headers: {
      Headers.contentTypeHeader: ['application/json'],
      'etag':
          repeatedHeaders ? ['"observed-1"', '"observed-2"'] : ['"observed"'],
      'last-modified': ['Wed, 01 Jan 2020 00:00:00 GMT'],
      'x-snapshot-token':
          repeatedHeaders ? ['snapshot-42a', 'snapshot-42b'] : ['snapshot-42'],
      'x-revision-token':
          repeatedHeaders ? ['revision-43a', 'revision-43b'] : ['revision-43'],
      'x-auth-token': ['credential-value'],
      'authorization': ['******'],
      'x-snapshot-authorization': ['******'],
    });
  }

  @override
  void close({bool force = false}) {}
}

Dio fixtureDio(FixtureAdapter adapter) =>
    Dio(BaseOptions(responseType: ResponseType.plain))
      ..httpClientAdapter = adapter;

void main() {
  test('records missing, malformed, and present capability declarations', () {
    final declarations = coherenceDeclarations({
      'advancedQueryCapabilities': {
        'supportsPagination': 'yes',
        'supportsOrderBy': true,
      },
    });
    expect(declarations['editingInfo'], {'status': 'absent'});
    expect(declarations['advancedQueryCapabilities.supportsPagination'],
        {'status': 'present', 'value': 'yes'});
    expect(declarations['advancedQueryCapabilities.supportsOrderBy'],
        {'status': 'present', 'value': true});
    expect(coherenceDeclarations(null)['currentVersion'],
        {'status': 'unavailable'});
    expect(
        coherenceDeclarations({'advancedQueryCapabilities': 'invalid'})[
            'advancedQueryCapabilities.supportsPagination'],
        {'status': 'malformed parent'});
  });

  test('preserves requests and labels repeatability as observational',
      () async {
    final result = await fetchLayer78CoherenceEvidence(
        fixtureDio(FixtureAdapter()),
        pageSize: 2);
    expect(result['objectIdCountConsistency'], 'observed');
    expect(result['boundedPageConsistency'], 'observed');
    expect(result['immediateRepeatability'], 'observed');
    expect(result['historicResponseValidation'], 'not attempted');
    expect(result['sourceRevisionPinning'], 'not established');
    expect(result['immutableSnapshotCoherence'], 'not established');
    expect(result['decision'], contains('observational'));
    final requests = result['requests'] as Map;
    final page = requests['page0'] as Map;
    expect(
        Uri.parse(page['requestUri'] as String).queryParameters, page['query']);
    expect((page['headers'] as Map)['etag'], '"observed"');
    expect((page['headers'] as Map)['x-snapshot-token'], ['snapshot-42']);
    expect((page['headers'] as Map)['x-revision-token'], ['revision-43']);
    expect((page['headers'] as Map).containsKey('x-auth-token'), isFalse);
    expect((page['headers'] as Map).containsKey('authorization'), isFalse);
    expect((page['headers'] as Map).containsKey('x-snapshot-authorization'),
        isFalse);
    expect(page['statusCode'], 200);
    expect(page['startedAtUtc'], isNotNull);
    expect(page['finishedAtUtc'], isNotNull);
    expect((page['response'] as Map)['features'], hasLength(2));
    final summary = buildSummary(
        layers: {}, failures: {}, sampleLimit: 0, generatedAt: 'test');
    summary['coherenceOnly'] = true;
    summary['layer78CoherenceEvidence'] = result;
    expect(renderReport(summary),
        contains('not proof of an immutable source snapshot'));
    expect(renderReport(summary), contains('observational repeatability'));
  });

  test('preserves repeated headers and completes evidence capture', () async {
    final result = await fetchLayer78CoherenceEvidence(
        fixtureDio(FixtureAdapter(repeatedHeaders: true)),
        pageSize: 2);
    final requests = result['requests'] as Map;
    final page = requests['page0'] as Map;
    final headers = page['headers'] as Map;
    expect(result['decision'], contains('observational'));
    expect(headers['etag'], ['"observed-1"', '"observed-2"']);
    expect(headers['x-snapshot-token'], ['snapshot-42a', 'snapshot-42b']);
    expect(headers['x-revision-token'], ['revision-43a', 'revision-43b']);
    expect(headers.containsKey('x-auth-token'), isFalse);
    expect(page['status'], 'success');
    expect((page['response'] as Map)['features'], hasLength(2));
  });

  test('missing or malformed capability prevents page requests', () async {
    for (final capability in [null, 'true', false]) {
      final result = await fetchLayer78CoherenceEvidence(
          fixtureDio(FixtureAdapter(pagination: capability)),
          pageSize: 2);
      expect((result['requests'] as Map).containsKey('page0'), isFalse);
      expect(result['decision'], 'unsupported or inconclusive');
    }
  });

  test('detects changed repeats, metadata and transfer contradictions',
      () async {
    for (final adapter in [
      FixtureAdapter(changedRepeat: true),
      FixtureAdapter(changedMetadata: true),
      FixtureAdapter(contradictoryTransfer: true),
    ]) {
      final result =
          await fetchLayer78CoherenceEvidence(fixtureDio(adapter), pageSize: 2);
      expect(result['decision'], 'unsupported or inconclusive');
    }
    final changed = await fetchLayer78CoherenceEvidence(
        fixtureDio(FixtureAdapter(changedMetadata: true)),
        pageSize: 2);
    expect(changed['metadataComparison'], 'changed');
  });

  test('rejects missing and malformed Esri polyline geometries', () async {
    for (final geometry in [
      null,
      {'paths': 'not a list'},
      {
        'paths': [
          [
            [0.0, 0.0]
          ]
        ]
      },
    ]) {
      final result = await fetchLayer78CoherenceEvidence(
          fixtureDio(FixtureAdapter(geometry: geometry)),
          pageSize: 2);
      expect(result['boundedPageConsistency'], 'inconclusive');
      expect(result['decision'], 'unsupported or inconclusive');
    }
  });

  test('detects historic support in archivingInfo and uses the edit date',
      () async {
    final result = await fetchLayer78CoherenceEvidence(
        fixtureDio(FixtureAdapter(historicInArchivingInfo: true)),
        pageSize: 2);
    final requests = result['requests'] as Map;
    for (final key in ['historicCount', 'historicIds', 'historicPage0']) {
      expect((requests[key] as Map)['query']['historicMoment'], '1');
    }
    expect(
        (result['declarations'] as Map)['layerBefore']
            ['archivingInfo.supportsQueryWithHistoricMoment'],
        {'status': 'present', 'value': true});
    expect(result['historicQueryOutcome'], 'successful');
    expect(result['sourceRevisionPinning'], 'not established');
  });

  test(
      'historic request failures fail overall without erasing ordinary results',
      () async {
    final result = await fetchLayer78CoherenceEvidence(
        fixtureDio(FixtureAdapter(
          historicInArchivingInfo: true,
          historicFailure: true,
        )),
        pageSize: 2);
    final requests = result['requests'] as Map;
    expect(result['objectIdCountConsistency'], 'observed');
    expect(result['boundedPageConsistency'], 'observed');
    expect(result['immediateRepeatability'], 'observed');
    expect(result['historicQueryOutcome'], 'failed');
    expect(result['historicRequestFailures'],
        ['historicCount', 'historicIds', 'historicPage0']);
    expect(result['decision'], 'unsupported or inconclusive');
    expect((requests['historicCount'] as Map)['status'], 'failed');
  });

  test('validates historic counts, IDs, page geometry and ordering', () async {
    final contradictoryCount = FixtureAdapter(
      historicInArchivingInfo: true,
      historicCountResponse: {'count': 4},
    );
    final contradictoryIds = FixtureAdapter(
      historicInArchivingInfo: true,
      historicIdsResponse: {
        'objectIds': [1, 2],
      },
    );
    final exceededTransferLimit = FixtureAdapter(
      historicInArchivingInfo: true,
      historicIdsResponse: {
        'objectIds': [3, 1, 2],
        'exceededTransferLimit': true,
      },
    );
    final malformedGeometry = FixtureAdapter(
      historicInArchivingInfo: true,
      historicPageResponse: {
        'features': [
          for (final id in [1, 2])
            {
              'attributes': {'OBJECTID': id},
              'geometry': {'paths': 'not a list'},
            }
        ],
        'exceededTransferLimit': true,
      },
    );
    final mismatchedOrderedIds = FixtureAdapter(
      historicInArchivingInfo: true,
      historicPageResponse: {
        'features': [
          for (final id in [2, 1])
            {
              'attributes': {'OBJECTID': id},
              'geometry': {
                'paths': [
                  [
                    [0.0, 0.0],
                    [1.0, 1.0]
                  ]
                ]
              },
            }
        ],
        'exceededTransferLimit': true,
      },
    );
    for (final adapter in [
      contradictoryCount,
      contradictoryIds,
      exceededTransferLimit,
      malformedGeometry,
      mismatchedOrderedIds,
    ]) {
      final result =
          await fetchLayer78CoherenceEvidence(fixtureDio(adapter), pageSize: 2);
      expect(result['objectIdCountConsistency'], 'observed');
      expect(result['boundedPageConsistency'], 'observed');
      expect(result['immediateRepeatability'], 'observed');
      expect(result['historicQueryOutcome'], 'inconclusive');
      expect(result['historicResponseValidation'], 'inconclusive');
      expect(result['historicResponseFailures'], isNotEmpty);
      expect(result['decision'], 'unsupported or inconclusive');
    }
  });

  test('preserves HTTP and malformed response failures', () async {
    final dio = Dio(BaseOptions(responseType: ResponseType.plain))
      ..httpClientAdapter = FailureAdapter();
    final result = await fetchLayer78CoherenceEvidence(dio, pageSize: 2);
    final requests = result['requests'] as Map;
    final service = requests['serviceBefore'] as Map;
    final layer = requests['layerBefore'] as Map;
    expect(service['status'], 'failed');
    expect(service['statusCode'], 503);
    expect(service['response'], {'error': 'unavailable'});
    expect((service['headers'] as Map)['x-source-generation'], ['42']);
    expect(layer['rawResponse'], 'not json');
    expect(layer['status'], 'failed');
    expect(result['decision'], 'unsupported or inconclusive');
    final summary = buildSummary(
        layers: {}, failures: {}, sampleLimit: 0, generatedAt: 'test');
    summary['coherenceOnly'] = true;
    summary['layer78CoherenceEvidence'] = result;
    expect(renderReport(summary), contains('INCOMPLETE - unsupported'));
  });
}

class FailureAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? data,
      Future<void>? cancel) async {
    if (options.uri.path.endsWith('/MapServer')) {
      return ResponseBody.fromString('{"error":"unavailable"}', 503, headers: {
        'x-source-generation': ['42']
      });
    }
    return ResponseBody.fromString('not json', 200);
  }

  @override
  void close({bool force = false}) {}
}
