import 'main_roads_network_load_result.dart';
import 'main_roads_network_loader.dart';
import 'tandem_drive_constraints.dart';
import 'tandem_drive_network.dart';

const List<_TandemDriveConstraintLayers> _constraintLayers = [
  _TandemDriveConstraintLayers(29, 30),
  _TandemDriveConstraintLayers(34, 35),
  _TandemDriveConstraintLayers(39, 40),
  _TandemDriveConstraintLayers(44, 45),
  _TandemDriveConstraintLayers(49, 50),
  _TandemDriveConstraintLayers(54, 55),
  _TandemDriveConstraintLayers(59, 60),
  _TandemDriveConstraintLayers(64, 65),
  _TandemDriveConstraintLayers(69, 70),
  _TandemDriveConstraintLayers(74, 75),
];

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

    for (var index = 0; index < _constraintLayers.length; index++) {
      final network = TandemDriveNetwork(index + 1);
      final layers = _constraintLayers[index];
      final bridgeName = 'Tandem Drive Network ${network.number} Bridges';
      final intersectionName =
          'Tandem Drive Network ${network.number} Intersections';
      final bridgeLoad = await loader.loadFeatureCollection(
        layerId: layers.bridgeId,
        layerName: bridgeName,
        geometryType: 'esriGeometryPoint',
      );
      final intersectionLoad = await loader.loadFeatureCollection(
        layerId: layers.intersectionId,
        layerName: intersectionName,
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

class _TandemDriveConstraintLayers {
  const _TandemDriveConstraintLayers(this.bridgeId, this.intersectionId);

  final int bridgeId;
  final int intersectionId;
}
