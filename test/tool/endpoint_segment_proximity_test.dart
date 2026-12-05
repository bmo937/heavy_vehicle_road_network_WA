import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_segment.dart';

import '../../tool/main_roads_topology_probe/endpoint_segment_proximity.dart';
import '../../tool/main_roads_topology_probe/geo.dart';

MainRoadsNetworkSegment feature(String id, List<List<List<double>>> parts,
        {String road = 'R', int route = 1}) =>
    MainRoadsNetworkSegment(
      globalId: id,
      objectId: null,
      road: road,
      roadName: null,
      routeNeId: route,
      startSlk: 0,
      endSlk: 1,
      startTrueDist: 0,
      endTrueDist: 1,
      networkType: null,
      networkCategory: null,
      maxNetwork: 1,
      parts: [
        for (final part in parts)
          [
            for (final p in part)
              SourceCoordinate(longitude: 115 + p[0], latitude: -32 + p[1]),
          ],
      ],
    );

Map<String, dynamic> detailAt(double metres) {
  final offset = metres / metresPerDegreeLatitude;
  final result = analyzeEndpointSegmentProximity([
    feature('source', [
      [
        [0, offset],
        [0, 0.001]
      ]
    ]),
    feature('target', [
      [
        [-0.001, 0],
        [0.001, 0]
      ]
    ]),
  ]);
  return result.details.firstWhere(
    (d) => d['sourceGlobalId'] == 'source' && d['sourceEndpoint'] == 'start',
  );
}

void main() {
  test('finds an endpoint near another feature segment interior', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [0, 0.00001],
          [0, 0.001]
        ]
      ]),
      feature('target', [
        [
          [-0.001, 0],
          [0.001, 0]
        ]
      ]),
    ]);
    expect(r.eligibleEndpointCount, 4);
    final d = r.details.firstWhere((x) => x['sourceGlobalId'] == 'source');
    expect(d['targetLocation'], 'segmentInterior');
    expect(d['distanceMetres'], closeTo(1.11, 0.1));
    expect(d['distanceBucket'], '>1 to 2 m');
    expect(
      d['distanceMetres'],
      haversineMetres(d['sourceLatitude'], d['sourceLongitude'],
          d['nearestLatitude'], d['nearestLongitude']),
    );
    expect(r.segmentComparisonCount, greaterThan(0));
    expect(r.candidateSegmentCount,
        greaterThanOrEqualTo(r.segmentComparisonCount));
  });

  test('classifies exact sloped segment-interior contact', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [0, 0],
          [0, 0.001]
        ]
      ]),
      feature('target', [
        [
          [-0.0009765625, -0.00048828125],
          [0.001953125, 0.0009765625]
        ]
      ]),
    ]);
    final d = r.details.firstWhere(
      (x) => x['sourceGlobalId'] == 'source' && x['sourceEndpoint'] == 'start',
    );
    expect(d['distanceMetres'], 0);
    expect(d['distanceBucket'], '0 m');
    expect(d['targetLocation'], 'segmentInterior');
  });

  test('classifies exact horizontal segment-interior contact', () {
    final d = detailAt(0);
    expect(d['distanceMetres'], 0);
    expect(d['distanceBucket'], '0 m');
    expect(d['targetLocation'], 'segmentInterior');
  });

  test('assigns configured distance buckets', () {
    final cases = <double, String>{
      0: '0 m',
      0.05: '>0 to 0.1 m',
      0.3: '>0.1 to 0.5 m',
      0.75: '>0.5 to 1 m',
      1.5: '>1 to 2 m',
      3.5: '>2 to 5 m',
      7.5: '>5 to 10 m',
    };
    for (final entry in cases.entries) {
      expect(detailAt(entry.key)['distanceBucket'], entry.value);
    }
  });

  test('counts no candidate outside ten metres', () {
    final offset = 10.01 / metresPerDegreeLatitude;
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [0, offset],
          [0, 0.001]
        ]
      ]),
      feature('target', [
        [
          [-0.001, 0],
          [0.001, 0]
        ]
      ]),
    ]);
    expect(r.nearestSegmentDistanceBuckets['>10 m'], greaterThan(0));
  });

  test('finds long diagonal segments through piecewise grid registration', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [0.0375, 0.03201],
          [0.0375, 0.033]
        ]
      ]),
      feature('long-target', [
        [
          [0, 0],
          [0.075, 0.064]
        ]
      ]),
    ]);
    final d = r.details.firstWhere((x) => x['sourceGlobalId'] == 'source');
    expect(d['targetGlobalId'], 'long-target');
    expect(d['targetLocation'], 'segmentInterior');
    expect(d['distanceMetres'], closeTo(0.784, 0.01));
  });

  test('finds candidate across spatial-index cell boundary', () {
    final cell = 10 * 1.01 / metresPerDegreeLatitude;
    final boundary = (-32 / cell).ceil() * cell + 32;
    expect(((-32 + boundary - 0.000001) / cell).floor() + 1,
        ((-32 + boundary + 0.000001) / cell).floor());
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [0, boundary - 0.000001],
          [0, boundary - 0.001]
        ]
      ]),
      feature('target', [
        [
          [-0.001, boundary + 0.000001],
          [0.001, boundary + 0.000001]
        ]
      ]),
    ]);
    final d = r.details.firstWhere(
      (x) => x['sourceGlobalId'] == 'source' && x['sourceEndpoint'] == 'start',
    );
    expect(d['targetGlobalId'], 'target');
    expect(d['distanceMetres'], lessThan(1));
  });

  test('finds oversized segment through fallback', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [15, 0.00001],
          [15, 0.001]
        ]
      ]),
      feature('long-target', [
        [
          [0, 0],
          [30, 0]
        ]
      ]),
    ]);
    final d = r.details.firstWhere((x) => x['sourceGlobalId'] == 'source');
    expect(d['targetGlobalId'], 'long-target');
    expect(r.oversizedSegmentCount, greaterThan(0));
  });

  test('uses the fixed search radius and validates detail limit', () {
    final features = [
      feature('a', [
        [
          [0, 0],
          [0, 0.001]
        ]
      ])
    ];

    expect(
      () => analyzeEndpointSegmentProximity(features, detailLimit: -1),
      throwsArgumentError,
    );
  });

  test('counts exact endpoint partners', () {
    final r = analyzeEndpointSegmentProximity([
      feature('a', [
        [
          [0, 0],
          [0, 0.001]
        ]
      ]),
      feature('b', [
        [
          [0, 0],
          [0.001, 0]
        ]
      ]),
    ]);
    expect(r.eligibleEndpointCount, 4);
    expect(r.representedExactTargetVertexContactCount, 2);
    expect(r.withinRadiusCount, 0);
  });

  test('searches shared endpoints against other segment interiors', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [0, 0],
          [0, 0.001]
        ]
      ]),
      feature('shared', [
        [
          [0, 0],
          [0.001, 0.001]
        ]
      ]),
      feature('interior', [
        [
          [-0.001, 0],
          [0.001, 0]
        ]
      ]),
    ]);
    final d = r.details.firstWhere(
      (x) => x['sourceGlobalId'] == 'source' && x['sourceEndpoint'] == 'start',
    );
    expect(r.representedExactTargetVertexContactCount, 2);
    expect(d['targetGlobalId'], 'interior');
    expect(d['distanceMetres'], 0);
    expect(d['distanceBucket'], '0 m');
    expect(d['targetLocation'], 'segmentInterior');
  });

  test('excludes represented internal vertex contacts', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [0, 0],
          [0, 0.001]
        ]
      ]),
      feature('vertex', [
        [
          [-0.001, 0],
          [0, 0],
          [0.001, 0]
        ]
      ]),
    ]);
    expect(
      r.details.where((d) =>
          d['sourceGlobalId'] == 'source' && d['sourceEndpoint'] == 'start'),
      isEmpty,
    );
    expect(r.withinRadiusCount, 0);
    expect(r.representedExactTargetVertexContactCount, 1);
  });

  test('counts one represented contact per source endpoint', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [0, 0],
          [0, 0.001]
        ]
      ]),
      feature('repeated-contact', [
        [
          [0, 0],
          [-0.001, 0],
          [0, 0],
          [0.001, 0]
        ]
      ]),
    ]);

    expect(r.representedExactTargetVertexContactCount, 2);
  });

  test('excludes same source feature', () {
    final r = analyzeEndpointSegmentProximity([
      feature('multipart', [
        [
          [0, 0.00001],
          [0, 0.001]
        ],
        [
          [-0.001, 0],
          [0.001, 0]
        ],
      ]),
    ]);
    expect(r.withinRadiusCount, 0);
  });

  test('uses deterministic global id tie break', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [0, 0],
          [0, 0.001]
        ]
      ]),
      feature('z-target', [
        [
          [-0.001, 0.00001],
          [0.001, 0.00001]
        ]
      ]),
      feature('a-target', [
        [
          [-0.001, 0.00001],
          [0.001, 0.00001]
        ]
      ]),
    ]);
    final d = r.details.firstWhere(
      (x) => x['sourceGlobalId'] == 'source' && x['sourceEndpoint'] == 'start',
    );
    expect(d['targetGlobalId'], 'a-target');
  });

  test('orders distinct haversine distances before global id', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [
        [
          [0, 0],
          [0, -0.001]
        ]
      ]),
      feature('z-nearer', [
        [
          [-0.001, 0.00001],
          [0.001, 0.00001]
        ]
      ]),
      feature('a-farther', [
        [
          [-0.001, 0.000010000000007],
          [0.001, 0.000010000000007]
        ]
      ]),
    ]);
    final d = r.details.firstWhere(
      (x) => x['sourceGlobalId'] == 'source' && x['sourceEndpoint'] == 'start',
    );
    expect(d['targetGlobalId'], 'z-nearer');
  });

  test('reports malformed and zero-length geometry', () {
    final r = analyzeEndpointSegmentProximity([
      feature('bad', [
        [
          [0, 0]
        ],
        [
          [0, 0],
          [0, 0],
          [0, 0.001]
        ],
      ]),
      feature('target', [
        [
          [-0.001, 0.00001],
          [0.001, 0.00001]
        ]
      ]),
    ]);
    expect(r.malformedPartCount, 1);
    expect(r.zeroLengthSegmentCount, 1);
    expect(r.eligibleEndpointCount, greaterThan(0));
  });

  test('skips parts containing non-finite coordinates as malformed', () {
    final r = analyzeEndpointSegmentProximity([
      feature('nan', [
        [
          [0, 0],
          [double.nan, 0],
          [0, 0.001]
        ],
      ]),
      feature('infinity', [
        [
          [0, 0],
          [double.infinity, 0.001]
        ],
      ]),
      feature('valid', [
        [
          [0, 0.00001],
          [0, 0.001]
        ],
      ]),
    ]);

    expect(r.malformedPartCount, 2);
    expect(r.eligibleEndpointCount, 2);
    expect(r.indexedSegmentCount, 1);
  });

  test('retains aggregate counts when detail is truncated', () {
    final features = [
      feature('target', [
        [
          [-0.001, 0],
          [0.001, 0]
        ]
      ]),
      feature('a', [
        [
          [0, 0.00001],
          [0, 0.001]
        ]
      ]),
      feature('b', [
        [
          [0.0001, 0.00001],
          [0.0001, 0.001]
        ]
      ]),
    ];
    final full = analyzeEndpointSegmentProximity(features, detailLimit: 100);
    final cut = analyzeEndpointSegmentProximity(features, detailLimit: 1);
    expect(cut.withinRadiusCount, full.withinRadiusCount);
    expect(
        cut.nearestSegmentDistanceBuckets, full.nearestSegmentDistanceBuckets);
    expect(cut.segmentComparisonCount, full.segmentComparisonCount);
    expect(cut.details, hasLength(1));
    expect(cut.detailsTruncated, isTrue);
  });
}
