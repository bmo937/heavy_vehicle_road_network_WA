import '../../domain/road_graph.dart';
import 'main_roads_network_load_result.dart';

/// A compiled [RoadGraph] with the source contract of the data it came from.
///
/// Exact coordinate identity is only meaningful within [sourceContract]'s CRS
/// and datum-transformation contract.
class MainRoadsRoadGraphResult {
  const MainRoadsRoadGraphResult({
    required this.graph,
    required this.sourceContract,
    required this.pageCount,
    required this.sourceFeatureCount,
  });

  final RoadGraph graph;
  final MainRoadsNetworkSourceContract sourceContract;
  final int pageCount;

  /// Number of source features compiled into [graph].
  final int sourceFeatureCount;
}
