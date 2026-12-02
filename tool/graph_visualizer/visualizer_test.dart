import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/road_node.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_constraints.dart';
import 'package:roads_map/features/navigation/domain/source_coordinate.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_graph_constraints.dart';

import '../graph_visualizer.dart';
import 'visualizer_model.dart';

void main() {
  test('rejects coincident disconnected nodes at either endpoint', () {
    const a = RoadNode(id: 'A', latitude: 0, longitude: 0);
    const b = RoadNode(id: 'B', latitude: 0, longitude: 0.01);
    const c = RoadNode(id: 'C', latitude: 0, longitude: 0);
    const d = RoadNode(id: 'D', latitude: 0.01, longitude: 0);
    const ab =
        RoadEdge(id: 'a', fromNodeId: 'A', toNodeId: 'B', lengthMetres: 1112);
    const cd =
        RoadEdge(id: 'z', fromNodeId: 'C', toNodeId: 'D', lengthMetres: 1112);
    final graph = RoadGraph(
      nodes: [a, b, c, d],
      edges: [ab, ab.reversed(id: 'a-reverse'), cd],
      constraints: RoutingConstraints(validNetworks: {
        tandemDriveFamily: ['1']
      }),
    );
    final engine = RoutingEngine(graph);
    final model = VisualizerModel(graph, engine, synthetic: true);

    // Coordinate-only routing would attach C to A and return the wrong route.
    final misleading = engine.route(RouteRequest(
      start: const SourceCoordinate(latitude: 0, longitude: 0),
      destination: const SourceCoordinate(latitude: 0, longitude: 0.01),
      constraintContext: model.context(1, false),
    ));
    expect(misleading.edges.map((edge) => edge.id), ['a']);
    expect(
      () => model.route(c, b, 1, false),
      throwsA(isA<StateError>().having(
        (error) => error.message,
        'message',
        allOf(contains('Ambiguous snap'), contains('start node C'),
            contains('node A')),
      )),
    );
    expect(
      () => model.route(b, c, 1, false),
      throwsA(isA<StateError>().having(
        (error) => error.message,
        'message',
        allOf(contains('Ambiguous snap'), contains('destination node C'),
            contains('node A')),
      )),
    );
    expect(model.route(a, b, 1, false).edges.map((edge) => edge.id), ['a']);
  });

  test('rejects a selected node snapped to unrelated edge interior', () {
    const a = RoadNode(id: 'A', latitude: 0, longitude: 0);
    const b = RoadNode(id: 'B', latitude: 0, longitude: 0.02);
    const c = RoadNode(id: 'C', latitude: 0, longitude: 0.01);
    const d = RoadNode(id: 'D', latitude: 0.01, longitude: 0.01);
    final graph = RoadGraph(
      nodes: [a, b, c, d],
      edges: const [
        RoadEdge(id: 'a', fromNodeId: 'A', toNodeId: 'B', lengthMetres: 2224),
        RoadEdge(id: 'z', fromNodeId: 'C', toNodeId: 'D', lengthMetres: 1112),
      ],
      constraints: RoutingConstraints(validNetworks: {
        tandemDriveFamily: ['1']
      }),
    );
    final model = VisualizerModel(graph, RoutingEngine(graph), synthetic: true);
    expect(
      () => model.route(c, b, 1, false),
      throwsA(isA<StateError>().having(
        (error) => error.message,
        'message',
        allOf(contains('Ambiguous snap'), contains('start node C'),
            contains('edge interior')),
      )),
    );
  });

  test('synthetic edge and turn constraints change the real engine route', () {
    final model = syntheticDemo();
    final a = model.graph.nodeById('A')!;
    final c = model.graph.nodeById('C')!;
    List<String> route(int network, bool condition) => model
        .route(a, c, network, condition)
        .edges
        .map((edge) => edge.id)
        .toList();

    expect(route(1, false), ['AB', 'BC']);
    expect(route(3, false), ['AD', 'DC']);
    expect(route(3, true), ['AB', 'BC']);
    expect(route(6, true), ['AD', 'DC']);
    expect(model.edgeFilter(3, false)(model.graph.edgeById('BC')!), isFalse);
    expect(model.edgeFilter(3, true)(model.graph.edgeById('BC')!), isTrue);
  });

  test('drawing picks only eligible nodes and marks applicable turns', () {
    final model = syntheticDemo();
    final drawing = GraphDrawing(model, 6, true, false);
    final a = model.graph.nodeById('A')!;
    expect(drawing.nearestNode(drawing.nodePosition(a), 1), a);
    expect(drawing.blockedTurns.map((node) => node.id), ['B']);
    drawing.dispose();
  });

  testWidgets('manual visualizer opens demo and switches network',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GraphVisualizer()));
    await tester.tap(find.text('Open synthetic demonstration'));
    await tester.pumpAndSettle();
    expect(find.textContaining('SYNTHETIC: invented roads'), findsOneWidget);
    final viewer =
        tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    final drawing = GraphDrawing(syntheticDemo(), 1, false, false);
    final origin =
        tester.getTopLeft(find.byKey(const ValueKey('graph-canvas')));
    final scale = viewer.transformationController!.value.storage[0];
    for (final id in ['A', 'C']) {
      await tester.tapAt(origin +
          drawing.nodePosition(drawing.model.graph.nodeById(id)!) * scale);
      await tester.pump();
    }
    expect(find.textContaining('destination: C'), findsOneWidget);
    await tester.tap(find.text('Calculate route'));
    await tester.pump();
    expect(find.textContaining('Route:'), findsOneWidget);
    drawing.dispose();
    await tester.tap(find.text('Network 1').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Network 6').last);
    await tester.pumpAndSettle();
    expect(find.text('Network 6'), findsOneWidget);
    expect(find.text('Filter changed. Select two nodes.'), findsOneWidget);
  });
}
