import 'package:roads_map/features/navigation/application/routing/geo_math.dart';
import 'package:roads_map/features/navigation/domain/main_roads_edge_source.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/road_node.dart';
import 'package:roads_map/features/navigation/domain/source_coordinate.dart';

const baseLat = -31.9;
const baseLon = 115.8;

SourceCoordinate coord(double lat, double lon) =>
    SourceCoordinate(latitude: lat, longitude: lon);

/// A coordinate [lonSteps] x 0.01 degrees east of the fixture origin.
SourceCoordinate east(double lonSteps, [double latOffset = 0]) =>
    coord(baseLat + latOffset, baseLon + lonSteps * 0.01);

double polylineMetres(List<SourceCoordinate> points) {
  var total = 0.0;
  for (var i = 1; i < points.length; i++) {
    total += haversineMetres(points[i - 1], points[i]);
  }
  return total;
}

MainRoadsEdgeProvenance provenance(
  String globalId, {
  int maxNetwork = 1,
  String? networkCategory,
}) =>
    MainRoadsEdgeProvenance(
      globalId: globalId,
      objectId: 1,
      road: 'H$globalId',
      roadName: 'Road $globalId',
      routeNeId: 10,
      startSlk: 0,
      endSlk: 1,
      startTrueDist: 0,
      endTrueDist: 1,
      networkType: 'Test',
      networkCategory: networkCategory,
      maxNetwork: maxNetwork,
    );

/// Builds small graphs of directed edges carrying detailed source geometry.
class GraphFixture {
  final Map<String, RoadNode> _nodes = {};
  final List<RoadEdge> _edges = [];

  RoadNode node(String id, SourceCoordinate at) => _nodes[id] = RoadNode(
        id: id,
        latitude: at.latitude,
        longitude: at.longitude,
      );

  /// Adds edge [id] from [from] to [to] through [via]; when [twoWay], also
  /// adds the reverse edge `$id~r`. Returns the forward edge.
  RoadEdge road(
    String id,
    String from,
    String to, {
    List<SourceCoordinate> via = const [],
    bool twoWay = true,
    int maxNetwork = 1,
    String? networkCategory,
    double? lengthMetres,
  }) {
    final a = _nodes[from]!;
    final b = _nodes[to]!;
    final geometry = [
      coord(a.latitude, a.longitude),
      ...via,
      coord(b.latitude, b.longitude),
    ];
    final edge = RoadEdge(
      id: id,
      fromNodeId: from,
      toNodeId: to,
      lengthMetres: lengthMetres ?? polylineMetres(geometry),
      mainRoadsSource: MainRoadsEdgeSource(
        provenance: provenance(
          id,
          maxNetwork: maxNetwork,
          networkCategory: networkCategory,
        ),
        partIndex: 0,
        startVertexIndex: 0,
        endVertexIndex: geometry.length - 1,
        geometry: geometry,
        isReversed: false,
      ),
    );
    _edges.add(edge);
    if (twoWay) _edges.add(edge.reversed(id: '$id~r'));
    return edge;
  }

  RoadGraph build({bool reverseInsertion = false}) => RoadGraph(
        nodes:
            reverseInsertion ? _nodes.values.toList().reversed : _nodes.values,
        edges: reverseInsertion ? _edges.reversed : _edges,
      );
}

/// A -- B -- C along a line, two-way, 0.01 degrees (~945 m) per road.
RoadGraph lineGraph() {
  final f = GraphFixture()
    ..node('A', east(0))
    ..node('B', east(1))
    ..node('C', east(2));
  f
    ..road('ab', 'A', 'B')
    ..road('bc', 'B', 'C');
  return f.build();
}
