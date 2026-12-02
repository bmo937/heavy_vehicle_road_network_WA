import 'dart:typed_data';
import 'dart:io';

import 'package:flutter/foundation.dart' show Factory;
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roads_map/features/navigation/application/state/route_state.dart';
import 'package:roads_map/features/navigation/application/state/routing_providers.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_road_graph_result.dart';
import 'package:roads_map/models/menu_assets.riverpod.dart';
import 'package:roads_map/models/menu_assets_notifier.riverpod.dart';
import 'package:roads_map/providers/map_page_notifier.riverpod.dart';
import 'package:roads_map/providers/navigation_ui_state.dart';
import 'package:roads_map/providers/network_selection_provider.riverpod.dart';
import 'package:roads_map/providers/route_map_overlay.dart';
import 'package:roads_map/utils/map_style_service.riverpod.dart';
import 'package:roads_map/utils/marker_utilities.riverpod.dart';
import 'package:roads_map/widgets/map_page.dart';
import 'package:roads_map/widgets/navigation_widget/navigation_widget.dart';
import 'package:roads_map/widgets/navigation_widget/route_planning_widget.dart';
import 'package:roads_map/widgets/navigation_widget/sliding_box_widget.dart';

import '../routing/routing_test_support.dart';

class _Theme extends MapTheme {
  @override
  String build() => 'light';

  void change() => state = 'dark';
}

class _Network extends NetworkLayerSelection {
  @override
  String? build() => null;
}

class _Poi extends PoiLayerSelection {
  @override
  Map<String, bool> build() => {};
}

class _Menu extends MenuAssetsNotifier {
  @override
  Future<MenuAssets> build() async =>
      MenuAssets(appVersion: '', menuVersion: '', mapName: '', layers: []);
}

class _MapPlatform extends MapLibrePlatform {
  @override
  Widget buildView(
    Map<String, dynamic> creationParams,
    OnPlatformViewCreatedCallback onPlatformViewCreated,
    Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers,
  ) =>
      const SizedBox(key: ValueKey('fake-map-view'));

  @override
  Never noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Map extends Fake implements MapLibreMapController {
  @override
  final onFeatureTapped = <OnFeatureInteractionCallback>[];
  final sources = <String>{};
  final layers = <String>{};
  final events = <String>[];
  Map<String, dynamic>? data;
  EdgeInsets? insets;
  CameraUpdate? camera;

  @override
  Future<bool?> moveCamera(CameraUpdate update) async => true;
  @override
  Future<bool?> animateCamera(CameraUpdate update, {Duration? duration}) async {
    events.add('frame');
    camera = update;
    return true;
  }

  @override
  Future<void> updateContentInsets(EdgeInsets value,
      [bool animated = false]) async {
    events.add('insets');
    insets = value;
  }

  @override
  Future<List<String>> getSourceIds() async => sources.toList();
  @override
  Future<List> getLayerIds() async => layers.toList();
  @override
  Future<void> addGeoJsonSource(String id, Map<String, dynamic> json,
      {String? promoteId}) async {
    sources.add(id);
    data = json;
  }

  @override
  Future<void> setGeoJsonSource(String id, Map<String, dynamic> json) async {
    data = json;
  }

  @override
  Future<void> addLineLayer(
      String sourceId, String layerId, LineLayerProperties properties,
      {String? belowLayerId,
      String? sourceLayer,
      double? minzoom,
      double? maxzoom,
      dynamic filter,
      bool enableInteraction = true}) async {
    layers.add(layerId);
  }

  @override
  Future<void> addCircleLayer(
      String sourceId, String layerId, CircleLayerProperties properties,
      {String? belowLayerId,
      String? sourceLayer,
      double? minzoom,
      double? maxzoom,
      dynamic filter,
      bool enableInteraction = true}) async {
    layers.add(layerId);
  }

  @override
  Future<void> addImage(String name, Uint8List bytes,
      [bool sdf = false, double? pixelRatio]) async {}

  @override
  Future<LatLngBounds> getVisibleRegion() async => LatLngBounds(
      southwest: const LatLng(-32, 115), northeast: const LatLng(-31, 116));
}

MainRoadsRoadGraphResult _graph() => MainRoadsRoadGraphResult(
      graph: lineGraph(),
      sourceContract: MainRoadsNetworkSourceContract(
        serviceUrl: 'test://service',
        layerId: mainRoadsNetworkLayerId,
        layerName: mainRoadsNetworkLayerName,
        sourceWkid: 4283,
        sourceLatestWkid: null,
        requestedOutputWkid: 4326,
        retrievedAt: DateTime.utc(2024),
        datumTransformationRequested: false,
        datumTransformation: null,
      ),
      pageCount: 1,
      sourceFeatureCount: 2,
    );

void main() {
  testWidgets('planner updates and restores the map above the expanded sheet',
      (tester) async {
    final originalFactory = MapLibrePlatform.createInstance;
    var platformsCreated = 0;
    MapLibrePlatform.createInstance = () {
      platformsCreated++;
      return _MapPlatform();
    };
    addTearDown(() => MapLibrePlatform.createInstance = originalFactory);

    final directory = await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp('route-map-test');
      Hive.init(directory.path);
      await MarkerUtilities.loadImageAssets();
      return directory;
    });
    addTearDown(() async {
      await Hive.close();
      await directory!.delete(recursive: true);
    });
    final notifier = MapPageNotifier(() async => const MapInitialSettings(
        styleUrl: 'light',
        isTravelLayerVisible: false,
        isSatelliteLayerVisible: false));
    final container = ProviderContainer(overrides: [
      mapPageNotifierProvider.overrideWith((ref) => notifier),
      mapThemeProvider.overrideWith(_Theme.new),
      networkLayerSelectionProvider.overrideWith(_Network.new),
      poiLayerSelectionProvider.overrideWith(_Poi.new),
      menuAssetsNotifierProvider.overrideWith(_Menu.new),
      roadGraphSourceProvider.overrideWithValue(() async => _graph()),
    ]);
    addTearDown(container.dispose);
    container.read(routePlanningOpenedProvider.notifier).state = true;
    late SlidingBox sheet;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Consumer(builder: (context, ref, _) {
          sheet = const NavigationWidget().buildBox(
              ref.read(boxControllerProvider), ref, context) as SlidingBox;
          return const Row(children: [
            Expanded(child: MapPage()),
            Expanded(child: Scaffold(body: RoutePlanningWidget())),
          ]);
        }),
      ),
    ));
    await tester.pump();
    expect(find.byKey(const ValueKey('fake-map-view')), findsOneWidget);

    final first = _Map();
    var widget = tester.widget<MapLibreMap>(find.byType(MapLibreMap));
    widget.onMapCreated!(first);
    await tester.pump();
    widget.onStyleLoadedCallback!();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '-31.9, 115.8');
    await tester.enterText(find.byType(TextFormField).at(1), '-31.9, 115.82');
    await tester.ensureVisible(find.text('Calculate route'));
    await tester.tap(find.text('Calculate route'));
    await tester.pumpAndSettle();
    expect(container.read(routeProvider), isA<RouteSuccess>());
    final geometry = (first.data!['features'] as List).single['geometry'];
    expect(geometry['type'], 'LineString');
    expect(geometry['coordinates'].first, [115.8, -31.9]);
    expect(geometry['coordinates'].last, [115.82, -31.9]);
    expect(first.layers, contains(RouteMapOverlay.lineLayerId));
    expect(first.camera, isNotNull);

    sheet.onBoxSlide!(0.5);
    expect(first.insets!.bottom, closeTo(115.5, 0.001));
    sheet.onBoxSlide!(1);
    expect(first.insets!.bottom, closeTo(195, 0.001));
    container.read(selectedIndexProvider.notifier).state = 4;
    (container.read(mapThemeProvider.notifier) as _Theme).change();
    await tester.pump();
    widget = tester.widget<MapLibreMap>(find.byType(MapLibreMap));
    final replacement = _Map();
    widget.onMapCreated!(replacement);
    await tester.pump();
    widget.onStyleLoadedCallback!();
    await tester.pumpAndSettle();
    expect(replacement.insets!.bottom, closeTo(195, 0.001));
    expect((replacement.data!['features'] as List), hasLength(1));
    expect((replacement.camera!.toJson() as List).last, closeTo(211, 0.001));
    expect(replacement.events.indexOf('insets'),
        lessThan(replacement.events.indexOf('frame')));

    await tester.ensureVisible(find.text('Clear route'));
    await tester.tap(find.text('Clear route'));
    await tester.pumpAndSettle();
    expect(container.read(routeProvider), isA<RouteIdle>());
    expect(replacement.data!['features'], isEmpty);

    container.invalidate(mapThemeProvider);
    await tester.pump();
    widget = tester.widget<MapLibreMap>(find.byType(MapLibreMap));
    final clearedStyle = _Map();
    widget.onMapCreated!(clearedStyle);
    await tester.pump();
    widget.onStyleLoadedCallback!();
    await tester.pumpAndSettle();
    expect(clearedStyle.data!['features'], isEmpty);
    expect(clearedStyle.camera, isNull);
    expect(platformsCreated, 3);
  });
}
