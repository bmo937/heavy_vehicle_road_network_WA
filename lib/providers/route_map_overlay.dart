import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:roads_map/features/navigation/application/state/route_state.dart';
import 'package:roads_map/features/navigation/domain/source_coordinate.dart';

class RouteMapOverlay {
  static const sourceId = 'route-result-source';
  static const lineLayerId = 'route-result-line';
  static const pointLayerId = 'route-result-point';

  Future<void> _pending = Future<void>.value();

  Future<bool> update(
    MapLibreMapController controller,
    RouteState Function() readRoute, {
    required bool Function() isCurrent,
  }) {
    final result = Completer<bool>();
    _pending = _pending.then((_) async {
      try {
        if (!isCurrent()) {
          result.complete(false);
          return;
        }
        final sources = await controller.getSourceIds();
        if (!isCurrent()) {
          result.complete(false);
          return;
        }
        // Read after queued work, so an old restoration cannot overwrite a
        // newer route (or reset) with a snapshot captured before it ran.
        final route = readRoute();
        final data = geoJsonForRoute(route);
        if (sources.contains(sourceId)) {
          await controller.setGeoJsonSource(sourceId, data);
        } else {
          await controller.addGeoJsonSource(sourceId, data);
        }
        if (!isCurrent()) {
          result.complete(false);
          return;
        }
        final layers = await controller.getLayerIds();
        if (!isCurrent()) {
          result.complete(false);
          return;
        }
        if (!layers.contains(lineLayerId)) {
          await controller.addLineLayer(
            sourceId,
            lineLayerId,
            const LineLayerProperties(
              lineColor: '#1565C0',
              lineWidth: 6,
              lineOpacity: 0.9,
            ),
            enableInteraction: false,
          );
        }
        if (!isCurrent()) {
          result.complete(false);
          return;
        }
        if (!layers.contains(pointLayerId)) {
          await controller.addCircleLayer(
            sourceId,
            pointLayerId,
            const CircleLayerProperties(
              circleColor: '#1565C0',
              circleRadius: 6,
              circleStrokeColor: '#FFFFFF',
              circleStrokeWidth: 2,
            ),
            enableInteraction: false,
          );
        }
        result.complete(isCurrent());
      } catch (error) {
        debugPrint('Route map overlay failed: ${error.runtimeType}');
        result.complete(false);
      }
    });
    return result.future;
  }

  @visibleForTesting
  static Map<String, dynamic> geoJsonForRoute(RouteState state) {
    final geometry =
        state is RouteSuccess ? state.result.geometry : <SourceCoordinate>[];
    final coordinates = geometry.map((p) => [p.longitude, p.latitude]).toList();
    return {
      'type': 'FeatureCollection',
      'features': [
        if (coordinates.isNotEmpty)
          {
            'type': 'Feature',
            'properties': <String, dynamic>{},
            'geometry': coordinates.length == 1
                ? {'type': 'Point', 'coordinates': coordinates.single}
                : {'type': 'LineString', 'coordinates': coordinates},
          },
      ],
    };
  }

  static Future<void> frameRoute(
    MapLibreMapController controller,
    List<SourceCoordinate> geometry,
  ) async {
    if (geometry.isEmpty) return;
    var south = geometry.first.latitude;
    var north = south;
    var west = geometry.first.longitude;
    var east = west;
    for (final point in geometry.skip(1)) {
      south = math.min(south, point.latitude);
      north = math.max(north, point.latitude);
      west = math.min(west, point.longitude);
      east = math.max(east, point.longitude);
    }
    if (south == north && west == east) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(south, west), 14),
      );
    } else {
      await controller.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
              southwest: LatLng(south, west), northeast: LatLng(north, east)),
          left: 50,
          top: 50,
          right: 50,
          bottom: 50,
        ),
      );
    }
  }
}
