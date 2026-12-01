import 'main_roads_network_load_result.dart';
import 'main_roads_network_loader.dart';
import 'tandem_drive_constraints.dart';
import 'tandem_drive_network.dart';

const List<(int, int)> tandemDriveConstraintLayerPairs = [
  (29, 30),
  (34, 35),
  (39, 40),
  (44, 45),
  (49, 50),
  (54, 55),
  (59, 60),
  (64, 65),
  (69, 70),
  (74, 75),
];

String tandemDriveConstraintLayerName(
  int network, {
  required bool intersection,
}) =>
    'Tandem Drive Network $network '
    '${intersection ? 'Intersections' : 'Bridges'}';

/// Loads and compiles the authoritative Main Roads Tandem Drive constraint
/// layers for networks 1–10.
class MainRoadsTandemDriveConstraintLoader {
  const MainRoadsTandemDriveConstraintLoader({
    required this.loader,
    this.compiler = const TandemDriveConstraintCompiler(),
  });

  final MainRoadsNetworkLoader loader;
  final TandemDriveConstraintCompiler compiler;

  Future<MainRoadsTandemDriveConstraintResult> load() async {
    final bridgeBatches = <TandemDriveConstraintBatch>[];
    final intersectionBatches = <TandemDriveConstraintBatch>[];

    for (var index = 0;
        index < tandemDriveConstraintLayerPairs.length;
        index++) {
      final network = TandemDriveNetwork(index + 1);
      final layers = tandemDriveConstraintLayerPairs[index];
      final bridgeLoad = await loader.loadFeatureCollection(
        layerId: layers.$1,
        layerName: tandemDriveConstraintLayerName(
          network.number,
          intersection: false,
        ),
        geometryType: 'esriGeometryPoint',
      );
      final intersectionLoad = await loader.loadFeatureCollection(
        layerId: layers.$2,
        layerName: tandemDriveConstraintLayerName(
          network.number,
          intersection: true,
        ),
        geometryType: 'esriGeometryPoint',
      );

      bridgeBatches.add(
        TandemDriveConstraintBatch(
          network: network,
          sourceContract: bridgeLoad.sourceContract,
          featureCollection: bridgeLoad.featureCollection,
        ),
      );
      intersectionBatches.add(
        TandemDriveConstraintBatch(
          network: network,
          sourceContract: intersectionLoad.sourceContract,
          featureCollection: intersectionLoad.featureCollection,
        ),
      );
    }

    final constraints = compiler.compile(
      bridges: bridgeBatches,
      intersections: intersectionBatches,
    );
    return MainRoadsTandemDriveConstraintResult._(
      constraints: constraints,
      sourceContracts: [
        for (var index = 0; index < bridgeBatches.length; index++) ...[
          bridgeBatches[index].sourceContract,
          intersectionBatches[index].sourceContract,
        ],
      ],
    );
  }
}

/// Immutable compiled constraints and contracts for all 20 source layers.
class MainRoadsTandemDriveConstraintResult {
  MainRoadsTandemDriveConstraintResult._({
    required this.constraints,
    required Iterable<MainRoadsNetworkSourceContract> sourceContracts,
  }) : sourceContracts = List.unmodifiable(sourceContracts);

  final TandemDriveConstraints constraints;

  /// Includes successfully retrieved empty layers as well as layers with data.
  final List<MainRoadsNetworkSourceContract> sourceContracts;
}
