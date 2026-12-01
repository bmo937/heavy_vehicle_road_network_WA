import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_constraints.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

Map<String, dynamic> feature(Map<String, dynamic> properties,
        {List<num> coordinates = const [115, -32]}) =>
    {
      'type': 'Feature',
      'properties': properties,
      'geometry': {'type': 'Point', 'coordinates': coordinates},
    };

Map<String, dynamic> bridge(int n, {String condition = 'Original text'}) =>
    feature({
      'STR_NO': 'B1', 'GlobalID': 'bridge-$n', 'OBJECTID': n,
      'NETWORK': n, 'ROAD': 'H1', 'CONDITION': condition,
      'LONGITUDE': 115, 'LATITUDE': -32,
    });

Map<String, dynamic> restriction(int n, String condition,
        {String node = '123'}) =>
    feature({
      'NO_NODE_ID': node, 'GlobalID': 'node-$n-$condition',
      'NETWORK': n, 'NODE_NAME': 'Junction', 'CONDITION': condition,
    });

List<TandemDriveConstraintBatch> batches(
  Map<int, List<Map<String, dynamic>>> rows, {
  int layerOffset = 100,
  int sourceWkid = 4283,
}) =>
    [
      for (var n = 1; n <= 10; n++)
        TandemDriveConstraintBatch(
          network: TandemDriveNetwork(n),
          sourceContract: MainRoadsNetworkSourceContract(
            serviceUrl: 'https://example.test/MapServer',
            layerId: layerOffset + n,
            layerName: 'Network $n',
            sourceWkid: sourceWkid,
            sourceLatestWkid: null,
            requestedOutputWkid: 4326,
            retrievedAt: DateTime.utc(2025),
            datumTransformationRequested: false,
            datumTransformation: null,
          ),
          featureCollection: {
            'type': 'FeatureCollection', 'features': rows[n] ?? [],
          },
        ),
    ];

TandemDriveConstraints compile(
  Map<int, List<Map<String, dynamic>>> bridges,
  Map<int, List<Map<String, dynamic>>> intersections,
) =>
    const TandemDriveConstraintCompiler().compile(
      bridges: batches(bridges),
      intersections: batches(intersections, layerOffset: 200),
    );

void main() {
  test('network selection and contiguous intervals validate boundaries', () {
    expect(() => TandemDriveNetwork(0), throwsRangeError);
    expect(() => TandemDriveNetwork(11), throwsRangeError);
    final interval = TandemDriveNetworkInterval.fromNetworks([5, 3, 4, 4]);
    expect(interval.minNetwork, 3);
    expect(interval.maxNetwork, 5);
    expect(interval.appliesTo(TandemDriveNetwork(2)), isFalse);
    expect(interval.appliesTo(TandemDriveNetwork(3)), isTrue);
    expect(interval.appliesTo(TandemDriveNetwork(5)), isTrue);
    expect(interval.appliesTo(TandemDriveNetwork(6)), isFalse);
    expect(() => TandemDriveNetworkInterval.fromNetworks([]), throwsArgumentError);
    expect(() => TandemDriveNetworkInterval.fromNetworks([2, 4]), throwsArgumentError);
    expect(() => TandemDriveNetworkInterval.fromNetworks([1, 11]), throwsArgumentError);
  });

  test('consolidates bridges and separate restrictions with raw provenance', () {
    final original = bridge(3);
    final model = compile(
      {3: [original], 4: [bridge(4)], 5: [bridge(5)]},
      {
        2: [restriction(2, 'No left turn')],
        3: [restriction(3, 'No left turn'), restriction(3, '  Other text  ')],
        4: [restriction(4, '  Other text  ')],
      },
    );
    final b = model.bridges.single;
    expect(b.structureNumber, 'B1');
    expect(b.location.longitude, 115);
    expect(b.condition, 'Original text');
    expect([b.applicability.minNetwork, b.applicability.maxNetwork], [3, 5]);
    expect(b.sources.length, 3);
    expect(b.sources.first.sourceContract.layerId, 103);
    expect(b.sources.first.sourceContract.sourceWkid, 4283);
    final saved = b.sources.first.feature;
    (original['properties'] as Map)['CONDITION'] = 'changed';
    expect((saved['properties'] as Map)['CONDITION'], 'Original text');
    expect(() => (saved['properties'] as Map)['ROAD'] = 'changed',
        throwsUnsupportedError);
    final restrictions = model.intersectionRestrictions;
    expect(restrictions.length, 2);
    expect(restrictions.map((r) => r.nodeId), ['123', '123']);
    expect(restrictions.map((r) => r.condition),
        ['No left turn', '  Other text  ']);
    expect(restrictions.map((r) => [r.applicability.minNetwork, r.applicability.maxNetwork]),
        [[2, 3], [3, 4]]);
  });

  test('rejects gaps, duplicates and conflicting source attributes', () {
    expect(() => compile({2: [bridge(2)], 4: [bridge(4)]}, {}),
        throwsArgumentError);
    expect(() => compile({}, {
      1: [restriction(1, 'x')], 3: [restriction(3, 'x')],
    }), throwsArgumentError);
    expect(() => compile({1: [bridge(1), bridge(1)]}, {}),
        throwsFormatException);
    expect(() => compile({1: [bridge(1)], 2: [bridge(2, condition: 'different')]}, {}),
        throwsFormatException);
    final moved = restriction(2, 'different');
    moved['geometry'] = {'type': 'Point', 'coordinates': [116, -32]};
    expect(() => compile({}, {1: [restriction(1, 'x')], 2: [moved]}),
        throwsFormatException);
    final elevated = bridge(2);
    elevated['geometry'] = {'type': 'Point', 'coordinates': [115, -32, 2]};
    expect(() => compile({1: [bridge(1)], 2: [elevated]}, {}),
        throwsFormatException);
  });

  test('normalizes integral numeric node IDs without losing source values', () {
    final first = restriction(2, 'x');
    final second = restriction(3, 'x');
    (first['properties'] as Map)['NO_NODE_ID'] = 123.0;
    (second['properties'] as Map)['NO_NODE_ID'] = 123;
    final result = compile({}, {2: [first], 3: [second]});
    expect(result.intersectionRestrictions.single.nodeId, '123');
    expect((result.intersectionRestrictions.single.sources.first.feature[
        'properties'] as Map)['NO_NODE_ID'], 123.0);
    (first['properties'] as Map)['NO_NODE_ID'] = 123.5;
    expect(() => compile({}, {2: [first]}), throwsFormatException);
  });

  test('rejects malformed, mislabeled and incomplete snapshots', () {
    final missingId = bridge(1);
    (missingId['properties'] as Map).remove('STR_NO');
    expect(() => compile({1: [missingId]}, {}), throwsFormatException);
    final badCondition = restriction(1, 'x');
    (badCondition['properties'] as Map)['CONDITION'] = 1;
    expect(() => compile({}, {1: [badCondition]}), throwsFormatException);
    expect(() => compile({1: [bridge(2)]}, {}), throwsFormatException);
    final unrecognizedNetwork = bridge(6);
    (unrecognizedNetwork['properties'] as Map)['NETWORK'] =
        'Tri Drive Network 6';
    expect(
      () => compile({6: [unrecognizedNetwork]}, {}),
      throwsFormatException,
    );
    final conflictingNetworkLabel = bridge(5);
    (conflictingNetworkLabel['properties'] as Map)['NETWORK'] =
        'Tandem Drive Network 6';
    expect(() => compile({5: [conflictingNetworkLabel]}, {}),
        throwsFormatException);
    final badGeometry = bridge(1);
    badGeometry['geometry'] = {'type': 'Point', 'coordinates': [181, 0]};
    expect(() => compile({1: [badGeometry]}, {}), throwsFormatException);
    expect(
      () => const TandemDriveConstraintCompiler().compile(
        bridges: batches({}).take(9),
        intersections: batches({}),
      ),
      throwsFormatException,
    );
    expect(
      () => const TandemDriveConstraintCompiler().compile(
        bridges: batches({}),
        intersections: batches({}, sourceWkid: 7844),
      ),
      throwsFormatException,
    );
  });
}
