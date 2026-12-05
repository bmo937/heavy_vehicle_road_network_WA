import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_segment.dart';

import '../../tool/main_roads_topology_probe/endpoint_segment_proximity.dart';
import '../../tool/main_roads_topology_probe/geo.dart';

MainRoadsNetworkSegment _feature(
  String id,
  List<List<List<double>>> parts,
) =>
    MainRoadsNetworkSegment(
      globalId: id,
      objectId: null,
      road: 'R',
      roadName: null,
      routeNeId: 1,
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
            for (final point in part)
              SourceCoordinate(
                longitude: 115 + point[0],
                latitude: -32 + point[1],
              ),
          ],
      ],
    );

String _bucketAt(double metres) {
  final latitudeOffset = metres / metresPerDegreeLatitude;
  final result = analyzeEndpointSegmentProximity([
    _feature('source', [
      [
        [0, latitudeOffset],
        [0, 0.001]
      ],
    ]),
    _feature('target', [
      [
        [-0.001, 0],
        [0.001, 0]
      ],
    ]),
  ]);
  return result.details.firstWhere(
    (detail) =>
        detail['sourceGlobalId'] == 'source' &&
        detail['sourceEndpoint'] == 'start',
  )['distanceBucket'] as String;
}

void main() {
  test('locks exact distance-bucket boundaries', () {
    const epsilon = 0.000001;
    final boundaries = <double, (String, String)>{
      0.1: ('>0 to 0.1 m', '>0.1 to 0.5 m'),
      0.5: ('>0.1 to 0.5 m', '>0.5 to 1 m'),
      1: ('>0.5 to 1 m', '>1 to 2 m'),
      2: ('>1 to 2 m', '>2 to 5 m'),
      5: ('>2 to 5 m', '>5 to 10 m'),
    };

    for (final entry in boundaries.entries) {
      expect(_bucketAt(entry.key - epsilon), entry.value.$1);
      expect(bucketForDistance(entry.key, exact: false).label, entry.value.$1);
      expect(_bucketAt(entry.key + epsilon), entry.value.$2);
    }
    expect(_bucketAt(10 - epsilon), '>5 to 10 m');
    expect(bucketForDistance(10, exact: false).label, '>5 to 10 m');
    expect(bucketForDistance(10 + epsilon, exact: false).label, '>10 m');
  });

  test('classifies a target endpoint separately from segment interior', () {
    final result = analyzeEndpointSegmentProximity([
      _feature('source', [
        [
          [0.00001, 0],
          [0, 0.001]
        ],
      ]),
      _feature('target', [
        [
          [0, 0],
          [-0.001, 0]
        ],
      ]),
    ]);

    final detail = result.details.firstWhere(
      (candidate) => candidate['sourceGlobalId'] == 'source',
    );
    expect(detail['targetLocation'], 'segmentStart');
  });
}
