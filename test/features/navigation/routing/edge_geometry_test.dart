import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/edge_geometry.dart';
import 'package:roads_map/features/navigation/application/routing/geo_math.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/road_node.dart';

import 'routing_test_support.dart';

EdgeGeometry straight(double fromLon, double toLon) {
  final from = east(fromLon), to = east(toLon);
  return EdgeGeometry.forEdge(
    const RoadEdge(id: 'e', fromNodeId: 'a', toNodeId: 'b', lengthMetres: 0),
    RoadNode(id: 'a', latitude: from.latitude, longitude: from.longitude),
    RoadNode(id: 'b', latitude: to.latitude, longitude: to.longitude),
  );
}

void main() {
  group('projection', () {
    test('onto a straight segment', () {
      final g = straight(0, 1);
      final p = g.project(east(0.25, 0.001));
      expect(p.segmentIndex, 0);
      expect(p.coordinate.longitude, closeTo(east(0.25).longitude, 1e-12));
      expect(p.coordinate.latitude, closeTo(baseLat, 1e-12));
      expect(p.distanceMetres, closeTo(111.2, 0.5));
      expect(p.offsetMetres, closeTo(g.lengthMetres * 0.25, 1e-6));
    });

    test('onto the nearest segment of a multi-segment polyline', () {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(2, 0.02));
      final edge = f.road(
        'e',
        'A',
        'B',
        via: [east(1), east(1, 0.02)],
        twoWay: false,
      );
      final g = EdgeGeometry.forEdge(
        edge,
        RoadNode(id: 'A', latitude: baseLat, longitude: baseLon),
        RoadNode(id: 'B', latitude: baseLat + 0.02, longitude: baseLon + 0.02),
      );
      expect(g.segmentCount, 3);
      // Beside the second (north-running) segment.
      final p = g.project(coord(baseLat + 0.01, baseLon + 0.0105));
      expect(p.segmentIndex, 1);
      expect(p.coordinate.longitude, closeTo(baseLon + 0.01, 1e-12));
      expect(
        p.offsetMetres,
        closeTo(
          g.cumulativeMetres[1] + haversineMetres(east(1), p.coordinate),
          1e-6,
        ),
      );
    });

    test('at segment endpoints returns the exact vertex', () {
      final g = straight(0, 1);
      final before = g.project(east(-0.5));
      expect(before.coordinate, east(0));
      expect(before.offsetMetres, 0);
      final after = g.project(east(1.5));
      expect(after.coordinate, east(1));
      expect(after.offsetMetres, g.lengthMetres);
    });

    test('slice uses given ends and interior vertices only', () {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(3));
      final edge = f.road(
        'e',
        'A',
        'B',
        via: [east(1), east(2)],
        twoWay: false,
      );
      final g = EdgeGeometry.forEdge(
        edge,
        RoadNode(id: 'A', latitude: baseLat, longitude: baseLon),
        RoadNode(id: 'B', latitude: baseLat, longitude: baseLon + 0.03),
      );
      final from = east(0.5), to = east(2.5);
      final piece = g.slice(
        g.lengthMetres / 6,
        from,
        g.lengthMetres * 5 / 6,
        to,
      );
      expect(piece, [from, east(1), east(2), to]);
      expect(polylineMetres(piece), closeTo(g.lengthMetres * 2 / 3, 1e-6));
    });
  });
}
