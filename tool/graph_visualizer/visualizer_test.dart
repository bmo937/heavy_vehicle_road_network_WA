import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../graph_visualizer.dart';
import 'visualizer_model.dart';

void main() {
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
