import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/application/state/route_state.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/providers/route_map_overlay.dart';

import '../routing/routing_test_support.dart';

class _Map extends Fake implements MapLibreMapController {
  final sources = <String>{};
  final layers = <String>{};
  Map<String, dynamic>? data;
  Completer<void>? sourceGate;
  CameraUpdate? cameraUpdate;

  @override
  Future<bool?> animateCamera(CameraUpdate update, {Duration? duration}) async {
    cameraUpdate = update;
    return true;
  }

  @override
  Future<List<String>> getSourceIds() async {
    if (sourceGate != null) await sourceGate!.future;
    return sources.toList();
  }

  @override
  Future<List> getLayerIds() async => layers.toList();

  @override
  Future<void> addGeoJsonSource(String sourceId, Map<String, dynamic> geojson,
      {String? promoteId}) async {
    sources.add(sourceId);
    data = geojson;
  }

  @override
  Future<void> setGeoJsonSource(
      String sourceId, Map<String, dynamic> geojson) async {
    data = geojson;
  }

  @override
  Future<void> addLineLayer(
    String sourceId,
    String layerId,
    LineLayerProperties properties, {
    String? belowLayerId,
    String? sourceLayer,
    double? minzoom,
    double? maxzoom,
    dynamic filter,
    bool enableInteraction = true,
  }) async {
    expect(enableInteraction, isFalse);
    layers.add(layerId);
  }

  @override
  Future<void> addCircleLayer(
    String sourceId,
    String layerId,
    CircleLayerProperties properties, {
    String? belowLayerId,
    String? sourceLayer,
    double? minzoom,
    double? maxzoom,
    dynamic filter,
    bool enableInteraction = true,
  }) async {
    expect(enableInteraction, isFalse);
    layers.add(layerId);
  }
}

RouteSuccess _route({bool samePoint = false}) {
  final engine = RoutingEngine(lineGraph());
  return RouteSuccess(engine.route(RouteRequest(
    start: east(0),
    destination: east(samePoint ? 0 : 2),
  )));
}

void main() {
  test('draws geometry, clears on reset and restores on a new style', () async {
    final overlay = RouteMapOverlay();
    final map = _Map();
    RouteState state = _route();
    expect(
        await overlay.update(map, () => state, isCurrent: () => true), isTrue);
    final feature = (map.data!['features'] as List).single as Map;
    expect(feature['geometry']['type'], 'LineString');
    expect(feature['geometry']['coordinates'].first, [115.8, -31.9]);
    expect(map.layers,
        {RouteMapOverlay.lineLayerId, RouteMapOverlay.pointLayerId});

    state = const RouteIdle();
    await overlay.update(map, () => state, isCurrent: () => true);
    expect(map.data!['features'], isEmpty);

    state = _route(samePoint: true);
    final replacementStyle = _Map();
    await overlay.update(replacementStyle, () => state, isCurrent: () => true);
    final point = (replacementStyle.data!['features'] as List).single as Map;
    expect(point['geometry']['type'], 'Point');
    expect(point['geometry']['coordinates'], [115.8, -31.9]);
  });

  test('queued updates use latest state and stale styles stop', () async {
    final overlay = RouteMapOverlay();
    final map = _Map()..sourceGate = Completer<void>();
    var current = true;
    RouteState state = _route();
    final old = overlay.update(map, () => state, isCurrent: () => current);
    await Future<void>.delayed(Duration.zero);
    state = const RouteIdle();
    current = false;
    final replacement = _Map();
    final next =
        overlay.update(replacement, () => state, isCurrent: () => true);
    map.sourceGate!.complete();
    expect(await old, isFalse);
    expect(map.sources, isEmpty);
    expect(await next, isTrue);
    expect(replacement.data!['features'], isEmpty);
  });

  test('a reset during an in-flight update wins on the same style', () async {
    final overlay = RouteMapOverlay();
    final map = _Map()..sourceGate = Completer<void>();
    RouteState state = _route();
    final first = overlay.update(map, () => state, isCurrent: () => true);
    await Future<void>.delayed(Duration.zero);
    state = const RouteIdle();
    final reset = overlay.update(map, () => state, isCurrent: () => true);
    map.sourceGate!.complete();
    expect(await first, isTrue);
    expect(await reset, isTrue);
    expect(map.data!['features'], isEmpty);
  });

  test('camera fitting reserves sheet space, including for a point', () async {
    final map = _Map();
    await RouteMapOverlay.frameRoute(map, _route().result.geometry,
        bottomPadding: 240);
    final bounds = map.cameraUpdate!.toJson() as List;
    expect(bounds.first, 'newLatLngBounds');
    expect(bounds.last, 240);
    await RouteMapOverlay.frameRoute(
        map, _route(samePoint: true).result.geometry,
        bottomPadding: 240);
    final pointBounds = map.cameraUpdate!.toJson() as List;
    expect(pointBounds.first, 'newLatLngBounds');
    expect(pointBounds.last, 240);
    expect(pointBounds[1][0], isNot(pointBounds[1][1]));
  });
}
