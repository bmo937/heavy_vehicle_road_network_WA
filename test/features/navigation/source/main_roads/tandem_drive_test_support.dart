import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_segment.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_constraints.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

SourceCoordinate c(double longitude, double latitude) =>
    SourceCoordinate(longitude: longitude, latitude: latitude);

MainRoadsNetworkSegment segment(
  String id,
  List<List<SourceCoordinate>> parts,
) =>
    MainRoadsNetworkSegment(
      globalId: id,
      objectId: null,
      road: 'ROAD-$id',
      roadName: null,
      routeNeId: id.hashCode,
      startSlk: 0,
      endSlk: 1,
      startTrueDist: 0,
      endTrueDist: 1,
      networkType: null,
      networkCategory: null,
      maxNetwork: 1,
      parts: parts,
    );

bool hasPath(RoadGraph graph, String start, String target) {
  final pending = <String>[start];
  final visited = <String>{};
  while (pending.isNotEmpty) {
    final current = pending.removeLast();
    if (current == target) return true;
    if (!visited.add(current)) continue;
    for (final edge in graph.outgoingEdges(current)) {
      pending.add(edge.toNodeId);
    }
  }
  return false;
}

Map<String, dynamic> feature(
  Map<String, dynamic> properties, {
  List<num> coordinates = const [115, -32],
}) =>
    {
      'type': 'Feature',
      'properties': properties,
      'geometry': {'type': 'Point', 'coordinates': coordinates},
    };

Map<String, dynamic> bridge(
  int n, {
  String condition = 'Original text',
  String structure = 'B1',
  String? globalId,
}) =>
    feature({
      'STR_NO': structure,
      'GlobalID': globalId ?? 'bridge-$n',
      'OBJECTID': n,
      'NETWORK': n,
      'ROAD': 'H1',
      'CONDITION': condition,
      'LONGITUDE': 115,
      'LATITUDE': -32,
    });

Map<String, dynamic> restriction(int n, String condition,
        {String node = '123'}) =>
    feature({
      'NO_NODE_ID': node,
      'GlobalID': 'node-$n-$condition',
      'NETWORK': n,
      'NODE_NAME': 'Junction',
      'CONDITION': condition,
    });

List<TandemDriveConstraintBatch> batches(
  Map<int, List<Map<String, dynamic>>> rows, {
  int sourceWkid = 4283,
  bool intersections = false,
  int layerIdOffset = 0,
  String? wrongLayerName,
}) =>
    [
      for (var n = 1; n <= 10; n++)
        TandemDriveConstraintBatch(
          network: TandemDriveNetwork(n),
          sourceContract: MainRoadsNetworkSourceContract(
            serviceUrl: 'https://example.test/MapServer',
            layerId: 29 + (n - 1) * 5 + (intersections ? 1 : 0) + layerIdOffset,
            layerName: wrongLayerName ??
                'Tandem Drive Network $n ${intersections ? 'Intersections' : 'Bridges'}',
            sourceWkid: sourceWkid,
            sourceLatestWkid: null,
            requestedOutputWkid: 4326,
            retrievedAt: DateTime.utc(2025),
            datumTransformationRequested: false,
            datumTransformation: null,
          ),
          featureCollection: {
            'type': 'FeatureCollection',
            'features': rows[n] ?? [],
          },
        ),
    ];

TandemDriveConstraints compile(
  Map<int, List<Map<String, dynamic>>> bridges,
  Map<int, List<Map<String, dynamic>>> intersections, {
  int sourceWkid = 4283,
  int layerIdOffset = 0,
  String? wrongLayerName,
}) =>
    const TandemDriveConstraintCompiler().compile(
      bridges: batches(
        bridges,
        sourceWkid: sourceWkid,
        layerIdOffset: layerIdOffset,
        wrongLayerName: wrongLayerName,
      ),
      intersections: batches(
        intersections,
        sourceWkid: sourceWkid,
        intersections: true,
        layerIdOffset: layerIdOffset,
        wrongLayerName: wrongLayerName,
      ),
    );

MainRoadsNetworkLoadResult roadLoadResult(
  Iterable<MainRoadsNetworkSegment> segments, {
  MainRoadsNetworkSourceContract? sourceContract,
}) {
  final loadedSegments = List<MainRoadsNetworkSegment>.unmodifiable(segments);
  return MainRoadsNetworkLoadResult(
    segments: loadedSegments,
    pageCount: 1,
    expectedFeatureCount: loadedSegments.length,
    retrievedFeatureCount: loadedSegments.length,
    sourceContract: sourceContract ?? roadSourceContract(),
  );
}

MainRoadsNetworkSourceContract roadSourceContract({
  int layerId = 78,
  int sourceWkid = 4283,
}) =>
    MainRoadsNetworkSourceContract(
      serviceUrl: 'https://example.test/MapServer',
      layerId: layerId,
      layerName: 'Tandem Drive 1-10 All Networks',
      sourceWkid: sourceWkid,
      sourceLatestWkid: null,
      requestedOutputWkid: 4326,
      retrievedAt: DateTime.utc(2025),
      datumTransformationRequested: false,
      datumTransformation: null,
    );
