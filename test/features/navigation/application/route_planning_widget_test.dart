import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/application/state/route_state.dart';
import 'package:roads_map/features/navigation/application/state/routing_providers.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/features/navigation/domain/routing/route_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_road_graph_result.dart';
import 'package:roads_map/widgets/navigation_widget/route_planning_widget.dart';

import '../routing/routing_test_support.dart';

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

class _ThrowingEngine extends Fake implements RoutingEngine {
  int calls = 0;

  @override
  RouteResult route(RouteRequest request) {
    calls++;
    throw StateError('unexpected');
  }
}

Future<void> _enterEndpoints(WidgetTester tester,
    {String destination = '-31.9, 115.82'}) async {
  await tester.enterText(find.byType(TextFormField).at(0), '-31.9, 115.8');
  await tester.enterText(find.byType(TextFormField).at(1), destination);
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pump();
}

void main() {
  testWidgets('submits actual endpoints, displays result and clears it',
      (tester) async {
    final container = ProviderContainer(overrides: [
      roadGraphSourceProvider.overrideWithValue(() async => _graph()),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: RoutePlanningWidget())),
    ));
    await tester.pump();
    await _enterEndpoints(tester);
    await _tap(tester, 'Calculate route');
    expect(container.read(routeProvider), isA<RouteCalculating>());
    expect(find.text('Calculating route…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 50));
    final success = container.read(routeProvider) as RouteSuccess;
    expect(success.result.request.start, east(0));
    expect(success.result.request.destination, east(2));
    expect(success.result.geometry, isNotEmpty);
    expect(find.textContaining('Route distance:'), findsOneWidget);
    await _tap(tester, 'Clear route');
    expect(container.read(routeProvider), isA<RouteIdle>());
    expect(find.textContaining('Route distance:'), findsNothing);
  });

  testWidgets('validates input and displays typed routing failure',
      (tester) async {
    final container = ProviderContainer(overrides: [
      roadGraphSourceProvider.overrideWithValue(() async => _graph()),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: RoutePlanningWidget())),
    ));
    await tester.pump();
    await _enterEndpoints(tester, destination: 'NaN, 115');
    await _tap(tester, 'Calculate route');
    expect(find.text('Enter valid latitude, longitude'), findsOneWidget);
    expect(container.read(routeProvider), isA<RouteIdle>());
    await tester.enterText(find.byType(TextFormField).at(1), '-30, 115.82');
    await _tap(tester, 'Calculate route');
    await tester.pump(const Duration(milliseconds: 50));
    expect(container.read(routeProvider), isA<RouteFailure>());
    expect(find.textContaining('Route failed ('), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    await _tap(tester, 'Try again');
    await tester.pump(const Duration(milliseconds: 50));
    expect(container.read(routeProvider), isA<RouteFailure>());
    await tester.enterText(find.byType(TextFormField).at(1), '-31.9, 115.82');
    expect(container.read(routeProvider), isA<RouteIdle>());
  });

  testWidgets('graph unavailable can reload and then calculate',
      (tester) async {
    final gate = Completer<MainRoadsRoadGraphResult>();
    var attempts = 0;
    final container = ProviderContainer(overrides: [
      roadGraphSourceProvider.overrideWithValue(() {
        attempts++;
        if (attempts == 1) return gate.future;
        return Future.value(_graph());
      }),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: RoutePlanningWidget())),
    ));
    await tester.pump();
    expect(find.text('Loading road graph…'), findsOneWidget);
    await _enterEndpoints(tester);
    await _tap(tester, 'Calculate route');
    expect(container.read(routeProvider), isA<RouteGraphUnavailable>());
    expect(find.textContaining('Roads are still loading'), findsOneWidget);
    gate.completeError(StateError('offline'));
    await tester.pump();
    expect(find.text('Road graph could not be loaded.'), findsOneWidget);
    await _tap(tester, 'Retry loading roads');
    await tester.pump();
    expect(attempts, 2);
    await _tap(tester, 'Calculate route');
    await tester.pump(const Duration(milliseconds: 50));
    expect(container.read(routeProvider), isA<RouteSuccess>());
  });

  testWidgets('unexpected errors offer retry', (tester) async {
    final engine = _ThrowingEngine();
    final container = ProviderContainer(overrides: [
      roadGraphSourceProvider.overrideWithValue(() async => _graph()),
      routingEngineFactoryProvider.overrideWithValue((_) => engine),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: RoutePlanningWidget())),
    ));
    await tester.pump();
    await _enterEndpoints(tester);
    await _tap(tester, 'Calculate route');
    await tester.pump(const Duration(milliseconds: 50));
    expect(container.read(routeProvider), isA<RouteUnexpectedError>());
    expect(find.text('Route calculation failed unexpectedly.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    await _tap(tester, 'Try again');
    await tester.pump(const Duration(milliseconds: 50));
    expect(engine.calls, 2);
  });
}
