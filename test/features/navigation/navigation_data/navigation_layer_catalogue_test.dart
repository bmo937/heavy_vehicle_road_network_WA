import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/source/main_roads/navigation_layer_catalogue.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_constraint_layers.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

import 'navigation_data_test_support.dart';

Map<String, dynamic> _assetJson() =>
    jsonDecode(File('assets/menu_assets.json').readAsStringSync())
        as Map<String, dynamic>;

List<dynamic> _networkSubLayers(Map<String, dynamic> json, int network) {
  final group = (json['layers'] as List).firstWhere((l) => l['id'] == 27);
  final member = (group['groupMembers'] as List).firstWhere(
    (m) => m['name'] == 'Tandem Drive Network $network',
  );
  return member['subLayers'] as List;
}

void main() {
  final catalogue = loadRealCatalogue();

  test('each network resolves to its own four source layers', () {
    final seen = <int>{};
    for (var number = 1; number <= 10; number++) {
      final layers = catalogue.layersFor(TandemDriveNetwork(number));
      final base = 29 + 5 * (number - 1);
      expect(layers.bridges.layerId, base);
      expect(layers.intersections.layerId, base + 1);
      expect(layers.withConditions.layerId, base + 2);
      expect(layers.withoutConditions.layerId, base + 3);
      expect(
        layers.withConditions.layerName,
        'Tandem Drive Network $number With Conditions',
      );
      expect(
        layers.withoutConditions.kind,
        NavigationSourceLayerKind.withoutConditions,
      );
      for (final layer in layers.all) {
        expect(seen.add(layer.layerId), isTrue);
      }
    }
  });

  test('network 3 and 4 never share a layer', () {
    final three = catalogue.layersFor(TandemDriveNetwork(3)).all;
    final four = catalogue.layersFor(TandemDriveNetwork(4)).all;
    expect(
      three
          .map((l) => l.layerId)
          .toSet()
          .intersection(four.map((l) => l.layerId).toSet()),
      isEmpty,
    );
  });

  test('agrees with the existing bridge/intersection layer pairs', () {
    for (var number = 1; number <= 10; number++) {
      final layers = catalogue.layersFor(TandemDriveNetwork(number));
      final pair = tandemDriveConstraintLayerPairs[number - 1];
      expect(layers.bridges.layerId, pair.bridge);
      expect(layers.intersections.layerId, pair.intersection);
      expect(
        layers.bridges.layerName,
        tandemDriveConstraintLayerName(number, intersection: false),
      );
      expect(
        layers.intersections.layerName,
        tandemDriveConstraintLayerName(number, intersection: true),
      );
    }
  });

  test('rejects a network with a missing layer category', () {
    final json = _assetJson();
    _networkSubLayers(
      json,
      3,
    ).removeWhere((l) => l['featureType'] == 'with_conditions');
    expect(
      () => NavigationLayerCatalogue.fromMenuAssetsJson(json),
      throwsA(isA<NavigationLayerCatalogueException>()),
    );
  });

  test('rejects a layer whose url does not address its id', () {
    final json = _assetJson();
    final layer = _networkSubLayers(json, 2).first as Map<String, dynamic>;
    layer['url'] = (layer['url'] as String).replaceAll('/34/', '/35/');
    expect(
      () => NavigationLayerCatalogue.fromMenuAssetsJson(json),
      throwsA(isA<NavigationLayerCatalogueException>()),
    );
  });

  test('rejects a layer filed under the wrong network', () {
    final json = _assetJson();
    final layer = _networkSubLayers(json, 2).first as Map<String, dynamic>;
    layer['name'] = 'Tandem Drive Network 3 Bridges';
    expect(
      () => NavigationLayerCatalogue.fromMenuAssetsJson(json),
      throwsA(isA<NavigationLayerCatalogueException>()),
    );
  });

  test('rejects source layers swapped between categories', () {
    for (final (first, second) in [
      ('bridges', 'intersections'),
      ('with_conditions', 'without_conditions'),
    ]) {
      final json = _assetJson();
      final layers = _networkSubLayers(json, 3);
      final firstLayer = layers.firstWhere(
        (layer) => layer['featureType'] == first,
      ) as Map<String, dynamic>;
      final secondLayer = layers.firstWhere(
        (layer) => layer['featureType'] == second,
      ) as Map<String, dynamic>;
      firstLayer['featureType'] = second;
      secondLayer['featureType'] = first;

      expect(
        () => NavigationLayerCatalogue.fromMenuAssetsJson(json),
        throwsA(isA<NavigationLayerCatalogueException>()),
        reason: '$first and $second must not be misclassified',
      );
    }
  });

  test('rejects a layer id shared by two networks', () {
    final json = _assetJson();
    final layer = _networkSubLayers(json, 2).first as Map<String, dynamic>;
    layer['id'] = 29;
    layer['url'] = (layer['url'] as String).replaceAll('/34/', '/29/');
    expect(
      () => NavigationLayerCatalogue.fromMenuAssetsJson(json),
      throwsA(isA<NavigationLayerCatalogueException>()),
    );
  });
}
