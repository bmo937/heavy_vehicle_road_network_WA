import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/domain/source_coordinate.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_association_diagnostics.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_association_export.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/navigation_layer_catalogue.dart';

import 'main_roads_association_diagnostics_test.dart' show Fixture;

void main() {
  test('exports identity, source evidence and all diagnostic details', () {
    final fixture = Fixture();
    final contract = fixture.data.bridges.sourceContract;
    final report = MainRoadsAssociationReport(
      data: fixture.data,
      graph: fixture.graph,
      limitations: ['z limitation', 'a limitation'],
      features: [
        MainRoadsAssociationDiagnostic(
          kind: NavigationSourceLayerKind.bridges,
          sourceContract: contract,
          feature: {
            'type': 'Feature',
            'properties': {
              'GlobalID': 'id',
              'nested': {'z': 2, 'a': 1},
            },
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                [115, -32],
                [116, -31],
              ],
            },
          },
          outcome: AssociationOutcome.ambiguous,
          reason: 'Unverified candidates',
          location: const SourceCoordinate(latitude: -32, longitude: 115),
          edges: [
            DiagnosticEdgeCandidate(['z', 'a'], 2.5),
            DiagnosticEdgeCandidate(['b'], null),
          ],
          nodes: [
            DiagnosticNodeCandidate('n', 1.25, [('z', 'a'), ('a', 'z')]),
          ],
        ),
        for (final outcome in AssociationOutcome.values
            .where((value) => value != AssociationOutcome.ambiguous))
          MainRoadsAssociationDiagnostic(
            kind: NavigationSourceLayerKind.intersections,
            sourceContract: contract,
            feature: null,
            outcome: outcome,
            reason: outcome.name,
          ),
      ],
    );

    final json = exportMainRoadsAssociationReport(report);
    final result = jsonDecode(json) as Map<String, dynamic>;
    expect(result['schemaVersion'], 1);
    expect(result['identity']['identity'], fixture.data.key.identity);
    expect(result['identity']['network'], 1);
    expect(result['identity']['layers'], hasLength(4));
    expect(result['identity']['acceptedSourceWkids'], [4283, 7844]);
    expect(result['sources']['constraints'], hasLength(4));
    expect(result['sources']['roads']['contract']['sourceWkid'], 4283);
    expect(result['sources']['roads']['expectedFeatureCount'], 2);
    expect(result['graph'], {'edgeCount': 4, 'nodeCount': 3});
    expect(result['featureCount'], 5);
    expect(result['unsupportedSemanticsCount'], 5);
    for (final outcome in AssociationOutcome.values) {
      expect(result['outcomes'][outcome.name], 1);
    }
    expect(result['limitations'], ['a limitation', 'z limitation']);
    final feature = (result['features'] as List)
        .singleWhere((item) => item['outcome'] == 'ambiguous');
    expect(feature['kind'], 'bridges');
    expect(feature['sourceContract']['layerId'], contract.layerId);
    expect(feature['reason'], 'Unverified candidates');
    expect(feature['semanticsVerified'], false);
    expect(feature['location'], {'latitude': -32.0, 'longitude': 115.0});
    expect(feature['feature']['properties']['nested'], {'a': 1, 'z': 2});
    expect(feature['feature']['geometry']['coordinates'], [
      [115, -32],
      [116, -31],
    ]);
    expect(feature['edges'], [
      {
        'distanceMetres': 2.5,
        'edgeIds': ['a', 'z']
      },
      {
        'distanceMetres': null,
        'edgeIds': ['b']
      },
    ]);
    expect(feature['nodes'].single['turns'], [
      {'incomingEdgeId': 'a', 'outgoingEdgeId': 'z'},
      {'incomingEdgeId': 'z', 'outgoingEdgeId': 'a'},
    ]);
    expect(json, isNot(contains('retrievedAt')));
    expect(json, isNot(contains('loadedAt')));
  });

  test('canonical output ignores unordered input and retrieval timestamps', () {
    final fixture = Fixture();
    final source = fixture.data.bridges.sourceContract;
    MainRoadsNetworkSourceContract at(int year) =>
        MainRoadsNetworkSourceContract(
          serviceUrl: source.serviceUrl,
          layerId: source.layerId,
          layerName: source.layerName,
          sourceWkid: source.sourceWkid,
          sourceLatestWkid: source.sourceLatestWkid,
          requestedOutputWkid: source.requestedOutputWkid,
          retrievedAt: DateTime.utc(year),
          datumTransformationRequested: source.datumTransformationRequested,
          datumTransformation: source.datumTransformation,
        );
    MainRoadsAssociationReport make(bool reverse) {
      final diagnostics = [
        MainRoadsAssociationDiagnostic(
          kind: NavigationSourceLayerKind.bridges,
          sourceContract: at(reverse ? 2030 : 2020),
          feature: reverse
              ? {
                  'z': [2, 1],
                  'a': {'b': 1, 'a': 2}
                }
              : {
                  'a': {'a': 2, 'b': 1},
                  'z': [2, 1]
                },
          outcome: AssociationOutcome.ambiguous,
          reason: 'same',
          edges: reverse
              ? [
                  DiagnosticEdgeCandidate(['b'], null),
                  DiagnosticEdgeCandidate(['z', 'a'], 1),
                ]
              : [
                  DiagnosticEdgeCandidate(['a', 'z'], 1),
                  DiagnosticEdgeCandidate(['b'], null),
                ],
          nodes: [
            DiagnosticNodeCandidate('n', 1,
                reverse ? [('z', 'b'), ('a', 'b')] : [('a', 'b'), ('z', 'b')]),
          ],
        ),
        MainRoadsAssociationDiagnostic(
          kind: NavigationSourceLayerKind.intersections,
          sourceContract: at(reverse ? 2030 : 2020),
          feature: {'id': 42},
          outcome: AssociationOutcome.unmatched,
          reason: 'none',
        ),
      ];
      return MainRoadsAssociationReport(
        data: fixture.data,
        graph: fixture.graph,
        features: reverse ? diagnostics.reversed : diagnostics,
        limitations: reverse ? ['z', 'a'] : ['a', 'z'],
      );
    }

    expect(exportMainRoadsAssociationReport(make(false)),
        exportMainRoadsAssociationReport(make(true)));
  });

  test('rejects source values JSON cannot represent rather than losing data',
      () {
    final fixture = Fixture();
    MainRoadsAssociationReport withValue(Object? value) =>
        MainRoadsAssociationReport(
          data: fixture.data,
          graph: fixture.graph,
          limitations: const [],
          features: [
            MainRoadsAssociationDiagnostic(
              kind: NavigationSourceLayerKind.bridges,
              sourceContract: fixture.data.bridges.sourceContract,
              feature: value,
              outcome: AssociationOutcome.incompatible,
              reason: 'invalid',
            ),
          ],
        );
    expect(() => exportMainRoadsAssociationReport(withValue(double.nan)),
        throwsFormatException);
    expect(() => exportMainRoadsAssociationReport(withValue({1: 'value'})),
        throwsFormatException);
  });
}
