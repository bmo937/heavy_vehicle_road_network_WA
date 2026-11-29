import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/geo_math.dart';
import 'package:roads_map/features/navigation/application/routing/road_position_snapper.dart';
import 'package:roads_map/features/navigation/application/routing/road_spatial_index.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';

import 'routing_test_support.dart';

SnapAttempt snap(
  RoadGraph graph,
  double lonSteps,
  double latOffset, {
  double max = 500,
}) {
  return RoadPositionSnapper(RoadSpatialIndex(graph))
      .snap(east(lonSteps, latOffset), maxDistanceMetres: max);
}

void main() {
  test('long small-cell diagonal visits only linearly many cells', () {
    final f = GraphFixture()
      ..node('A', coord(-31.9, 115.8))
      ..node('B', coord(-31.7, 116.1));
    f.road('diagonal', 'A', 'B', twoWay: false);
    final index = RoadSpatialIndex(f.build(), cellSizeDegrees: 0.00001);
    expect(index.rasterisedCellVisits, lessThan(9 * 50010));
    expect(index.cellCount, lessThanOrEqualTo(index.rasterisedCellVisits));
    for (final t in [0.0, 0.2, 0.5, 0.9, 1.0]) {
      expect(index.candidateEdges(coord(-31.9 + t * 0.2, 115.8 + t * 0.3), 1), [
        0,
      ]);
    }
    expect(index.candidateEdges(coord(-31.89, 116.09), 1), isEmpty);
  });

  test('grid traversal covers axis and corner touches in either direction', () {
    for (final endpoints in [
      (coord(-31.9, 115.8), coord(-31.9, 115.84)),
      (coord(-31.9, 115.8), coord(-31.86, 115.8)),
      (coord(-31.9, 115.8), coord(-31.86, 115.84)),
      (coord(-31.86, 115.8), coord(-31.9, 115.84)),
    ]) {
      final f = GraphFixture()
        ..node('A', endpoints.$1)
        ..node('B', endpoints.$2);
      f.road('forward', 'A', 'B', twoWay: false);
      f.road('reverse', 'B', 'A', twoWay: false);
      final index = RoadSpatialIndex(f.build());
      for (final t in [0.0, 0.25, 0.5, 0.75, 1.0]) {
        final point = coord(
          endpoints.$1.latitude +
              t * (endpoints.$2.latitude - endpoints.$1.latitude),
          endpoints.$1.longitude +
              t * (endpoints.$2.longitude - endpoints.$1.longitude),
        );
        expect(index.candidateEdges(point, 0), [0, 1]);
      }
    }
  });

  test('corner and boundary touches index adjacent cells', () {
    for (final endpoints in [
      (coord(0, 0), coord(0.02, 0.02)),
      (coord(0, 0.01), coord(0.02, 0.01)),
      (coord(0.01, 0), coord(0.01, 0.02)),
    ]) {
      final f = GraphFixture()
        ..node('A', endpoints.$1)
        ..node('B', endpoints.$2);
      f.road('forward', 'A', 'B', twoWay: false);
      f.road('reverse', 'B', 'A', twoWay: false);
      final index = RoadSpatialIndex(f.build());
      for (final delta in [-0.000001, 0.000001]) {
        expect(index.candidateEdges(coord(0.01 + delta, 0.01 - delta), 0), [
          0,
          1,
        ]);
      }
    }
  });

  test('snap ties are resolved relative to the true minimum', () {
    final f = GraphFixture();
    for (final item in [
      ('a', 10.0 + 1.5e-6),
      ('b', 10.0 + 0.75e-6),
      ('c', 10.0),
    ]) {
      final lat = item.$2 / metresPerDegree;
      f.node('${item.$1}1', coord(lat, -0.01));
      f.node('${item.$1}2', coord(lat, 0.01));
      f.road(item.$1, '${item.$1}1', '${item.$1}2', twoWay: false);
    }
    for (final graph in [f.build(), f.build(reverseInsertion: true)]) {
      final result = RoadPositionSnapper(RoadSpatialIndex(graph))
          .snap(coord(0, 0), maxDistanceMetres: 20);
      expect(result.position!.edge.id, 'b');
      expect(
        result.position!.snapDistanceMetres - result.nearestDistanceMetres!,
        lessThanOrEqualTo(RoadPositionSnapper.tieToleranceMetres),
      );
    }
  });

  test('small cells retain signed WA and WGS84 cell coordinates', () {
    for (final latitude in [-31.9, 89.9, -89.9]) {
      for (final longitude in [115.8, -179.9, 179.9]) {
        final f = GraphFixture()
          ..node('A', coord(latitude, longitude))
          ..node('B', coord(latitude, longitude + 0.00002));
        f.road('road', 'A', 'B', twoWay: false);
        final index = RoadSpatialIndex(f.build(), cellSizeDegrees: 0.00001);
        final point = coord(latitude, longitude + 0.00001);
        expect(index.candidateEdges(point, 1), [0]);
        expect(
          RoadPositionSnapper(index).snap(point, maxDistanceMetres: 1).position,
          isNotNull,
        );
      }
    }
  });

  test('wrapped query windows find nearby edges across the antimeridian', () {
    for (final (edgeLongitude, requestLongitude) in [
      (-179.999, 179.999),
      (179.999, -179.999),
    ]) {
      final f = GraphFixture()
        ..node('A', coord(0, edgeLongitude))
        ..node(
          'B',
          coord(
            0,
            edgeLongitude + (edgeLongitude < 0 ? 0.001 : -0.001),
          ),
        );
      f.road('wrapped', 'A', 'B', twoWay: false);
      for (final graph in [f.build(), f.build(reverseInsertion: true)]) {
        final index = RoadSpatialIndex(graph);
        final point = coord(0, requestLongitude);
        final candidates = index.candidateEdges(point, 500);
        expect(candidates, isNotEmpty);
        expect(candidates.toSet().length, candidates.length);
        final snap = RoadPositionSnapper(index).snap(
          point,
          maxDistanceMetres: 500,
        );
        expect(snap.position!.edge.id, 'wrapped');
        expect(
          snap.position!.snapDistanceMetres,
          closeTo(haversineMetres(point, coord(0, edgeLongitude)), 0.01),
        );
      }
    }
  });

  test('antimeridian candidates and snap ties are deterministic', () {
    final f = GraphFixture()
      ..node('ZA', coord(0, 179.998))
      ..node('ZB', coord(0, 179.999))
      ..node('AA', coord(0, -179.999))
      ..node('AB', coord(0, -179.998));
    f
      ..road('z-side', 'ZA', 'ZB', twoWay: false)
      ..road('a-side', 'AA', 'AB', twoWay: false);
    for (final graph in [f.build(), f.build(reverseInsertion: true)]) {
      final index = RoadSpatialIndex(graph);
      final candidates = index.candidateEdges(coord(0, 180), 500);
      expect(candidates.toSet().length, candidates.length);
      expect(
        RoadPositionSnapper(index)
            .snap(coord(0, 180), maxDistanceMetres: 500)
            .position!
            .edge
            .id,
        'a-side',
      );
    }
  });

  test('cell size must preserve distinct grid coordinates', () {
    expect(
      () => RoadSpatialIndex(lineGraph(), cellSizeDegrees: 1e-20),
      throwsArgumentError,
    );
  });

  test('near-pole candidates use a conservative longitude range', () {
    final f = GraphFixture()
      ..node('A', coord(89.999, 0.0099))
      ..node('B', coord(89.9989, 0.0099));
    f.road('polar', 'A', 'B', twoWay: false);
    final index = RoadSpatialIndex(f.build());
    final point = coord(89.999, 0.0001);
    expect(index.candidateEdges(point, 0.03), [0]);
    expect(
      RoadPositionSnapper(index).snap(point, maxDistanceMetres: 0.03).position,
      isNotNull,
    );
    expect(index.candidateEdges(point, double.maxFinite), [0]);
  });
  test('selects the nearest edge', () {
    final f = GraphFixture()
      ..node('A', east(0))
      ..node('B', east(1))
      ..node('C', east(0, 0.01))
      ..node('D', east(1, 0.01));
    f
      ..road('south', 'A', 'B', twoWay: false)
      ..road('north', 'C', 'D', twoWay: false);
    // 0.002 degrees (~220 m) north of the southern road.
    expect(snap(f.build(), 0.5, 0.002).position!.edge.id, 'south');
    expect(snap(f.build(), 0.5, 0.008).position!.edge.id, 'north');
  });

  test('snaps to the midpoint of a long edge, not the distant endpoint', () {
    final f = GraphFixture()
      ..node('A', east(0))
      ..node('B', east(100));
    f.road('long', 'A', 'B', twoWay: false);
    final position = snap(f.build(), 50, 0.001).position!;
    expect(position.edge.id, 'long');
    expect(position.snapDistanceMetres, closeTo(111.2, 0.5));
    expect(position.fractionAlongEdge, closeTo(0.5, 1e-4));
    expect(
      position.distanceAlongEdgeMetres,
      closeTo(position.edgeLengthMetres / 2, 1),
    );
  });

  test('rejects candidates beyond the maximum snap distance', () {
    final graph = lineGraph();
    // ~555 m north: inside the candidate cells, outside a 200 m limit.
    final attempt = snap(graph, 0.5, 0.005, max: 200);
    expect(attempt.position, isNull);
    expect(attempt.nearestDistanceMetres, closeTo(555.9, 1));
    // Nothing indexed anywhere near.
    final far = snap(graph, 5000, 0, max: 200);
    expect(far.position, isNull);
    expect(far.candidateCount, 0);
    expect(far.nearestDistanceMetres, isNull);
  });

  test(
    'breaks equal-distance ties by edge id regardless of insertion order',
    () {
      GraphFixture build() => GraphFixture()
        ..node('A', east(0, 0.001))
        ..node('B', east(1, 0.001))
        ..node('C', east(0, -0.001))
        ..node('D', east(1, -0.001));
      final one = build();
      one
        ..road('zeta', 'A', 'B', twoWay: false)
        ..road('alpha', 'C', 'D', twoWay: false);
      final two = build();
      two
        ..road('alpha', 'C', 'D', twoWay: false)
        ..road('zeta', 'A', 'B', twoWay: false);
      for (final graph in [
        one.build(),
        two.build(),
        one.build(reverseInsertion: true),
      ]) {
        expect(snap(graph, 0.5, 0).position!.edge.id, 'alpha');
      }
    },
  );

  test('reports the edge, segment and source provenance of the snap', () {
    final f = GraphFixture()
      ..node('A', east(0))
      ..node('B', east(2));
    f.road('bent', 'A', 'B', via: [east(1, 0.01)], twoWay: false);
    final position = snap(f.build(), 1.5, 0.006).position!;
    expect(position.segmentIndex, 1);
    expect(position.edge.mainRoadsSource!.provenance.globalId, 'bent');
    expect(position.requested, east(1.5, 0.006));
  });

  test('candidate lookup is local: a small fraction of a large graph', () {
    final f = GraphFixture();
    const size = 30;
    for (var x = 0; x < size; x++) {
      for (var y = 0; y < size; y++) {
        f.node('n$x-$y', east(x * 0.5, y * 0.005));
      }
    }
    for (var x = 0; x < size; x++) {
      for (var y = 0; y < size; y++) {
        if (x + 1 < size) f.road('h$x-$y', 'n$x-$y', 'n${x + 1}-$y');
        if (y + 1 < size) f.road('v$x-$y', 'n$x-$y', 'n$x-${y + 1}');
      }
    }
    final index = RoadSpatialIndex(f.build());
    final candidates = index.candidateEdges(east(10.25, 0.0775), 100);
    expect(candidates, isNotEmpty);
    expect(candidates.length, lessThan(index.edgeCount ~/ 20));
    expect(candidates, [...candidates]..sort());
    expect(candidates.toSet().length, candidates.length);
  });

  test('every edge near a point is a candidate (no false negatives)', () {
    final f = GraphFixture()
      ..node('A', east(0))
      ..node('B', east(30, 0.2));
    f.road('diagonal', 'A', 'B', twoWay: false);
    final index = RoadSpatialIndex(f.build());
    // On the long diagonal, far from either endpoint or its bounding-box corner.
    expect(index.candidateEdges(east(15, 0.1), 50), isNotEmpty);
    // Inside the bounding box but far from the diagonal: not a candidate.
    expect(index.candidateEdges(east(28, 0.01), 50), isEmpty);
  });
}
