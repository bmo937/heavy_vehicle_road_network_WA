import '../../application/routing/routing_engine.dart';
import '../../domain/routing/road_graph_provenance.dart';
import 'main_roads_network_load_result.dart';
import 'main_roads_road_graph_result.dart';

/// Source details of a routed Main Roads graph, carried onto route results.
///
/// The [sourceContract] CRS and datum-transformation contract still governs
/// what exact coordinate identity in the graph means.
class MainRoadsGraphProvenance implements RoadGraphProvenance {
  const MainRoadsGraphProvenance({
    required this.sourceContract,
    required this.pageCount,
    required this.sourceFeatureCount,
  });

  factory MainRoadsGraphProvenance.fromResult(
    MainRoadsRoadGraphResult result,
  ) =>
      MainRoadsGraphProvenance(
        sourceContract: result.sourceContract,
        pageCount: result.pageCount,
        sourceFeatureCount: result.sourceFeatureCount,
      );

  final MainRoadsNetworkSourceContract sourceContract;
  final int pageCount;
  final int sourceFeatureCount;
}

extension MainRoadsRoadGraphRouting on MainRoadsRoadGraphResult {
  /// Builds a reusable routing engine for this graph, retaining its source
  /// contract as provenance.
  RoutingEngine createRoutingEngine() => RoutingEngine(
        graph,
        provenance: MainRoadsGraphProvenance.fromResult(this),
      );
}
