import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_parser.dart';

import '../../tool/main_roads_probe/analysis.dart';
import '../../tool/main_roads_probe/arcgis_client.dart';
import '../../tool/main_roads_probe/report.dart';
import '../../tool/main_roads_probe/summary.dart';

void _identityRegressionTests() {
  test('counts normalized duplicate IDs like the production parser', () async {
    final rows = [
      for (final (index, id) in ['A', ' A ', '\tB\n'].indexed)
        {
          'OBJECTID': index + 1,
          'GlobalID': id,
          'ROAD': 'H001',
          'ROUTE_NE_ID': 1,
          'START_SLK': 0,
          'END_SLK': 1,
          'START_TRUE_DIST': 0,
          'END_TRUE_DIST': 1,
          'MAX_NETWORK': 3,
        },
    ];
    final geometry = {
      'type': 'LineString',
      'coordinates': [
        [115.8, -31.9],
        [115.9, -32.0]
      ],
    };
    final features = [
      for (final row in rows)
        {'type': 'Feature', 'properties': row, 'geometry': geometry}
    ];
    final a = _Adapter((o) {
      if (o.uri.path.endsWith('/MapServer')) return _body({'layers': []});
      if (!o.uri.path.endsWith('/query')) {
        return _body({'id': 78, 'name': 'roads', 'fields': []});
      }
      final geo = o.uri.queryParameters['f'] == 'geojson';
      return _body({
        if (geo) 'type': 'FeatureCollection',
        'features': geo
            ? features
            : [
                for (final row in rows)
                  {
                    'attributes': row,
                    'geometry': {'paths': []}
                  }
              ],
      });
    });

    final result = await fetchLayer78IdentityEvidence(_dio(a));
    expect(result['allRequestsSuccessful'], isTrue);
    for (final key in ['esriJsonSample', 'geoJsonSample']) {
      final sample = result[key] as Map;
      expect(sample['duplicateValidGlobalIdCount'], 1);
      expect(sample['invalidGlobalIdCount'], 0);
      expect((sample['rows'] as List).map((row) => row['globalId']).toList(),
          ['A', ' A ', '\tB\n']);
    }
    const parser = MainRoadsNetworkParser();
    expect(
      parser
          .parseFeatureCollection({
            'type': 'FeatureCollection',
            'features': [features.last],
          })
          .single
          .globalId,
      'B',
    );
    expect(
      () => parser.parseFeatureCollection({
        'type': 'FeatureCollection',
        'features': features,
      }),
      throwsA(isA<MainRoadsParseException>()
          .having((e) => e.field, 'field', 'properties.GlobalID')
          .having((e) => e.featureIndex, 'index', 1)
          .having((e) => e.globalId, 'id', 'A')
          .having((e) => e.problem, 'problem', contains('duplicate'))),
    );
  });

  test('rejects empty samples with an exceeded transfer limit', () async {
    final a = _Adapter((o) {
      if (o.uri.path.endsWith('/MapServer')) return _body({'layers': []});
      if (!o.uri.path.endsWith('/query')) {
        return _body({'id': 78, 'name': 'roads', 'fields': []});
      }
      return _body({
        if (o.uri.queryParameters['f'] == 'geojson')
          'type': 'FeatureCollection',
        'features': [],
        'exceededTransferLimit': true,
      });
    });
    final result = await fetchLayer78IdentityEvidence(_dio(a));
    expect(result['allRequestsSuccessful'], isFalse);
    for (final key in ['esriJsonSample', 'geoJsonSample']) {
      final sample = result[key] as Map;
      expect(sample['status'], 'failed');
      expect(sample['error'], contains('Malformed sampled query response'));
      expect((sample['query'] as Map)['f'],
          key == 'esriJsonSample' ? 'json' : 'geojson');
    }
  });
}

class _Adapter implements HttpClientAdapter {
  final ResponseBody Function(RequestOptions) handler;
  final List<Uri> requests = [];
  _Adapter(this.handler);

  @override
  Future<ResponseBody> fetch(
      RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    requests.add(o.uri);
    return handler(o);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _body(Object json, [int status = 200]) =>
    ResponseBody.fromString(json is String ? json : jsonEncode(json), status,
        headers: {
          Headers.contentTypeHeader: ['application/json']
        });

Dio _dio(_Adapter a) =>
    Dio(BaseOptions(responseType: ResponseType.plain))..httpClientAdapter = a;

Map<String, dynamic> _feat(int id) => {
      'attributes': {'OBJECTID': id}
    };

Segment _seg(int i,
        {String? road = 'H001',
        String? route,
        double? td0,
        double? td1,
        double? slk0,
        double? slk1}) =>
    Segment.fromAttrs(i, {
      'ROAD': road,
      'ROUTE_NE_ID': route,
      'START_TRUE_DIST': td0,
      'END_TRUE_DIST': td1,
      'START_SLK': slk0,
      'END_SLK': slk1,
    });

void main() {
  group('layer 78 identity evidence', () {
    _identityRegressionTests();
    test('preserves the live and failed sandbox captures distinctly', () {
      Map<String, dynamic> readSummary(String path) =>
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

      final live = readSummary(
          'tool/output/main_roads_schema_identity_live_2026-12-03.json');
      final report = File('docs/main_roads_schema_identity_live_2026-12-03.md')
          .readAsStringSync();
      expect(report, renderReport(live));
      expect(live['generatedAt'], '2026-12-03T23:49:59.247860Z');
      expect(live['sourceService'], investigationBaseUrl);
      expect(live['identityOnly'], isTrue);
      expect(live['allLayersCompleteAndSuccessful'], isFalse);
      expect(report, contains('Identity-only run: sample requests succeeded'));
      expect(report, contains('full-layer investigation was not run'));

      final liveEvidence = live['layer78IdentityEvidence'] as Map;
      expect(liveEvidence['allRequestsSuccessful'], isTrue);
      expect(liveEvidence['sampleIsCompleteSnapshot'], isFalse);
      expect(liveEvidence['sampleSize'], 10);
      final failed = readSummary('tool/output/main_roads_schema_summary.json');
      final failedEvidence = failed['layer78IdentityEvidence'] as Map;
      expect(failed['identityOnly'], isTrue);
      expect(failedEvidence['allRequestsSuccessful'], isFalse);
      expect(renderReport(failed), contains('Identity-only run: INCOMPLETE'));

      for (final key in [
        'serviceMetadata',
        'layerMetadata',
        'esriJsonSample',
        'geoJsonSample'
      ]) {
        final request = liveEvidence[key] as Map;
        expect(request['status'], 'success');
        expect(Uri.parse(request['requestUri'] as String).queryParameters,
            request['query']);
        expect((failedEvidence[key] as Map)['status'], 'failed');
      }
      for (final key in ['esriJsonSample', 'geoJsonSample']) {
        final sample = liveEvidence[key] as Map;
        expect(sample['sampledFeatureCount'], 10);
        expect(sample['missingGlobalIdCount'], 10);
      }
    });

    test('separates declarations and representation samples', () async {
      final a = _Adapter((o) {
        if (o.uri.path.endsWith('/MapServer')) {
          return _body(
              {'supportedQueryFormats': 'JSON, geoJSON', 'layers': []});
        }
        if (!o.uri.path.endsWith('/query')) {
          return _body({
            'id': 78,
            'name': 'roads',
            'objectIdField': 'OBJECTID',
            'globalIdField': '',
            'fields': [
              {'name': 'OBJECTID', 'type': 'esriFieldTypeOID'}
            ],
          });
        }
        final geo = o.uri.queryParameters['f'] == 'geojson';
        final attrs = [
          {'OBJECTID': 1, 'GlobalID': 'A'},
          {'OBJECTID': 2, 'GlobalID': ''},
          {'OBJECTID': 3},
          {'OBJECTID': 4, 'GlobalID': 'A'},
          {'OBJECTID': 5, 'GlobalID': 7},
        ];
        return _body({
          if (geo) 'type': 'FeatureCollection',
          if (!geo) 'objectIdFieldName': 'OBJECTID',
          'features': [
            for (final row in attrs)
              geo
                  ? {
                      'type': 'Feature',
                      'id': row['OBJECTID'],
                      'properties': row,
                      'geometry': {'type': 'LineString', 'coordinates': []}
                    }
                  : {
                      'attributes': row,
                      'geometry': {'paths': []}
                    }
          ],
          'exceededTransferLimit': true,
        });
      });
      final result = await fetchLayer78IdentityEvidence(_dio(a));
      expect(result['allRequestsSuccessful'], isTrue);
      expect(result['sampleIsCompleteSnapshot'], isFalse);
      expect((result['serviceMetadata'] as Map)['supportedQueryFormats'],
          'JSON, geoJSON');
      expect((result['layerMetadata'] as Map)['globalIdField'], '');
      expect(
          ((result['esriJsonSample'] as Map)['responseMetadata']
              as Map)['objectIdFieldName'],
          'OBJECTID');
      for (final key in ['esriJsonSample', 'geoJsonSample']) {
        final sample = result[key] as Map;
        expect(sample['sampledFeatureCount'], 5);
        expect(sample['missingGlobalIdCount'], 1);
        expect(sample['invalidGlobalIdCount'], 2);
        expect(sample['duplicateValidGlobalIdCount'], 1);
        expect(sample['exceededTransferLimit'], isTrue);
        expect((sample['query'] as Map)['outSR'], '4326');
        expect((sample['query'] as Map)['returnGeometry'], 'true');
      }
      expect(
          ((result['geoJsonSample'] as Map)['rows'] as List)
              .first['geoJsonFeatureId'],
          1);
      expect(a.requests.length, 4);
    });

    test('preserves requests and compares only observed OBJECTID rows',
        () async {
      final a = _Adapter((o) {
        if (o.uri.path.endsWith('/MapServer')) {
          return _body({
            'layers': [],
            'otherContract': {'declared': true},
          });
        }
        if (!o.uri.path.endsWith('/query')) {
          return _body({
            'id': 78,
            'name': 'roads',
            'fields': [
              {'name': 'GlobalID', 'type': 'esriFieldTypeGlobalID'}
            ],
            'uniqueIdField': {'name': 'OBJECTID', 'isSystemMaintained': true},
          });
        }
        final geo = o.uri.queryParameters['f'] == 'geojson';
        final rows = geo
            ? [
                {'OBJECTID': 1},
                {'OBJECTID': 3, 'GlobalID': 'C'},
                {'OBJECTID': 3, 'GlobalID': 'D'},
                {'OBJECTID': '4', 'GlobalID': 'E'},
              ]
            : [
                {'OBJECTID': 1, 'GlobalID': ' A '},
                {'OBJECTID': 2, 'GlobalID': 'B'},
              ];
        return _body({
          if (geo) 'type': 'FeatureCollection',
          'features': [
            for (final row in rows)
              if (geo)
                {
                  'type': 'Feature',
                  'properties': row,
                  'geometry': {'type': 'LineString', 'coordinates': []}
                }
              else
                {
                  'attributes': row,
                  'geometry': {'paths': []}
                }
          ],
        });
      });
      final result = await fetchLayer78IdentityEvidence(_dio(a));
      for (final (index, key) in [
        'serviceMetadata',
        'layerMetadata',
        'esriJsonSample',
        'geoJsonSample'
      ].indexed) {
        expect(
            (result[key] as Map)['requestUri'], a.requests[index].toString());
      }
      expect(
          ((result['serviceMetadata'] as Map)['response']
              as Map)['otherContract'],
          {'declared': true});
      final comparison = result['representationComparison'] as Map;
      expect(comparison['rowsWithNonIntegerObjectId'],
          {'esriJson': 0, 'geoJson': 1});
      final rows = comparison['objectIds'] as List;
      expect(rows.map((row) => row['objectId']), [1, 2, 3]);
      expect(rows.map((row) => row['unambiguousMatch']), [true, false, false]);
      expect(rows[0]['esriJsonRows'][0]['globalId'], ' A ');
      expect(rows[0]['geoJsonRows'][0]['globalIdPresent'], false);
      expect(rows[1]['geoJsonRows'], isEmpty);
      expect(rows[2]['geoJsonRows'], hasLength(2));
    });

    test('reports individual query errors without treating them as empty',
        () async {
      final a = _Adapter((o) {
        if (!o.uri.path.endsWith('/query')) return _body({});
        if (o.uri.queryParameters['f'] == 'geojson') {
          return _body({
            'error': {'message': 'format unsupported'}
          });
        }
        return _body({
          'features': [1]
        });
      });
      final result = await fetchLayer78IdentityEvidence(_dio(a));
      expect(result['allRequestsSuccessful'], isFalse);
      expect((result['geoJsonSample'] as Map)['error'],
          contains('format unsupported'));
      expect(
          ((result['geoJsonSample'] as Map)['query'] as Map)['f'], 'geojson');
      expect((result['layerMetadata'] as Map)['status'], 'failed');
      expect((result['esriJsonSample'] as Map)['error'],
          contains('no attributes'));
      for (final (index, key) in [
        'serviceMetadata',
        'layerMetadata',
        'esriJsonSample',
        'geoJsonSample'
      ].indexed) {
        expect(
            (result[key] as Map)['requestUri'], a.requests[index].toString());
        expect((result[key] as Map)['query'], isNotEmpty);
      }
      expect(result.containsKey('representationComparison'), isFalse);
      final summary = buildSummary(
          layers: {}, failures: {}, sampleLimit: 0, generatedAt: 't');
      summary['identityOnly'] = true;
      summary['layer78IdentityEvidence'] = result;
      expect(renderReport(summary), contains('Identity-only run: INCOMPLETE'));
      expect(renderReport(summary), contains('format unsupported'));
    });

    test('rejects malformed metadata and missing sampled geometry', () async {
      final a = _Adapter((o) => o.uri.path.endsWith('/query')
          ? _body({
              if (o.uri.queryParameters['f'] == 'geojson')
                'type': 'FeatureCollection',
              'features': [
                o.uri.queryParameters['f'] == 'geojson'
                    ? {
                        'type': 'Feature',
                        'properties': {'OBJECTID': 1}
                      }
                    : {
                        'attributes': {'OBJECTID': 1}
                      }
              ]
            })
          : _body({}));
      final result = await fetchLayer78IdentityEvidence(_dio(a));
      for (final key in ['serviceMetadata', 'layerMetadata']) {
        expect((result[key] as Map)['status'], 'failed');
      }
      for (final key in ['esriJsonSample', 'geoJsonSample']) {
        expect((result[key] as Map)['error'], contains('malformed geometry'));
      }
      expect(result['allRequestsSuccessful'], isFalse);
    });

    test('rejects a GeoJSON sample that is not made of Features', () async {
      final a = _Adapter((o) {
        if (o.uri.path.endsWith('/MapServer')) return _body({'layers': []});
        if (!o.uri.path.endsWith('/query')) {
          return _body({'id': 78, 'name': 'roads', 'fields': []});
        }
        final geo = o.uri.queryParameters['f'] == 'geojson';
        return _body({
          if (geo) 'type': 'FeatureCollection',
          'features': [
            if (geo)
              {
                'properties': {'OBJECTID': 1},
                'geometry': {'type': 'LineString', 'coordinates': []}
              }
            else
              {
                'attributes': {'OBJECTID': 1},
                'geometry': {'paths': []}
              }
          ],
        });
      });
      final result = await fetchLayer78IdentityEvidence(_dio(a));
      expect((result['geoJsonSample'] as Map)['status'], 'failed');
      expect(result['allRequestsSuccessful'], isFalse);
    });
  });

  group('intervalsOverlap', () {
    test('overlapping, disjoint and touching ranges', () {
      expect(
          intervalsOverlap(const Interval(0, 5), const Interval(4, 9)), isTrue);
      expect(intervalsOverlap(const Interval(0, 5), const Interval(6, 9)),
          isFalse);
      expect(intervalsOverlap(const Interval(0, 5), const Interval(5, 9)),
          isFalse);
    });

    test('zero-length point inside is overlap', () {
      expect(
          intervalsOverlap(const Interval(3, 3), const Interval(0, 5)), isTrue);
      expect(intervalsOverlap(const Interval(7, 7), const Interval(0, 5)),
          isFalse);
    });

    test('reversed or null ranges are rejected', () {
      expect(Interval.tryCreate(5, 1), isNull);
      expect(Interval.tryCreate(null, 1), isNull);
      expect(Interval.tryCreate('1.5', '2'), isNotNull);
    });
  });

  group('matchBridge', () {
    final segs = [
      _seg(0, route: 'R1', td0: 0, td1: 5, slk0: 0, slk1: 5),
      _seg(1, route: 'R1', td0: 5, td1: 10, slk0: 5, slk1: 10),
      _seg(2, route: 'R2', td0: 0, td1: 10),
    ];

    test('route id plus true distance confirms one segment', () {
      final r = matchBridge({
        'ROUTE_NE_ID': 'R1',
        'ROAD': 'H001',
        'START_TRUE_DIST': 7,
        'START_SLK': 7
      }, segs);
      expect(r.status, MatchStatus.confirmed);
      expect(r.candidates, [1]);
      expect(r.roadAgrees, isTrue);
      expect(r.slkAgrees, isTrue);
    });

    test('boundary position matching two segments is ambiguous', () {
      final r = matchBridge({'ROUTE_NE_ID': 'R1', 'START_TRUE_DIST': 5}, segs);
      expect(r.status, MatchStatus.ambiguous);
      expect(r.candidates, [0, 1]);
    });

    test('route id without position over multiple segments is ambiguous', () {
      expect(matchBridge({'ROUTE_NE_ID': 'R1'}, segs).status,
          MatchStatus.ambiguous);
    });

    test('unknown route id is unmatched', () {
      expect(
          matchBridge({'ROUTE_NE_ID': 'X', 'START_TRUE_DIST': 1}, segs).status,
          MatchStatus.unmatched);
    });

    test('route matched but position outside range is unmatched', () {
      final r = matchBridge({'ROUTE_NE_ID': 'R2', 'START_TRUE_DIST': 50}, segs);
      expect(r.status, MatchStatus.unmatched);
      expect(r.basis, contains('PositionOutsideRange'));
    });

    test('null join fields are unmatched, not forced', () {
      final r = matchBridge({'ROUTE_NE_ID': ' ', 'ROAD': null}, segs);
      expect(r.status, MatchStatus.unmatched);
      expect(r.basis, 'missingJoinFields');
    });

    test('ROAD disagreement is reported', () {
      final r = matchBridge(
          {'ROUTE_NE_ID': 'R2', 'ROAD': 'H999', 'START_TRUE_DIST': 3}, segs);
      expect(r.status, MatchStatus.confirmed);
      expect(r.roadAgrees, isFalse);
    });

    test('segments with reversed ranges never match by position', () {
      final bad = [_seg(0, route: 'R1', td0: 9, td1: 1)];
      expect(
          matchBridge({'ROUTE_NE_ID': 'R1', 'START_TRUE_DIST': 5}, bad).status,
          MatchStatus.unmatched);
    });
  });

  group('matchConditionRecord', () {
    final segs = [
      _seg(0, td0: 0, td1: 5, slk0: 0, slk1: 5),
      _seg(1, td0: 5, td1: 10, slk0: 5, slk1: 10),
      _seg(2, road: 'H002', td0: 0, td1: 10),
    ];

    test('single overlap is confirmed', () {
      final m = matchConditionRecord({
        'ROAD': 'H001',
        'START_TRUE_DIST': 1,
        'END_TRUE_DIST': 4,
        'START_SLK': 1,
        'END_SLK': 4
      }, segs);
      expect(m.result.status, MatchStatus.confirmed);
      expect(m.evidenceDisagrees, isFalse);
    });

    test('spanning record is ambiguous', () {
      final m = matchConditionRecord(
          {'ROAD': 'H001', 'START_TRUE_DIST': 1, 'END_TRUE_DIST': 9}, segs);
      expect(m.result.status, MatchStatus.ambiguous);
      expect(m.result.candidates, [0, 1]);
    });

    test('unknown road, null road and reversed range are unmatched', () {
      expect(
          matchConditionRecord(
                  {'ROAD': 'ZZ', 'START_TRUE_DIST': 1, 'END_TRUE_DIST': 2},
                  segs)
              .result
              .status,
          MatchStatus.unmatched);
      expect(matchConditionRecord({'ROAD': null}, segs).result.basis,
          'missingRoad');
      final rev = matchConditionRecord(
          {'ROAD': 'H001', 'START_TRUE_DIST': 9, 'END_TRUE_DIST': 1}, segs);
      expect(rev.result.status, MatchStatus.unmatched);
    });

    test('true-distance and SLK disagreement is flagged', () {
      final m = matchConditionRecord({
        'ROAD': 'H001',
        'START_TRUE_DIST': 1,
        'END_TRUE_DIST': 4,
        'START_SLK': 6,
        'END_SLK': 9
      }, segs);
      expect(m.result.candidates, [0]);
      expect(m.slkCandidates, [1]);
      expect(m.evidenceDisagrees, isTrue);
    });

    test('segments missing either range are excluded from evidence comparisons',
        () {
      final m = matchConditionRecord(
        {
          'ROAD': 'H001',
          'START_TRUE_DIST': 1,
          'END_TRUE_DIST': 4,
          'START_SLK': 1,
          'END_SLK': 4
        },
        [_seg(0, td0: 0, td1: 5)],
      );
      expect(m.result.candidates, [0]);
      expect(m.slkCandidates, isEmpty);
      expect(m.evidenceDisagrees, isFalse);
    });
  });

  group('stats', () {
    test('range stats and duplicates ignore nulls', () {
      final rows = [
        {'S': 1, 'E': 2, 'G': 'a'},
        {'S': 3, 'E': 3, 'G': 'A'},
        {'S': 5, 'E': 1, 'G': null},
        {'S': null, 'E': 1, 'G': ''},
      ];
      final r = rangeStats(rows, 'S', 'E');
      expect([r.valid, r.zeroLength, r.reversed, r.missing], [2, 1, 1, 1]);
      final d = duplicateStat(rows, 'G');
      expect([d.distinctValuesDuplicated, d.recordsInDuplicateGroups], [1, 2]);
      expect(fieldStats(rows, ['G'])['G']!.populated, 2);
    });

    test('value counts preserve distinct long values with shared prefixes', () {
      final prefix = 'x' * 81;
      final first = '${prefix}a';
      final second = '${prefix}b';
      expect(
          valueCounts([
            {'V': first},
            {'V': second}
          ], 'V'),
          {first: 1, second: 1});
    });

    test('MAX_NETWORK evidence never reports an established rule', () {
      final e = MaxNetworkEvidence(2)
        ..add({
          'ROAD': 'H001',
          'START_TRUE_DIST': 0,
          'END_TRUE_DIST': 4
        }, [
          Segment.fromAttrs(0, {
            'ROAD': 'H001',
            'START_TRUE_DIST': 0,
            'END_TRUE_DIST': 5,
            'MAX_NETWORK': 3
          })
        ]);
      expect(e.verdict, startsWith('insufficient'));
      final c = MaxNetworkEvidence(2)
        ..add({
          'ROAD': 'H001',
          'START_TRUE_DIST': 0,
          'END_TRUE_DIST': 4
        }, [
          Segment.fromAttrs(0, {
            'ROAD': 'H001',
            'START_TRUE_DIST': 0,
            'END_TRUE_DIST': 5,
            'MAX_NETWORK': 1
          })
        ]);
      expect(c.verdict, startsWith('contradicts'));
    });
  });

  group('fetchAllAttributes', () {
    test('paginates with resultOffset until transfer limit clears', () async {
      final a = _Adapter((o) {
        if (!o.uri.path.endsWith('/query')) {
          return _body({'name': 'L', 'maxRecordCount': 2});
        }
        final off = int.parse(o.uri.queryParameters['resultOffset']!);
        final feats = [
          for (var i = off; i < (off + 2).clamp(0, 5); i++) _feat(i)
        ];
        return _body({
          'features': feats,
          if (off + 2 < 5) 'exceededTransferLimit': true
        });
      });
      final d = await fetchAllAttributes(_dio(a), 7, delay: Duration.zero);
      expect(d.rows.length, 5);
      expect(d.complete, isTrue);
      expect(d.pages, 3);
      final q = a.requests
          .where((u) => u.path.endsWith('/query'))
          .first
          .queryParameters;
      expect(q['where'], '1=1');
      expect(q['outFields'], '*');
      expect(q['returnGeometry'], 'false');
      expect(q['resultRecordCount'], '2');
      expect(a.requests.first.toString(), startsWith(investigationBaseUrl));
    });

    test('successful empty result is valid and complete', () async {
      final a = _Adapter((o) => o.uri.path.endsWith('/query')
          ? _body({'features': []})
          : _body({'name': 'L'}));
      final d = await fetchAllAttributes(_dio(a), 7, delay: Duration.zero);
      expect(d.rows, isEmpty);
      expect(d.complete, isTrue);
    });

    test('empty page with exceeded transfer limit is incomplete', () async {
      final a = _Adapter((o) => o.uri.path.endsWith('/query')
          ? _body({'features': [], 'exceededTransferLimit': true})
          : _body({'name': 'L'}));
      final d = await fetchAllAttributes(_dio(a), 7, delay: Duration.zero);
      expect(d.rows, isEmpty);
      expect(d.complete, isFalse);
      expect(d.incompleteReason, isNotNull);
    });

    test('successful empty page with false transfer-limit flag is complete',
        () async {
      final a = _Adapter((o) => o.uri.path.endsWith('/query')
          ? _body({'features': [], 'exceededTransferLimit': false})
          : _body({'name': 'L'}));
      final d = await fetchAllAttributes(_dio(a), 7, delay: Duration.zero);
      expect(d.rows, isEmpty);
      expect(d.complete, isTrue);
    });

    test('hitting maxPages marks result incomplete', () async {
      final a = _Adapter((o) => o.uri.path.endsWith('/query')
          ? _body({
              'features': [_feat(1)],
              'exceededTransferLimit': true
            })
          : _body({'name': 'L'}));
      final d = await fetchAllAttributes(_dio(a), 7,
          maxPages: 2, delay: Duration.zero);
      expect(d.complete, isFalse);
      expect(d.incompleteReason, isNotNull);
    });

    test('malformed, ArcGIS error and HTTP failures throw', () async {
      Future<void> expectFails(ResponseBody Function(RequestOptions) h) =>
          expectLater(
              fetchAllAttributes(_dio(_Adapter(h)), 7, delay: Duration.zero),
              throwsA(isA<ProbeException>()));

      await expectFails((o) => _body('not json'));
      await expectFails((o) => _body({
            'error': {'code': 400, 'message': 'bad'}
          }));
      await expectFails((o) => o.uri.path.endsWith('/query')
          ? _body({'nofeatures': 1})
          : _body({'name': 'L'}));
      await expectFails((o) => o.uri.path.endsWith('/query')
          ? _body({
              'features': [1]
            })
          : _body({'name': 'L'}));
      await expectFails((o) => _body({}, 500));
    });
  });

  group('buildSummary', () {
    test('failed layer yields no stats and marks run unsuccessful', () {
      final s = buildSummary(
          layers: {}, failures: {78: 'boom'}, sampleLimit: 2, generatedAt: 't');
      expect(s['allLayersCompleteAndSuccessful'], isFalse);
      expect(s['layer78'], isNull);
      expect((s['failedLayers'] as Map)['78'], 'boom');
    });

    test('truncates long sample text', () {
      final m = sample({'CONDITION': 'x' * 500}, ['CONDITION']);
      expect((m['CONDITION'] as String).length, lessThan(200));
    });

    test('long MAX_NETWORK values remain distinct summary keys', () {
      final prefix = 'x' * 81;
      final first = '${prefix}a';
      final second = '${prefix}b';
      final summary = buildSummary(
        layers: {
          78: LayerData(
            78,
            {'name': 'Core', 'fields': []},
            [
              {'MAX_NETWORK': first},
              {'MAX_NETWORK': second},
            ],
            true,
            1,
            null,
          ),
        },
        failures: {},
        sampleLimit: 2,
        generatedAt: 't',
      );
      final layer = summary['layer78'] as Map;
      expect((layer['maxNetworkValues'] as Map).keys.toSet(), {first, second});
      expect(
          (layer['maxNetworkExamples'] as Map).keys.toSet(), {first, second});
    });
  });
}
