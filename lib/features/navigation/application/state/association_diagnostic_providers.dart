import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/network_selection_provider.riverpod.dart';
import '../../source/main_roads/exact_topology_road_graph_compiler.dart';
import '../../source/main_roads/main_roads_association_diagnostics.dart';
import '../../source/main_roads/navigation_network_data.dart';
import '../../source/main_roads/tandem_drive_network.dart';
import 'association_diagnostic_state.dart';
import 'navigation_data_providers.dart';
import 'navigation_data_state.dart';

typedef AssociationAnalysis = Future<MainRoadsAssociationReport> Function(
  NavigationNetworkData data,
);

/// Compiles the exact retrieved road snapshot without routing constraints.
/// The report contains both the original data and the compiled graph.
Future<MainRoadsAssociationReport> analyzeNavigationAssociations(
  NavigationNetworkData data,
) async {
  final result = await compute(_analyzeNavigationAssociations, data);
  return MainRoadsAssociationReport(
    data: data,
    graph: result.compiled.rebindTo(data.roads),
    features: result.report.features,
    limitations: result.report.limitations,
  );
}

({CompiledRoadGraphTransfer compiled, MainRoadsAssociationReport report})
    _analyzeNavigationAssociations(NavigationNetworkData data) {
  final compiled =
      const ExactTopologyRoadGraphCompiler().compileForTransfer(data.roads);
  final report =
      const MainRoadsAssociationAnalyzer().analyze(data, compiled.graph);
  return (compiled: compiled, report: report);
}

/// Override to control asynchronous analysis, including in deterministic tests.
final associationAnalysisProvider = Provider<AssociationAnalysis>(
  (ref) => analyzeNavigationAssociations,
);

/// Follows [navigationDataProvider]; it does not initiate a network selection.
final associationDiagnosticsProvider = NotifierProvider<
    AssociationDiagnosticsController,
    AssociationDiagnosticsState>(AssociationDiagnosticsController.new);

class AssociationDiagnosticsController
    extends Notifier<AssociationDiagnosticsState> {
  var _generation = 0;
  var _disposed = false;

  @override
  AssociationDiagnosticsState build() {
    final generation = ++_generation;
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _generation++;
    });
    final navigation = ref.watch(navigationDataProvider);
    if (navigation is NavigationDataIdle) {
      return const AssociationDiagnosticsIdle();
    }
    if (navigation is NavigationDataLoading) {
      return AssociationDiagnosticsLoading(navigation.network);
    }
    if (navigation is NavigationDataFailure) {
      return AssociationDiagnosticsFailure(
        navigation.network,
        navigation.error,
        navigation.stackTrace,
      );
    }
    final ready = navigation as NavigationDataReady;
    final analyze = ref.watch(associationAnalysisProvider);
    unawaited(_analyze(ready, analyze, generation));
    return AssociationDiagnosticsLoading(ready.network);
  }

  Future<void> _analyze(
    NavigationDataReady navigation,
    AssociationAnalysis analyze,
    int generation,
  ) async {
    await Future<void>.microtask(() {});
    bool current() =>
        !_disposed &&
        generation == _generation &&
        identical(ref.read(navigationDataProvider), navigation);
    if (!current()) return;
    try {
      final report = await analyze(navigation.data);
      if (!current()) return;
      if (!identical(report.data, navigation.data)) {
        throw StateError('Analysis report does not match the selected data');
      }
      state = report.limitations.isNotEmpty ||
              report.features.any((feature) =>
                  feature.outcome == AssociationOutcome.provenanceMismatch ||
                  feature.outcome == AssociationOutcome.incompatible)
          ? AssociationDiagnosticsLimited(report)
          : AssociationDiagnosticsReady(report);
    } catch (error, stackTrace) {
      if (!current()) return;
      state =
          AssociationDiagnosticsFailure(navigation.network, error, stackTrace);
    }
  }
}

/// Opt-in bridge from the application's layer selection to diagnostics.
///
/// Null clears the visible diagnostics; unsupported families are explicit.
/// It does not clear the shared navigation cache or cancel its retrievals.
final selectedAssociationDiagnosticsProvider = NotifierProvider<
    SelectedAssociationDiagnosticsController, AssociationDiagnosticsState>(
  SelectedAssociationDiagnosticsController.new,
);

class SelectedAssociationDiagnosticsController
    extends Notifier<AssociationDiagnosticsState> {
  String? _selection;
  var _generation = 0;
  var _disposed = false;
  var _selectionStarted = false;

  @override
  AssociationDiagnosticsState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _generation++;
    });
    _selection = ref.read(networkLayerSelectionProvider);
    ref.listen<String?>(networkLayerSelectionProvider, (_, selection) {
      _selection = selection;
      state = _startSelection(selection);
    });
    ref.listen<AssociationDiagnosticsState>(associationDiagnosticsProvider,
        (_, diagnostics) {
      state = _visible(_selection, diagnostics);
    });
    return _startSelection(_selection);
  }

  AssociationDiagnosticsState _startSelection(String? selection) {
    final generation = ++_generation;
    _selectionStarted = false;
    if (selection == null) return const AssociationDiagnosticsIdle();
    final network = _parseNetwork(selection);
    if (network == null) return AssociationDiagnosticsUnsupported(selection);
    unawaited(Future<void>.microtask(() {
      if (_disposed || generation != _generation) return;
      _selectionStarted = true;
      unawaited(ref.read(navigationDataProvider.notifier).select(network));
    }));
    return AssociationDiagnosticsLoading(network);
  }

  AssociationDiagnosticsState _visible(
    String? selection,
    AssociationDiagnosticsState diagnostics,
  ) {
    if (selection == null) return const AssociationDiagnosticsIdle();
    final network = _parseNetwork(selection);
    if (network == null) return AssociationDiagnosticsUnsupported(selection);
    if (!_selectionStarted) return AssociationDiagnosticsLoading(network);
    final int? number = switch (diagnostics) {
      AssociationDiagnosticsLoading(:final network) => network.number,
      AssociationDiagnosticsFailure(:final network) => network.number,
      AssociationDiagnosticsReady(:final report) => report.data.network.number,
      AssociationDiagnosticsLimited(:final report) =>
        report.data.network.number,
      _ => null,
    };
    return number == network.number
        ? diagnostics
        : AssociationDiagnosticsLoading(network);
  }
}

TandemDriveNetwork? _parseNetwork(String value) {
  final match = RegExp(r'^Tandem Drive Network (10|[1-9])$').firstMatch(value);
  return match == null ? null : TandemDriveNetwork(int.parse(match.group(1)!));
}
