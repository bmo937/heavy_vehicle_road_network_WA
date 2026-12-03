import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/application/state/association_diagnostic_providers.dart';
import 'package:roads_map/features/navigation/application/state/association_diagnostic_state.dart';
import 'package:roads_map/features/navigation/application/state/navigation_data_providers.dart';
import 'package:roads_map/features/navigation/application/state/navigation_data_state.dart';
import 'package:roads_map/features/navigation/source/main_roads/exact_topology_road_graph_compiler.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_association_diagnostics.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_loader.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_parser.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_road_graph_loader.dart';
import 'package:roads_map/features/navigation/source/main_roads/navigation_network_data.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';
import 'package:roads_map/providers/network_selection_provider.riverpod.dart';

import '../navigation_data/navigation_data_test_support.dart'
    show
        ControlledSource,
        FakeMainRoadsService,
        buildRepository,
        buildSource,
        fakeRoads,
        fakeSources,
        loadRealCatalogue,
        settle;
import '../source/main_roads/main_roads_association_diagnostics_test.dart'
    show Fixture;
import '../source/main_roads/tandem_drive_test_support.dart' show c, feature;

class FakeNavigation extends NavigationDataController {
  final selections = <int>[];

  @override
  NavigationDataState build() => const NavigationDataIdle();

  void emit(NavigationDataState value) => state = value;

  @override
  Future<void> select(TandemDriveNetwork network) async {
    selections.add(network.number);
    state = NavigationDataLoading(network);
  }
}

class FakeSelection extends NetworkLayerSelection {
  @override
  String? build() => null;

  void emit(String? value) => state = value;
}

MainRoadsAssociationReport report(
  NavigationNetworkData data, {
  List<String> limitations = const [],
}) =>
    MainRoadsAssociationReport(
      data: data,
      graph: Fixture(network: data.network.number).graph,
      features: const [],
      limitations: limitations,
    );

void main() {
  late ProviderContainer container;
  late FakeNavigation navigation;

  void create({AssociationAnalysis? analysis, bool selection = false}) {
    navigation = FakeNavigation();
    container = ProviderContainer(overrides: [
      navigationDataProvider.overrideWith(() => navigation),
      if (analysis != null)
        associationAnalysisProvider.overrideWithValue(analysis),
      if (selection)
        networkLayerSelectionProvider.overrideWith(FakeSelection.new),
    ]);
    addTearDown(container.dispose);
  }

  Future<AssociationDiagnosticsLimited> nextLimited(
    ProviderListenable<AssociationDiagnosticsState> provider,
  ) {
    final result = Completer<AssociationDiagnosticsLimited>();
    final subscription = container.listen(provider, (_, state) {
      if (state is AssociationDiagnosticsLimited && !result.isCompleted) {
        result.complete(state);
      }
    });
    addTearDown(subscription.close);
    return result.future;
  }

  test('production analysis compiles exact roads and remains routing-inert',
      () async {
    final data = Fixture(network: 2, bridges: [
      feature({}, coordinates: [115.0005, -32])
    ]).data;
    final result = await analyzeNavigationAssociations(data);
    expect(result.data, same(data));
    expect(result.graph.sourceSnapshot, same(data.roads));
    expect(
        ExactTopologyRoadGraphCompiler.compiledFrom(result.graph, data.roads),
        isTrue);
    expect(result.graph.constraints.isEmpty, isTrue);
    expect(result.features.single.outcome, AssociationOutcome.unique);
    expect(result.limitations, isNotEmpty);
    final rechecked =
        const MainRoadsAssociationAnalyzer().analyze(data, result.graph);
    expect(rechecked.features.single.outcome, AssociationOutcome.unique);
  });

  test('worker compilation failure reaches diagnostic state', () async {
    create();
    final completed = Completer<AssociationDiagnosticsFailure>();
    final sub = container.listen(associationDiagnosticsProvider, (_, next) {
      if (next is AssociationDiagnosticsFailure && !completed.isCompleted) {
        completed.complete(next);
      }
    });
    addTearDown(sub.close);
    final original = Fixture(network: 2).data;
    final roads = original.roads;
    final invalid = NavigationNetworkData(
      key: original.key,
      roads: MainRoadsNetworkLoadResult(
        segments: [roads.segments.first, roads.segments.first],
        pageCount: roads.pageCount,
        expectedFeatureCount: 2,
        retrievedFeatureCount: 2,
        sourceContract: roads.sourceContract,
      ),
      constraintSources: original.constraintSources,
      loadedAt: original.loadedAt,
    );
    navigation.emit(NavigationDataReady(invalid));
    final failure = await completed.future;
    expect(failure.network.number, 2);
    expect(failure.error, isA<ArgumentError>());
    expect(failure.stackTrace.toString(), isNotEmpty);
  });

  test('candidate analysis leaves routes and paths unchanged', () async {
    final data = Fixture(network: 2, bridges: [
      feature({}, coordinates: [115.0005, -32])
    ], intersections: [
      feature({}, coordinates: [115.001, -32])
    ]).data;
    final graph = compileLoadResult(data.roads).graph;
    final engine = RoutingEngine(graph);
    final request = RouteRequest(
      start: c(115, -32),
      destination: c(115.002, -32),
    );
    final before = engine.route(request);
    final diagnostics =
        const MainRoadsAssociationAnalyzer().analyze(data, graph);
    expect(diagnostics.count(AssociationOutcome.unique), 2);
    final after = engine.route(request);
    final fromProduction =
        RoutingEngine((await analyzeNavigationAssociations(data)).graph)
            .route(request);
    expect(before.edges.map((e) => e.id), ['a:p0:v0-1:f', 'b:p0:v0-1:f']);
    for (final route in [after, fromProduction]) {
      expect(route.edges.map((e) => e.id), before.edges.map((e) => e.id));
      expect(route.geometry.map((p) => (p.longitude, p.latitude)),
          before.geometry.map((p) => (p.longitude, p.latitude)));
      expect(route.distanceMetres, before.distanceMetres);
      expect(route.cost, before.cost);
    }
    expect(graph.constraints.isEmpty, isTrue);
  });

  test('idle, load, refresh and switch discard old reports', () async {
    final calls = <Completer<MainRoadsAssociationReport>>[];
    final inputs = <NavigationNetworkData>[];
    create(analysis: (data) {
      inputs.add(data);
      final completer = Completer<MainRoadsAssociationReport>();
      calls.add(completer);
      return completer.future;
    });
    final subscription = container.listen(
        associationDiagnosticsProvider, (previous, next) {},
        fireImmediately: true);
    addTearDown(subscription.close);
    expect(subscription.read(), isA<AssociationDiagnosticsIdle>());
    final three = Fixture(network: 3).data;
    final four = Fixture(network: 4).data;
    navigation.emit(NavigationDataLoading(three.network));
    expect(
        (subscription.read() as AssociationDiagnosticsLoading).network.number,
        3);
    navigation.emit(NavigationDataReady(three));
    await settle();
    calls[0].complete(report(three));
    await settle();
    expect((subscription.read() as AssociationDiagnosticsReady).report.data,
        same(three));

    navigation.emit(NavigationDataLoading(three.network));
    expect(subscription.read(), isA<AssociationDiagnosticsLoading>());
    final refreshed = Fixture(network: 3).data;
    navigation.emit(NavigationDataReady(refreshed));
    await settle();
    calls[1].complete(report(refreshed, limitations: ['limited']));
    await settle();
    expect((subscription.read() as AssociationDiagnosticsLimited).report.data,
        same(refreshed));

    navigation.emit(NavigationDataLoading(four.network));
    expect(
        (subscription.read() as AssociationDiagnosticsLoading).network.number,
        4);
    navigation.emit(NavigationDataReady(four));
    await settle();
    calls[2].complete(report(four));
    await settle();
    expect((subscription.read() as AssociationDiagnosticsReady).report.data,
        same(four));
    expect(inputs, [three, refreshed, four]);
  });

  test('superseded analysis completion and error cannot replace current state',
      () async {
    final calls = <Completer<MainRoadsAssociationReport>>[];
    create(analysis: (_) {
      final result = Completer<MainRoadsAssociationReport>();
      calls.add(result);
      return result.future;
    });
    final sub = container.listen(associationDiagnosticsProvider, (_, __) {});
    addTearDown(sub.close);
    final one = Fixture(network: 1).data;
    final two = Fixture(network: 2).data;
    final three = Fixture(network: 3).data;
    navigation.emit(NavigationDataReady(one));
    await settle();
    navigation.emit(NavigationDataReady(two));
    await settle();
    navigation.emit(NavigationDataReady(three));
    await settle();
    calls[2].complete(report(three));
    await settle();
    calls[0].complete(report(one));
    calls[1].completeError(StateError('stale'));
    await settle();
    expect(
        (sub.read() as AssociationDiagnosticsReady).report.data, same(three));
  });

  test('selected diagnostics ignore late success and failure after refresh',
      () async {
    final calls = <Completer<MainRoadsAssociationReport>>[];
    final inputs = <NavigationNetworkData>[];
    create(
        selection: true,
        analysis: (data) {
          inputs.add(data);
          final result = Completer<MainRoadsAssociationReport>();
          calls.add(result);
          return result.future;
        });
    final states = <AssociationDiagnosticsState>[];
    final sub = container.listen(
        selectedAssociationDiagnosticsProvider, (_, next) => states.add(next));
    addTearDown(sub.close);
    final selection =
        container.read(networkLayerSelectionProvider.notifier) as FakeSelection;
    final olderNetwork = Fixture(network: 2).data;
    final olderSnapshot = Fixture(network: 3).data;
    final currentSnapshot = Fixture(network: 3).data;

    selection.emit('Tandem Drive Network 2');
    await settle();
    navigation.emit(NavigationDataReady(olderNetwork));
    await settle();
    selection.emit('Tandem Drive Network 3');
    await settle();
    navigation.emit(NavigationDataReady(olderSnapshot));
    await settle();
    navigation.emit(NavigationDataLoading(currentSnapshot.network));
    navigation.emit(NavigationDataReady(currentSnapshot));
    await settle();
    expect(inputs, [olderNetwork, olderSnapshot, currentSnapshot]);

    calls[2].complete(report(currentSnapshot));
    await settle();
    final current = sub.read();
    expect((current as AssociationDiagnosticsReady).report.data,
        same(currentSnapshot));
    final stateCount = states.length;
    calls[0].complete(report(olderNetwork));
    await settle();
    expect(sub.read(), same(current));
    expect(states, hasLength(stateCount));
    calls[1].completeError(StateError('stale snapshot'));
    await settle();
    expect(sub.read(), same(current));
    expect(states, hasLength(stateCount));
  });

  test('source and analysis failures preserve error and recover', () async {
    final error = StateError('analysis');
    final trace = StackTrace.current;
    var fail = true;
    create(analysis: (data) async {
      if (fail) Error.throwWithStackTrace(error, trace);
      return report(data);
    });
    final sub = container.listen(associationDiagnosticsProvider, (_, __) {});
    addTearDown(sub.close);
    final data = Fixture(network: 3).data;
    final sourceError = StateError('retrieval');
    navigation.emit(NavigationDataFailure(data.network, sourceError, trace));
    final sourceFailure = sub.read() as AssociationDiagnosticsFailure;
    expect(sourceFailure.error, same(sourceError));
    expect(sourceFailure.stackTrace, same(trace));
    navigation.emit(NavigationDataReady(data));
    await settle();
    final analysisFailure = sub.read() as AssociationDiagnosticsFailure;
    expect(analysisFailure.error, same(error));
    expect(analysisFailure.stackTrace, same(trace));
    fail = false;
    navigation.emit(NavigationDataLoading(data.network));
    navigation.emit(NavigationDataReady(data));
    await settle();
    expect(sub.read(), isA<AssociationDiagnosticsReady>());
  });

  test('empty collections with source mismatch still produce limited report',
      () async {
    create();
    final sub = container.listen(associationDiagnosticsProvider, (_, __) {});
    addTearDown(sub.close);
    final data = Fixture(network: 2, badBridgeCrs: true).data;
    final completed = nextLimited(associationDiagnosticsProvider);
    navigation.emit(NavigationDataReady(data));
    final limited = await completed;
    expect(limited.report.features, isEmpty);
    expect(limited.report.limitations,
        contains(contains('bridges source provenance')));
  });

  test('network 1 limitation is retained by the application state', () async {
    create();
    final sub = container.listen(associationDiagnosticsProvider, (_, __) {});
    addTearDown(sub.close);
    final completed = nextLimited(associationDiagnosticsProvider);
    navigation.emit(NavigationDataReady(Fixture(network: 1).data));
    final limited = await completed;
    expect(
        limited.report.limitations, contains(contains('Network 1 requires')));
  });

  test('disposing with analysis pending ignores its late failure', () async {
    final pending = Completer<MainRoadsAssociationReport>();
    create(analysis: (_) => pending.future);
    final sub = container.listen(associationDiagnosticsProvider, (_, __) {});
    navigation.emit(NavigationDataReady(Fixture(network: 2).data));
    await settle();
    sub.close();
    container.dispose();
    pending.completeError(StateError('late'));
    await settle();
  });

  test('report for a different retrieval is rejected', () async {
    final other = Fixture(network: 3).data;
    create(analysis: (_) async => report(other));
    final sub = container.listen(associationDiagnosticsProvider, (_, __) {});
    addTearDown(sub.close);
    navigation.emit(NavigationDataReady(Fixture(network: 3).data));
    await settle();
    expect(
        (sub.read() as AssociationDiagnosticsFailure).error, isA<StateError>());
  });

  test('selection adapter is opt-in, clears and reports unsupported families',
      () async {
    create(selection: true);
    final sub =
        container.listen(selectedAssociationDiagnosticsProvider, (_, __) {});
    addTearDown(sub.close);
    final selection =
        container.read(networkLayerSelectionProvider.notifier) as FakeSelection;
    expect(sub.read(), isA<AssociationDiagnosticsIdle>());
    selection.emit('Tandem Drive Network 3');
    await settle();
    expect(navigation.selections, [3]);
    expect((sub.read() as AssociationDiagnosticsLoading).network.number, 3);
    final data = Fixture(network: 3).data;
    final completed = nextLimited(selectedAssociationDiagnosticsProvider);
    navigation.emit(NavigationDataReady(data));
    await completed;
    expect(sub.read(), isA<AssociationDiagnosticsLimited>());

    selection.emit('RAV Network 3');
    expect((sub.read() as AssociationDiagnosticsUnsupported).selection,
        'RAV Network 3');
    navigation.emit(NavigationDataReady(data));
    await settle();
    expect(sub.read(), isA<AssociationDiagnosticsUnsupported>());
    selection.emit(null);
    expect(sub.read(), isA<AssociationDiagnosticsIdle>());
    selection.emit('Tandem Drive Network 10');
    await settle();
    expect(navigation.selections, [3, 10]);
    expect((sub.read() as AssociationDiagnosticsLoading).network.number, 10);
    selection.emit('Tandem Drive Network 11');
    expect(sub.read(), isA<AssociationDiagnosticsUnsupported>());
  });

  test('selection changes before queued request supersede it', () async {
    create(selection: true);
    final sub =
        container.listen(selectedAssociationDiagnosticsProvider, (_, __) {});
    addTearDown(sub.close);
    final selection =
        container.read(networkLayerSelectionProvider.notifier) as FakeSelection;
    selection.emit('Tandem Drive Network 3');
    selection.emit('Tandem Drive Network 4');
    await settle();
    expect(navigation.selections, [4]);
    navigation.emit(NavigationDataReady(Fixture(network: 3).data));
    await settle();
    expect((sub.read() as AssociationDiagnosticsLoading).network.number, 4);
    selection.emit(null);
    await settle();
    expect(sub.read(), isA<AssociationDiagnosticsIdle>());
  });

  test('selected adapter drives real navigation retrieval and refresh',
      () async {
    final catalogue = loadRealCatalogue();
    final source = ControlledSource(
      buildSource(FakeMainRoadsService(catalogue), catalogue),
    );
    container = ProviderContainer(overrides: [
      navigationDataRepositoryProvider.overrideWith(
        (ref) async => buildRepository(source),
      ),
      networkLayerSelectionProvider.overrideWith(FakeSelection.new),
    ]);
    addTearDown(container.dispose);
    var completed = Completer<AssociationDiagnosticsLimited>();
    final sub =
        container.listen(selectedAssociationDiagnosticsProvider, (_, next) {
      if (next is AssociationDiagnosticsLimited && !completed.isCompleted) {
        completed.complete(next);
      }
    });
    addTearDown(sub.close);
    final selection =
        container.read(networkLayerSelectionProvider.notifier) as FakeSelection;
    selection.emit('Tandem Drive Network 3');
    await settle();
    source.roadCalls[0].complete(fakeRoads('first'));
    await settle();
    source.sourceCalls[0].done.complete(fakeSources('first'));
    final first = (await completed.future).report.data;
    expect(first.network.number, 3);

    final refresh = container.read(navigationDataProvider.notifier).refresh();
    expect(sub.read(), isA<AssociationDiagnosticsLoading>());
    completed = Completer<AssociationDiagnosticsLimited>();
    await settle();
    source.roadCalls[1].complete(fakeRoads('refreshed'));
    await settle();
    source.sourceCalls[1].done.complete(fakeSources('refreshed'));
    await refresh;
    final refreshed = (await completed.future).report.data;
    expect(refreshed, isNot(same(first)));
    expect(refreshed.roads.sourceContract.layerName, 'refreshed');
  });

  test('identity failure propagates through retrieval to selected diagnostics',
      () async {
    final catalogue = loadRealCatalogue();
    final source = ControlledSource(
      buildSource(FakeMainRoadsService(catalogue), catalogue),
    );
    container = ProviderContainer(overrides: [
      navigationDataRepositoryProvider.overrideWith(
        (ref) async => buildRepository(source),
      ),
      networkLayerSelectionProvider.overrideWith(FakeSelection.new),
    ]);
    addTearDown(container.dispose);
    final completed = Completer<AssociationDiagnosticsFailure>();
    final sub =
        container.listen(selectedAssociationDiagnosticsProvider, (_, next) {
      if (next is AssociationDiagnosticsFailure && !completed.isCompleted) {
        completed.complete(next);
      }
    });
    addTearDown(sub.close);
    final selection =
        container.read(networkLayerSelectionProvider.notifier) as FakeSelection;
    selection.emit('Tandem Drive Network 3');
    await settle();
    final error = MainRoadsNetworkIdentityException(
      Fixture(network: 3).data.roads.sourceContract,
      const MainRoadsParseException(
        problem: 'missing or empty GlobalID',
        featureIndex: 0,
        field: 'properties.GlobalID',
      ),
    );
    source.roadCalls.single.completeError(error);
    final failure = await completed.future;
    expect(failure.error, same(error));
    expect(
        (failure.error as MainRoadsNetworkIdentityException)
            .sourceContract
            .layerId,
        78);
    expect(source.sourceCalls, isEmpty);
  });
}
