import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_constraints.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

import 'tandem_drive_test_support.dart';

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
    expect(
        () => TandemDriveNetworkInterval.fromNetworks([]), throwsArgumentError);
    expect(() => TandemDriveNetworkInterval.fromNetworks([2, 4]),
        throwsArgumentError);
    expect(() => TandemDriveNetworkInterval.fromNetworks([1, 11]),
        throwsArgumentError);
  });

  test('retains all layer contracts and validates layer network and kind', () {
    final bridgeBatches = batches({});
    final intersectionBatches = batches({}, intersections: true);
    final compiled = const TandemDriveConstraintCompiler().compile(
      bridges: bridgeBatches,
      intersections: intersectionBatches,
    );
    expect(compiled.sourceContracts, hasLength(20));

    final wrongKind = [...bridgeBatches];
    wrongKind[0] = TandemDriveConstraintBatch(
      network: bridgeBatches[0].network,
      sourceContract: intersectionBatches[0].sourceContract,
      featureCollection: bridgeBatches[0].featureCollection,
    );
    expect(
      () => const TandemDriveConstraintCompiler().compile(
        bridges: wrongKind,
        intersections: intersectionBatches,
      ),
      throwsFormatException,
    );

    final wrongNetwork = [...bridgeBatches];
    wrongNetwork[0] = TandemDriveConstraintBatch(
      network: bridgeBatches[0].network,
      sourceContract: bridgeBatches[1].sourceContract,
      featureCollection: bridgeBatches[0].featureCollection,
    );
    expect(
      () => const TandemDriveConstraintCompiler().compile(
        bridges: wrongNetwork,
        intersections: intersectionBatches,
      ),
      throwsFormatException,
    );
  });

  test('consolidates bridges and separate restrictions with raw provenance',
      () {
    final original = bridge(3);
    final model = compile(
      {
        3: [original],
        4: [bridge(4)],
        5: [bridge(5)]
      },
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
    expect(b.sources.first.sourceContract.layerId, 39);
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
    expect(
        restrictions.map(
            (r) => [r.applicability.minNetwork, r.applicability.maxNetwork]),
        [
          [2, 3],
          [3, 4]
        ]);
  });

  test('rejects gaps, duplicates and conflicting source attributes', () {
    expect(
        () => compile({
              2: [bridge(2)],
              4: [bridge(4)]
            }, {}),
        throwsArgumentError);
    expect(
        () => compile({}, {
              1: [restriction(1, 'x')],
              3: [restriction(3, 'x')],
            }),
        throwsArgumentError);
    expect(
        () => compile({
              1: [bridge(1), bridge(1)]
            }, {}),
        throwsFormatException);
    expect(
        () => compile({
              1: [bridge(1)],
              2: [bridge(2, condition: 'different')]
            }, {}),
        throwsFormatException);
    final moved = restriction(2, 'different');
    moved['geometry'] = {
      'type': 'Point',
      'coordinates': [116, -32]
    };
    expect(
        () => compile({}, {
              1: [restriction(1, 'x')],
              2: [moved]
            }),
        throwsFormatException);
    final elevated = bridge(2);
    elevated['geometry'] = {
      'type': 'Point',
      'coordinates': [115, -32, 2]
    };
    expect(
        () => compile({
              1: [bridge(1)],
              2: [elevated]
            }, {}),
        throwsFormatException);
  });

  test('normalizes integral numeric node IDs without losing source values', () {
    final first = restriction(2, 'x');
    final second = restriction(3, 'x');
    (first['properties'] as Map)['NO_NODE_ID'] = 123.0;
    (second['properties'] as Map)['NO_NODE_ID'] = 123;
    final result = compile({}, {
      2: [first],
      3: [second]
    });
    expect(result.intersectionRestrictions.single.nodeId, '123');
    expect(
        (result.intersectionRestrictions.single.sources.first
            .feature['properties'] as Map)['NO_NODE_ID'],
        123.0);
    (first['properties'] as Map)['NO_NODE_ID'] = 123.5;
    expect(
        () => compile({}, {
              2: [first]
            }),
        throwsFormatException);
  });

  test('rejects malformed, mislabeled and incomplete snapshots', () {
    final missingId = bridge(1);
    (missingId['properties'] as Map).remove('STR_NO');
    expect(
        () => compile({
              1: [missingId]
            }, {}),
        throwsFormatException);
    final badCondition = restriction(1, 'x');
    (badCondition['properties'] as Map)['CONDITION'] = 1;
    expect(
        () => compile({}, {
              1: [badCondition]
            }),
        throwsFormatException);
    expect(
        () => compile({
              1: [bridge(2)]
            }, {}),
        throwsFormatException);
    final unrecognizedNetwork = bridge(6);
    (unrecognizedNetwork['properties'] as Map)['NETWORK'] =
        'Tri Drive Network 6';
    expect(
      () => compile({
        6: [unrecognizedNetwork]
      }, {}),
      throwsFormatException,
    );
    final conflictingNetworkLabel = bridge(5);
    (conflictingNetworkLabel['properties'] as Map)['NETWORK'] =
        'Tandem Drive Network 6';
    expect(
        () => compile({
              5: [conflictingNetworkLabel]
            }, {}),
        throwsFormatException);
    final badGeometry = bridge(1);
    badGeometry['geometry'] = {
      'type': 'Point',
      'coordinates': [181, 0]
    };
    expect(
        () => compile({
              1: [badGeometry]
            }, {}),
        throwsFormatException);
    expect(
      () => const TandemDriveConstraintCompiler().compile(
        bridges: batches({}).take(9),
        intersections: batches({}, intersections: true),
      ),
      throwsFormatException,
    );
    expect(
      () => const TandemDriveConstraintCompiler().compile(
        bridges: batches({}),
        intersections: batches({}, sourceWkid: 7844, intersections: true),
      ),
      throwsFormatException,
    );
  });
}
