import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/source/main_roads/exact_topology_road_graph_compiler.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_association_diagnostics.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/navigation_layer_catalogue.dart';
import 'package:roads_map/features/navigation/source/main_roads/navigation_network_data.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

import '../../navigation_data/navigation_data_test_support.dart'
    show loadRealCatalogue;
import 'tandem_drive_test_support.dart' show c, segment, feature;

void main() {
  test(
      'bridges group reverse edges and distinguish unique, ambiguous and unmatched',
      () {
    final fixture = Fixture(bridges: [
      feature({'GlobalID': 'unique'}, coordinates: [115.0005, -32]),
      feature({'GlobalID': 'ambiguous'}, coordinates: [115.001, -32]),
      feature({'GlobalID': 'unmatched'}, coordinates: [116, -32]),
      feature({'GlobalID': 'invalid'}, coordinates: [181, -32]),
    ]);
    final report = fixture.analyze();
    expect(report.features.map((e) => e.outcome), [
      AssociationOutcome.unique,
      AssociationOutcome.ambiguous,
      AssociationOutcome.unmatched,
      AssociationOutcome.incompatible,
    ]);
    expect(report.features.first.edges.single.edgeIds,
        ['a:p0:v0-1:f', 'a:p0:v0-1:r']);
    expect(report.features.first.edges.single.distanceMetres, lessThan(0.001));
    expect(report.count(AssociationOutcome.ambiguous), 1);
    expect(report.unsupportedSemanticsCount, 4);
    expect(report.graph.constraints.isEmpty, isTrue);
    expect(
        report.features.every((feature) => !feature.semanticsVerified), isTrue);
  });

  test('intersections expose nearby node topology without turn restrictions',
      () {
    final fixture = Fixture(intersections: [
      feature({'GlobalID': 'junction'}, coordinates: [115.001, -32]),
      feature({'GlobalID': 'none'}, coordinates: [116, -32]),
    ]);
    final report = fixture.analyze();
    final junction = report.features.first;
    expect(junction.outcome, AssociationOutcome.unique);
    expect(junction.nodes.single.turns.length, 4);
    expect(
        junction.nodes.single.turns, contains(('a:p0:v0-1:f', 'b:p0:v0-1:f')));
    expect(report.features.last.outcome, AssociationOutcome.unmatched);
    expect(report.graph.constraints.turns, isEmpty);
  });

  test('coincident disconnected nodes are ambiguous', () {
    final fixture = Fixture(
      intersections: [
        feature({}, coordinates: [115, -32])
      ],
      disconnected: true,
    );
    final result = fixture.analyze().features.single;
    expect(result.outcome, AssociationOutcome.ambiguous);
    expect(result.nodes.length, 2);
  });

  test(
      'condition categories retain exact segment candidates without interpreting names',
      () {
    final line = {
      'type': 'Feature',
      'properties': {'CONDITION': 'raw', 'NETWORK': 2},
      'geometry': {
        'type': 'LineString',
        'coordinates': [
          [115.0, -32.0],
          [115.001, -32.0]
        ],
      },
    };
    final fixture =
        Fixture(network: 2, withConditions: [line], withoutConditions: [line]);
    final report = fixture.analyze();
    expect(report.features.map((e) => e.kind), [
      NavigationSourceLayerKind.withConditions,
      NavigationSourceLayerKind.withoutConditions,
    ]);
    expect(report.features.every((e) => e.outcome == AssociationOutcome.unique),
        isTrue);
    expect(report.features.first.edges.single.edgeIds.length, 2);
    expect(report.features.first.edges.single.distanceMetres, isNull);
    expect(report.graph.constraints.isEmpty, isTrue);
    expect(report.limitations.any((s) => s.contains('Network 1 requires')),
        isFalse);
    expect(report.limitations.any((s) => s.contains('same-revision')), isTrue);
  });

  test(
      'network 1 is explicitly unsupported; conflicting network data is rejected',
      () {
    final report = Fixture(bridges: [
      feature({'NETWORK': 2}, coordinates: [115, -32]),
    ]).analyze();
    expect(report.features.single.outcome, AssociationOutcome.incompatible);
    expect(report.features.single.edges, isEmpty);
    expect(report.limitations.any((s) => s.contains('Network 1 requires')),
        isTrue);
    expect(report.graph.constraints.isEmpty, isTrue);
  });

  test('mismatched graph or layer contract cannot generate candidates', () {
    final fixture = Fixture(bridges: [
      feature({}, coordinates: [115, -32])
    ]);
    final other = Fixture();
    final mismatch =
        const MainRoadsAssociationAnalyzer().analyze(fixture.data, other.graph);
    expect(mismatch.features.single.outcome,
        AssociationOutcome.provenanceMismatch);
    expect(mismatch.features.single.edges, isEmpty);
    final badCrs = Fixture(bridges: [
      feature({}, coordinates: [115, -32])
    ], badBridgeCrs: true)
        .analyze();
    expect(
        badCrs.features.single.outcome, AssociationOutcome.provenanceMismatch);
    final emptyBadCrs = Fixture(badBridgeCrs: true).analyze();
    expect(emptyBadCrs.features, isEmpty);
    expect(
        emptyBadCrs.limitations
            .any((s) => s.contains('bridges source provenance')),
        isTrue);
  });

  test('invalid line and geometry types remain unbound', () {
    final report = Fixture(withConditions: [
      feature({}, coordinates: [115, -32]),
      {
        'type': 'Feature',
        'properties': {},
        'geometry': {
          'type': 'LineString',
          'coordinates': [
            [115, -32]
          ]
        }
      },
    ]).analyze();
    expect(report.count(AssociationOutcome.incompatible), 2);
    expect(report.features.every((e) => e.edges.isEmpty), isTrue);
  });

  test('matching but contradictory CRS contracts are rejected', () {
    final report = Fixture(
      latestWkid: 7844,
      bridges: [
        feature({}, coordinates: [115, -32])
      ],
    ).analyze();
    expect(
        report.features.single.outcome, AssociationOutcome.provenanceMismatch);
    expect(report.features.single.edges, isEmpty);
  });
}

class Fixture {
  Fixture({
    int network = 1,
    List<Map<String, dynamic>> bridges = const [],
    List<Map<String, dynamic>> intersections = const [],
    List<Map<String, dynamic>> withConditions = const [],
    List<Map<String, dynamic>> withoutConditions = const [],
    bool disconnected = false,
    bool badBridgeCrs = false,
    int? latestWkid,
  }) {
    final selected = TandemDriveNetwork(network);
    final layers = loadRealCatalogue().layersFor(selected);
    final key = NavigationNetworkKey(
      serviceUrl: mainRoadsNetworkServiceUrl,
      network: selected,
      roadLayerId: 78,
      layers: layers,
      requestedOutputWkid: 4326,
      datumTransformation: null,
      acceptedSourceWkids: const [4283, 7844],
    );
    MainRoadsNetworkSourceContract contract(int id, String name,
            {int wkid = 4283}) =>
        MainRoadsNetworkSourceContract(
          serviceUrl: key.serviceUrl,
          layerId: id,
          layerName: name,
          sourceWkid: wkid,
          sourceLatestWkid: latestWkid,
          requestedOutputWkid: 4326,
          retrievedAt: DateTime.utc(2025),
          datumTransformationRequested: false,
          datumTransformation: null,
        );
    MainRoadsFeatureCollectionLoadResult collection(
            NavigationSourceLayer layer, List<Map<String, dynamic>> rows,
            {int wkid = 4283}) =>
        MainRoadsFeatureCollectionLoadResult(
          featureCollection: {'type': 'FeatureCollection', 'features': rows},
          pageCount: 1,
          expectedFeatureCount: rows.length,
          retrievedFeatureCount: rows.length,
          sourceContract: contract(layer.layerId, layer.layerName, wkid: wkid),
        );
    final segments = disconnected
        ? [
            segment('a', [
              [c(115, -32), c(115.001, -32)],
              [c(115, -32), c(115, -31.999)]
            ])
          ]
        : [
            segment('a', [
              [c(115, -32), c(115.001, -32)]
            ]),
            segment('b', [
              [c(115.001, -32), c(115.002, -32)]
            ]),
          ];
    final roads = MainRoadsNetworkLoadResult(
      segments: segments,
      pageCount: 1,
      expectedFeatureCount: segments.length,
      retrievedFeatureCount: segments.length,
      sourceContract:
          contract(mainRoadsNetworkLayerId, mainRoadsNetworkLayerName),
    );
    data = NavigationNetworkData(
      key: key,
      roads: roads,
      loadedAt: DateTime.utc(2025),
      constraintSources: NavigationConstraintSources(
        bridges: collection(layers.bridges, bridges,
            wkid: badBridgeCrs ? 7844 : 4283),
        intersections: collection(layers.intersections, intersections),
        withConditions: collection(layers.withConditions, withConditions),
        withoutConditions:
            collection(layers.withoutConditions, withoutConditions),
      ),
    );
    graph = const ExactTopologyRoadGraphCompiler()
        .compile(roads.segments, roadLoadResult: roads);
  }
  late final NavigationNetworkData data;
  late final RoadGraph graph;
  MainRoadsAssociationReport analyze() =>
      const MainRoadsAssociationAnalyzer().analyze(data, graph);
}
