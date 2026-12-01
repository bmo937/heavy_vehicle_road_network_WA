import 'exact_topology_road_graph_compiler.dart';
import 'main_roads_network_load_result.dart';
import 'main_roads_network_loader.dart';
import 'main_roads_road_graph_result.dart';
import 'tandem_drive_graph_constraints.dart';

/// Loads Main Roads layer 78 and compiles it with exact-topology semantics.
///
/// Compilation only happens after [MainRoadsNetworkLoader.load] has returned
/// successfully. Retrieval, CRS and parse failures propagate unchanged and
/// never yield a partial or empty graph.
class MainRoadsRoadGraphLoader {
  const MainRoadsRoadGraphLoader({
    required this.loader,
    this.compiler = const ExactTopologyRoadGraphCompiler(),
  });

  final MainRoadsNetworkLoader loader;
  final ExactTopologyRoadGraphCompiler compiler;

  Future<MainRoadsRoadGraphResult> load({
    TandemDriveGraphConstraints? constraints,
  }) async =>
      compileLoadResult(
        await loader.load(),
        compiler: compiler,
        constraints: constraints,
      );
}

/// Compiles an already-successful [loadResult], retaining its source contract.
MainRoadsRoadGraphResult compileLoadResult(
  MainRoadsNetworkLoadResult loadResult, {
  ExactTopologyRoadGraphCompiler compiler =
      const ExactTopologyRoadGraphCompiler(),
  TandemDriveGraphConstraints? constraints,
}) {
  if (constraints != null &&
      !constraints.matchesRoadContract(loadResult.sourceContract)) {
    throw ArgumentError('Conflicting road source contract');
  }
  return MainRoadsRoadGraphResult(
    graph: compiler.compile(loadResult.segments, constraints: constraints),
    sourceContract: loadResult.sourceContract,
    pageCount: loadResult.pageCount,
    sourceFeatureCount: loadResult.segments.length,
  );
}
