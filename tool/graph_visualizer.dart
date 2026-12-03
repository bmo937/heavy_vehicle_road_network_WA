import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roads_map/features/navigation/application/navigation_data/navigation_data_repository.dart';
import 'package:roads_map/features/navigation/application/state/association_diagnostic_providers.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/road_node.dart';
import 'package:roads_map/features/navigation/domain/routing/route_result.dart';
import 'package:roads_map/features/navigation/domain/source_coordinate.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_association_diagnostics.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_association_export.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_navigation_data_source.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_client.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_loader.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_road_graph_loader.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_road_graph_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_routing.dart';
import 'package:roads_map/features/navigation/source/main_roads/navigation_layer_catalogue.dart';
import 'package:roads_map/features/navigation/source/main_roads/tandem_drive_network.dart';

import 'graph_visualizer/visualizer_model.dart';

void main() => runApp(const MaterialApp(home: GraphVisualizer()));

class GraphVisualizer extends StatefulWidget {
  const GraphVisualizer({super.key, this.loadGraph});

  final Future<MainRoadsRoadGraphResult> Function()? loadGraph;

  @override
  State<GraphVisualizer> createState() => _GraphVisualizerState();
}

class _GraphVisualizerState extends State<GraphVisualizer> {
  VisualizerModel? model;
  GraphDrawing? drawing;
  RoadNode? start;
  RoadNode? end;
  RouteResult? route;
  String status = 'Choose a dataset.';
  int network = 1;
  bool condition = false;
  bool showExcluded = false;
  bool loading = false;
  bool needsFit = false;
  MainRoadsAssociationReport? diagnostics;
  int diagnosticIndex = 0;
  Future<NavigationDataRepository>? repository;
  int generation = 0;
  final transform = TransformationController();
  final dio = Dio();

  @override
  void dispose() {
    generation++;
    dio.close(force: true);
    drawing?.dispose();
    transform.dispose();
    super.dispose();
  }

  void setModel(VisualizerModel value) {
    model = value;
    diagnostics = null;
    diagnosticIndex = 0;
    start = end = null;
    route = null;
    drawing?.dispose();
    drawing = GraphDrawing(value, network, condition, showExcluded);
    status =
        '${value.graph.nodes.length} nodes, ${value.graph.edges.length} directed edges. Select two nodes.';
    needsFit = true;
  }

  Future<NavigationDataRepository> navigationRepository() => repository ??=
          rootBundle.loadString('assets/menu_assets.json').then((text) {
        final catalogue = NavigationLayerCatalogue.fromMenuAssetsJson(
          Map<String, dynamic>.from(jsonDecode(text) as Map),
        );
        return NavigationDataRepository(
          source: MainRoadsNavigationDataSource(
            catalogue: catalogue,
            loader: MainRoadsNetworkLoader(
              client: MainRoadsNetworkClient(dio: dio),
            ),
          ),
        );
      });

  Future<void> loadDiagnostics() async {
    if (loading) return;
    final request = ++generation;
    final selected = network;
    setState(() {
      loading = true;
      diagnostics = null;
      status = 'Loading complete navigation datasets for Network $selected…';
    });
    try {
      final data = await (await navigationRepository()).load(
        TandemDriveNetwork(selected),
      );
      if (!mounted || request != generation) return;
      final report = await analyzeNavigationAssociations(data);
      if (!mounted || request != generation) return;
      final result = MainRoadsRoadGraphResult(
        graph: report.graph,
        sourceContract: data.roads.sourceContract,
        pageCount: data.roads.pageCount,
        sourceFeatureCount: data.roads.segments.length,
      );
      final live = VisualizerModel(
        result.graph,
        result.createRoutingEngine(),
        synthetic: false,
      );
      setState(() {
        loading = false;
        setModel(live);
        diagnostics = report;
        status =
            'Network $selected: ${report.features.length} diagnostic source features. Candidates are not routing restrictions.';
      });
    } catch (error) {
      if (!mounted || request != generation) return;
      setState(() {
        loading = false;
        status = 'Diagnostic load failed: $error';
      });
    }
  }

  Future<void> copyDiagnostics(MainRoadsAssociationReport report) async {
    try {
      final json = exportMainRoadsAssociationReport(report);
      await Clipboard.setData(ClipboardData(text: json));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diagnostic JSON copied to clipboard.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Diagnostic export failed: $error')),
      );
    }
  }

  Future<void> loadLive() async {
    if (loading) return;
    final request = ++generation;
    setState(() {
      loading = true;
      status = 'Loading complete layer 78; this can take several minutes…';
    });
    try {
      final result = await (widget.loadGraph?.call() ??
          MainRoadsRoadGraphLoader(
            loader: MainRoadsNetworkLoader(
                client: MainRoadsNetworkClient(dio: dio)),
          ).load());
      if (!mounted || request != generation) return;
      final live = VisualizerModel(
        result.graph,
        result.createRoutingEngine(),
        synthetic: false,
      );
      setState(() {
        loading = false;
        setModel(live);
        status +=
            ' ${result.sourceFeatureCount} features, ${result.pageCount} pages.';
      });
    } catch (error) {
      if (!mounted || request != generation) return;
      setState(() {
        loading = false;
        status = 'Load failed: $error';
      });
    }
  }

  void refreshFilter() {
    if (model == null) return;
    // Avoid retaining endpoints that are no longer selectable in this view.
    start = end = null;
    route = null;
    drawing?.dispose();
    drawing = GraphDrawing(model!, network, condition, showExcluded);
    status = 'Filter changed. Select two nodes.';
  }

  void pick(Offset point) {
    final graphDrawing = drawing!;
    // Radius is in screen pixels regardless of zoom.
    final scale = transform.value.storage[0];
    final node = graphDrawing.nearestNode(point, 18 / scale);
    setState(() {
      if (node == null) {
        status = 'No eligible node nearby. Zoom in and tap a road endpoint.';
        return;
      }
      if (start == null || end != null) {
        start = node;
        end = null;
      } else {
        end = node;
      }
      route = null;
      status = end == null
          ? 'Start: ${start!.id}. Select destination.'
          : 'Start: ${start!.id}; destination: ${end!.id}. Calculate route.';
    });
  }

  void calculate() {
    if (start == null || end == null) return;
    try {
      final result = model!.route(start!, end!, network, condition);
      setState(() {
        route = result;
        status =
            'Route: ${(result.distanceMetres / 1000).toStringAsFixed(2)} km, ${result.legs.length} legs.';
      });
    } catch (error) {
      setState(() {
        route = null;
        status = 'Route failed: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            AppBar(title: const Text('Road graph inspector — not navigation')),
        body: Row(
          children: [
            SizedBox(
              width: 320,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  FilledButton(
                    onPressed: loading
                        ? null
                        : () {
                            setState(() => setModel(syntheticDemo()));
                          },
                    child: const Text('Open synthetic demonstration'),
                  ),
                  OutlinedButton(
                    onPressed: loading ? null : loadLive,
                    child: const Text('Load actual layer 78'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    model?.synthetic == true
                        ? 'SYNTHETIC: invented roads, bridge and turn. Not Main Roads data.'
                        : 'LIVE: MAX_NETWORK only. Network 1 exclusions and bridge/turn bindings are unavailable. No route is compliance-verified.',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  DropdownButton<int>(
                    value: network,
                    isExpanded: true,
                    items: [
                      for (var n = 1; n <= 10; n++)
                        DropdownMenuItem(value: n, child: Text('Network $n')),
                    ],
                    onChanged: loading
                        ? null
                        : (value) => setState(() {
                              network = value!;
                              diagnostics = null;
                              diagnosticIndex = 0;
                              refreshFilter();
                            }),
                  ),
                  if (model?.synthetic == true)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Satisfy synthetic bridge condition'),
                      value: condition,
                      onChanged: (value) => setState(() {
                        condition = value;
                        refreshFilter();
                      }),
                    ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show excluded edges in grey'),
                    value: showExcluded,
                    onChanged: (value) => setState(() {
                      showExcluded = value;
                      refreshFilter();
                    }),
                  ),
                  FilledButton(
                    onPressed: start != null && end != null ? calculate : null,
                    child: const Text('Calculate route'),
                  ),
                  OutlinedButton(
                    onPressed: model == null
                        ? null
                        : () => setState(() => needsFit = true),
                    child: const Text('Fit graph to view'),
                  ),
                  Text(status),
                  OutlinedButton(
                    onPressed: loading ? null : loadDiagnostics,
                    child: const Text('Load selected network diagnostics'),
                  ),
                  if (diagnostics != null) ..._diagnosticDetails(diagnostics!),
                  if (model != null && (end ?? start) != null)
                    ..._nodeDetails(end ?? start!),
                  const Divider(),
                  const Text(
                      'Dark dots: eligible graph nodes  •  Blue: traversable edge  •  Grey: excluded edge\nOrange: blocked constraint  •  Red diamond: blocked turn\nGreen: start  •  Purple: destination  •  Magenta: route'),
                  const SizedBox(height: 8),
                  if (model?.synthetic == true)
                    const Text(
                        'Synthetic bridge BC: networks 3–10, conditional. Synthetic turn AB → BC: prohibited in networks 6–10.'),
                  if (model != null && !model!.synthetic)
                    const Text(
                        'Layer 78 retains road provenance; restrictions have not been associated with this graph. Grey is only a MAX_NETWORK policy result.'),
                  const SizedBox(height: 8),
                  const Text(
                      'Drag to pan; wheel/pinch to zoom. Tap eligible road nodes for start and destination. Changing filters clears both endpoints and route.'),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: drawing == null
                  ? const Center(child: Text('Choose a dataset'))
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final d = drawing!;
                        if (needsFit) {
                          needsFit = false;
                          final scale = math
                              .min(
                                constraints.maxWidth / sceneSize,
                                constraints.maxHeight / sceneSize,
                              )
                              .clamp(0.1, 1.0);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted && identical(drawing, d)) {
                              transform.value = Matrix4.identity()
                                ..scaleByDouble(scale, scale, 1, 1);
                            }
                          });
                        }
                        return InteractiveViewer(
                          transformationController: transform,
                          constrained: false,
                          minScale: 0.1,
                          maxScale: 40,
                          trackpadScrollCausesScale: true,
                          boundaryMargin: const EdgeInsets.all(1000),
                          child: GestureDetector(
                            onTapUp: (details) => pick(details.localPosition),
                            child: CustomPaint(
                              key: const ValueKey('graph-canvas'),
                              size: const Size(sceneSize, sceneSize),
                              painter: GraphPainter(d, start, end, route,
                                  transform, diagnostics, diagnosticIndex),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );

  List<Widget> _diagnosticDetails(MainRoadsAssociationReport report) {
    final current =
        report.features.isEmpty ? null : report.features[diagnosticIndex];
    return [
      const Divider(),
      Text('Diagnostic candidates (Network ${report.data.network.number})',
          style: const TextStyle(fontWeight: FontWeight.bold)),
      OutlinedButton(
        onPressed: () => copyDiagnostics(report),
        child: const Text('Copy diagnostic JSON'),
      ),
      Text(
          'Total: ${report.features.length}; unverified semantics: ${report.unsupportedSemanticsCount}'),
      for (final outcome in AssociationOutcome.values)
        Text('${outcome.name}: ${report.count(outcome)}'),
      for (final limitation in report.limitations) Text(limitation),
      if (current != null) ...[
        Row(children: [
          TextButton(
            onPressed: diagnosticIndex > 0
                ? () => setState(() => diagnosticIndex--)
                : null,
            child: const Text('Previous'),
          ),
          Text('${diagnosticIndex + 1}/${report.features.length}'),
          TextButton(
            onPressed: diagnosticIndex + 1 < report.features.length
                ? () => setState(() => diagnosticIndex++)
                : null,
            child: const Text('Next'),
          ),
        ]),
        Text(
            '${current.kind.name}: ${current.outcome.name} — ${current.reason}'),
        Text(
            'Source: ${current.sourceContract.layerName} (${current.sourceContract.layerId}), retrieved ${current.sourceContract.retrievedAt.toUtc()}'),
        Text('Feature: ${current.feature}'),
        for (final edge in current.edges)
          Text('Candidate edges: ${edge.edgeIds.join(", ")}'
              '${edge.distanceMetres == null ? " (exact segment)" : " (${edge.distanceMetres!.toStringAsFixed(2)} m)"}'),
        for (final node in current.nodes) ...[
          Text(
              'Candidate node ${node.nodeId}: ${node.distanceMetres.toStringAsFixed(2)} m'),
          for (final turn in node.turns)
            Text('Topology: ${turn.$1} → ${turn.$2}'),
        ],
      ],
      const Text(
          'Cyan: unique point • amber: ambiguous • red: unmatched • magenta: incompatible/provenance failure. Selected candidates are purple.'),
    ];
  }

  List<Widget> _nodeDetails(RoadNode node) {
    final outgoing = model!.graph.outgoingEdges(node.id);
    final allowed = model!.edgeFilter(network, condition);
    return [
      const SizedBox(height: 8),
      Text(
        'Selected node ${node.id} (${node.latitude.toStringAsFixed(5)}, ${node.longitude.toStringAsFixed(5)}); ${outgoing.length} outgoing directed edges:',
      ),
      for (final edge in outgoing.take(12))
        Text(
          '${edge.id} → ${edge.toNodeId}: ${allowed(edge) ? "allowed" : "blocked"}'
          '${edge.mainRoadsSource == null ? "" : " • ${edge.mainRoadsSource!.provenance.roadName ?? edge.mainRoadsSource!.provenance.road} • MAX_NETWORK ${edge.mainRoadsSource!.provenance.maxNetwork}"}',
        ),
      if (outgoing.length > 12)
        const Text('Only the first 12 edges are shown.'),
      const Text(
          'Edge status does not establish that a directed turn is permitted.'),
    ];
  }
}

const double sceneSize = 2048;
const int tileCount = 32;
const double tileSize = sceneSize / tileCount;

/// Geometry is batched into tiled paths once per filter, not on every pan.
class GraphDrawing {
  GraphDrawing(this.model, int network, bool condition, bool showExcluded) {
    final graph = model.graph;
    var minX = double.infinity, maxX = double.negativeInfinity;
    var minY = double.infinity, maxY = double.negativeInfinity;
    for (final edge in graph.edges) {
      for (final c in coordinates(edge)) {
        minX = math.min(minX, c.longitude);
        maxX = math.max(maxX, c.longitude);
        minY = math.min(minY, c.latitude);
        maxY = math.max(maxY, c.latitude);
      }
    }
    if (!minX.isFinite) {
      minX = minY = 0;
      maxX = maxY = 1;
    }
    originX = minX;
    originY = maxY;
    factor = (sceneSize - 80) /
        math.max(math.max(maxX - minX, maxY - minY), 0.000001);
    final paths = tiles;
    final eligibleNodeIds = <String>{};
    final edgeAllowed = model.edgeFilter(network, condition);
    for (final edge in graph.edges) {
      final allowed = edgeAllowed(edge);
      final hasConstraint = graph.constraints.edges.containsKey(edge.id);
      final style = allowed ? 0 : (hasConstraint ? 2 : 1);
      if (allowed) {
        eligibleNodeIds.add(edge.fromNodeId);
        eligibleNodeIds.add(edge.toNodeId);
      }
      if (!allowed && style == 1 && !showExcluded) continue;
      final points = coordinates(edge).map(project).toList();
      for (var i = 1; i < points.length; i++) {
        final a = points[i - 1], b = points[i];
        final x0 =
            (math.min(a.dx, b.dx) / tileSize).floor().clamp(0, tileCount - 1);
        final x1 =
            (math.max(a.dx, b.dx) / tileSize).floor().clamp(0, tileCount - 1);
        final y0 =
            (math.min(a.dy, b.dy) / tileSize).floor().clamp(0, tileCount - 1);
        final y1 =
            (math.max(a.dy, b.dy) / tileSize).floor().clamp(0, tileCount - 1);
        for (var y = y0; y <= y1; y++) {
          for (var x = x0; x <= x1; x++) {
            final path = paths.putIfAbsent(y * tileCount + x,
                () => List.generate(3, (_) => Path()))[style];
            path.moveTo(a.dx, a.dy);
            path.lineTo(b.dx, b.dy);
          }
        }
      }
    }
    selectable = [
      for (final node in graph.nodes)
        if (eligibleNodeIds.contains(node.id)) node
    ];
    for (final node in selectable) {
      final point = nodePosition(node);
      final x = (point.dx / tileSize).floor().clamp(0, tileCount - 1);
      final y = (point.dy / tileSize).floor().clamp(0, tileCount - 1);
      nodeTiles.putIfAbsent(y * tileCount + x, () => []).add(point);
    }
    final ctx = model.context(network, condition);
    if (ctx != null) {
      for (final turn in graph.constraints.turns.keys) {
        if (!graph.canTraverseTurn(turn, ctx.selection,
            satisfiedConditions: ctx.satisfiedConditions)) {
          final node = graph.nodeById(graph.edgeById(turn.$1)!.toNodeId)!;
          blockedTurns.add(node);
        }
      }
    }
  }

  final VisualizerModel model;
  late double originX, originY, factor;
  late List<RoadNode> selectable;
  final tiles = <int, List<Path>>{};
  final nodeTiles = <int, List<Offset>>{};
  final blockedTurns = <RoadNode>[];

  void dispose() {
    tiles.clear();
    nodeTiles.clear();
  }

  Iterable<SourceCoordinate> coordinates(RoadEdge edge) =>
      edge.mainRoadsSource?.geometry ??
      [
        for (final id in [edge.fromNodeId, edge.toNodeId])
          SourceCoordinate(
              latitude: model.graph.nodeById(id)!.latitude,
              longitude: model.graph.nodeById(id)!.longitude)
      ];
  Offset project(SourceCoordinate c) => Offset(
      40 + (c.longitude - originX) * factor,
      40 + (originY - c.latitude) * factor);
  Offset nodePosition(RoadNode n) =>
      project(SourceCoordinate(latitude: n.latitude, longitude: n.longitude));

  RoadNode? nearestNode(Offset point, double radius) {
    RoadNode? nearest;
    var best = radius * radius;
    for (final node in selectable) {
      final d = (nodePosition(node) - point).distanceSquared;
      if (d < best) {
        best = d;
        nearest = node;
      }
    }
    return nearest;
  }
}

class GraphPainter extends CustomPainter {
  GraphPainter(this.drawing, this.start, this.end, this.route, this.transform,
      this.diagnostics, this.diagnosticIndex)
      : super(repaint: transform);
  final GraphDrawing drawing;
  final RoadNode? start, end;
  final RouteResult? route;
  final TransformationController transform;
  final MainRoadsAssociationReport? diagnostics;
  final int diagnosticIndex;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(Colors.white, BlendMode.src);
    final clip = canvas.getLocalClipBounds();
    final scale = transform.value.storage[0];
    for (final entry in drawing.tiles.entries) {
      final x = entry.key % tileCount, y = entry.key ~/ tileCount;
      final rect =
          Rect.fromLTWH(x * tileSize, y * tileSize, tileSize, tileSize);
      if (clip.overlaps(rect)) {
        canvas.save();
        canvas.clipRect(rect);
        for (var i = 0; i < 3; i++) {
          canvas.drawPath(
            entry.value[i],
            Paint()
              ..color = [Colors.blue, Colors.grey, Colors.deepOrange][i]
              ..style = PaintingStyle.stroke
              ..strokeWidth = (i == 2 ? 2 : 1) / scale,
          );
        }
        canvas.restore();
      }
    }
    final visibleTiles = <List<Offset>>[];
    var visibleCount = 0;
    for (final entry in drawing.nodeTiles.entries) {
      final x = entry.key % tileCount, y = entry.key ~/ tileCount;
      if (clip.overlaps(
          Rect.fromLTWH(x * tileSize, y * tileSize, tileSize, tileSize))) {
        visibleTiles.add(entry.value);
        visibleCount += entry.value.length;
      }
    }
    final stride = math.max(1, (visibleCount / 12000).ceil());
    final points = <Offset>[];
    var index = 0;
    for (final tile in visibleTiles) {
      for (final point in tile) {
        if (index++ % stride == 0 && clip.contains(point)) points.add(point);
      }
    }
    canvas.drawPoints(
      ui.PointMode.points,
      points,
      Paint()
        ..color = Colors.blueGrey.shade900
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3 / scale,
    );
    for (final node in drawing.blockedTurns) {
      final p = drawing.nodePosition(node);
      final radius = 6 / scale;
      final path = Path()
        ..moveTo(p.dx, p.dy - radius)
        ..lineTo(p.dx + radius, p.dy)
        ..lineTo(p.dx, p.dy + radius)
        ..lineTo(p.dx - radius, p.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = Colors.red);
    }
    if (diagnostics != null) {
      for (final feature in diagnostics!.features) {
        final location = feature.location;
        if (location == null) continue;
        final point = drawing.project(location);
        if (!clip.contains(point)) continue;
        final color = switch (feature.outcome) {
          AssociationOutcome.unique => Colors.cyan,
          AssociationOutcome.ambiguous => Colors.amber,
          AssociationOutcome.unmatched => Colors.red,
          AssociationOutcome.incompatible ||
          AssociationOutcome.provenanceMismatch =>
            Colors.pink,
        };
        canvas.drawCircle(point, 4 / scale, Paint()..color = color);
      }
      if (diagnostics!.features.isNotEmpty) {
        final selected = diagnostics!.features[diagnosticIndex];
        for (final candidate in selected.edges) {
          for (final id in candidate.edgeIds) {
            final edge = drawing.model.graph.edgeById(id);
            if (edge == null) continue;
            final path = Path();
            var first = true;
            for (final point
                in drawing.coordinates(edge).map(drawing.project)) {
              if (first) {
                path.moveTo(point.dx, point.dy);
                first = false;
              } else {
                path.lineTo(point.dx, point.dy);
              }
            }
            canvas.drawPath(
                path,
                Paint()
                  ..color = Colors.purple
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 3 / scale);
          }
        }
        for (final candidate in selected.nodes) {
          final node = drawing.model.graph.nodeById(candidate.nodeId);
          if (node != null) {
            canvas.drawCircle(drawing.nodePosition(node), 7 / scale,
                Paint()..color = Colors.purple);
          }
        }
      }
    }
    if (route != null && route!.geometry.isNotEmpty) {
      final path = Path();
      for (var i = 0; i < route!.geometry.length; i++) {
        final p = drawing.project(route!.geometry[i]);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(
          path,
          Paint()
            ..color = Colors.purpleAccent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4 / scale);
    }
    for (final (node, color) in [(start, Colors.green), (end, Colors.purple)]) {
      if (node != null) {
        canvas.drawCircle(
            drawing.nodePosition(node), 6 / scale, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(covariant GraphPainter old) =>
      old.drawing != drawing ||
      old.start != start ||
      old.end != end ||
      old.route != route ||
      old.diagnostics != diagnostics ||
      old.diagnosticIndex != diagnosticIndex;
}
