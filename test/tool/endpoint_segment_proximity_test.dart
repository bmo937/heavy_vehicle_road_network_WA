import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_segment.dart';

import '../../tool/main_roads_topology_probe/endpoint_segment_proximity.dart';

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

void main() {
  test('finds an endpoint near another feature segment interior', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [[[0, 0.00001], [0, 0.001]]]),
      feature('target', [[[-0.001, 0], [0.001, 0]]]),
    ]);
    expect(r.eligibleEndpointCount, 4);
    final d = r.details.firstWhere((x) => x['sourceGlobalId'] == 'source');
    expect(d['targetLocation'], 'segmentInterior');
    expect(d['distanceMetres'], closeTo(1.11, 0.1));
    expect(d['distanceBucket'], '>1 to 2 m');
    expect(r.segmentComparisonCount, greaterThan(0));
    expect(r.candidateSegmentCount, greaterThanOrEqualTo(r.segmentComparisonCount));
  });

  test('finds long diagonal segments through piecewise grid registration', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [[[0.0375, 0.03201], [0.0375, 0.033]]]),
      feature('long-target', [[[0, 0], [0.075, 0.064]]]),
    ]);
    final d = r.details.firstWhere((x) => x['sourceGlobalId'] == 'source');
    expect(d['targetGlobalId'], 'long-target');
    expect(d['targetLocation'], 'segmentInterior');
    expect(d['distanceMetres'], closeTo(0.784, 0.01));
  });

  test('finds an oversized segment interior through the fallback', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [[[15, 0.00001], [15, 0.001]]]),
      feature('long-target', [[[0, 0], [30, 0]]]),
    ]);
    final d = r.details.firstWhere((x) => x['sourceGlobalId'] == 'source');
    expect(d['targetGlobalId'], 'long-target');
    expect(d['targetLocation'], 'segmentInterior');
    expect(d['distanceMetres'], closeTo(1.11, 0.1));
    expect(r.oversizedSegmentCount, greaterThan(0));
  });

  test('requires valid radius and detail limit', () {
    final features = [feature('a', [[[0, 0], [0, 0.001]]])];
    for (final radius in [2.0, 9.99, double.nan, double.infinity]) {
      expect(
        () => analyzeEndpointSegmentProximity(features, radiusMetres: radius),
        throwsArgumentError,
      );
    }
    expect(
      () => analyzeEndpointSegmentProximity(features, detailLimit: -1),
      throwsArgumentError,
    );
  });

  test('counts exact endpoint partners excluded from eligible population', () {
    final r = analyzeEndpointSegmentProximity([
      feature('a', [[[0, 0], [0, 0.001]]]),
      feature('b', [[[0, 0], [0.001, 0]]]),
    ]);
    expect(r.eligibleEndpointCount, 2);
    expect(r.exactSharedEndpointCount, 2);
  });

  test('excludes other parts of the same source feature', () {
    final r = analyzeEndpointSegmentProximity([
      feature('multipart', [
        [[0, 0.00001], [0, 0.001]],
        [[-0.001, 0], [0.001, 0]],
      ]),
    ]);
    expect(r.withinRadiusCount, 0);
  });

  test('classifies a target endpoint separately from segment interior', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [[[0.00001, 0], [0, 0.001]]]),
      feature('target', [[[0, 0], [-0.001, 0]]]),
    ]);
    final d = r.details.firstWhere((x) => x['sourceGlobalId'] == 'source');
    expect(d['targetLocation'], 'segmentStart');
  });

  test('uses deterministic global id tie break for equal distances', () {
    final r = analyzeEndpointSegmentProximity([
      feature('source', [[[0, 0], [0, 0.001]]]),
      feature('z-target', [[[-0.001, 0.00001], [0.001, 0.00001]]]),
      feature('a-target', [[[-0.001, -0.00001], [0.001, -0.00001]]]),
    ]);
    final d = r.details.firstWhere(
      (x) => x['sourceGlobalId'] == 'source' && x['sourceEndpoint'] == 'start',
    );
    expect(d['targetGlobalId'], 'a-target');
  });

  test('reports malformed parts and zero length segments without aborting', () {
    final r = analyzeEndpointSegmentProximity([
      feature('bad', [
        [[0, 0]],
        [[0, 0], [0, 0], [0, 0.001]],
      ]),
      feature('target', [[[-0.001, 0.00001], [0.001, 0.00001]]]),
    ]);
    expect(r.malformedPartCount, 1);
    expect(r.zeroLengthSegmentCount, 1);
    expect(r.eligibleEndpointCount, greaterThan(0));
  });

  test('retains aggregate counts when detail is truncated', () {
    final features = [
      feature('target', [[[-0.001, 0], [0.001, 0]]]),
      feature('a', [[[0, 0.00001], [0, 0.001]]]),
      feature('b', [[[0.0001, 0.00001], [0.0001, 0.001]]]),
    ];
    final full = analyzeEndpointSegmentProximity(features, detailLimit: 100);
    final cut = analyzeEndpointSegmentProximity(features, detailLimit: 1);
    expect(cut.withinRadiusCount, full.withinRadiusCount);
    expect(cut.nearestSegmentDistanceBuckets, full.nearestSegmentDistanceBuckets);
    expect(cut.segmentComparisonCount, full.segmentComparisonCount);
    expect(cut.detailsTruncated, isTrue);
  });
}
