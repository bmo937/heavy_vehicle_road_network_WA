import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roads_map/features/navigation/application/routing/geo_math.dart';
import 'package:roads_map/features/navigation/application/routing/routing_engine.dart';
import 'package:roads_map/features/navigation/domain/road_edge.dart';
import 'package:roads_map/features/navigation/domain/road_graph.dart';
import 'package:roads_map/features/navigation/domain/routing/route_failure.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/features/navigation/domain/routing/route_result.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_policy.dart';
import 'package:roads_map/features/navigation/domain/routing/routing_constraints.dart';
import 'package:roads_map/features/navigation/domain/source_coordinate.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_load_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_road_graph_result.dart';
import 'package:roads_map/features/navigation/source/main_roads/main_roads_routing.dart';

import 'routing_test_support.dart';

RouteResult route(
  RoadGraph graph,
  SourceCoordinate start,
  SourceCoordinate destination, {
  RoutingPolicy policy = const DistanceRoutingPolicy(),
  double maxSnap = 500,
  RoutingConstraintContext? constraintContext,
}) =>
    RoutingEngine(graph).route(
      RouteRequest(
        start: start,
        destination: destination,
        policy: policy,
        maxSnapDistanceMetres: maxSnap,
        constraintContext: constraintContext,
      ),
    );

RouteFailureException failure(void Function() body) {
  try {
    body();
  } on RouteFailureException catch (e) {
    return e;
  }
  fail('expected a RouteFailureException');
}

class _RejectEdges extends RoutingPolicy {
  const _RejectEdges(this.rejected);
  final Set<String> rejected;
  @override
  bool canTraverse(RoadEdge edge, TraversalContext context) =>
      !rejected.contains(edge.id);
  @override
  double cost(RoadEdge edge, TraversalContext context) =>
      context.traversedMetres;
}

class _Weighted extends RoutingPolicy {
  const _Weighted(this.factors);
  final Map<String, double> factors;
  @override
  bool canTraverse(RoadEdge edge, TraversalContext context) => true;
  @override
  double cost(RoadEdge edge, TraversalContext context) =>
      context.traversedMetres * (factors[edge.id] ?? 1);
}

class _FixedCost extends RoutingPolicy {
  const _FixedCost(this.value);
  final double value;
  @override
  bool canTraverse(RoadEdge edge, TraversalContext context) => true;
  @override
  double cost(RoadEdge edge, TraversalContext context) => value;
}

class _NeverCalled extends RoutingPolicy {
  const _NeverCalled();
  @override
  bool canTraverse(RoadEdge edge, TraversalContext context) =>
      throw StateError('policy must not be called');
  @override
  double cost(RoadEdge edge, TraversalContext context) =>
      throw StateError('policy must not be called');
}

void main() {
  group('generic constraint integration', () {
    final context = RoutingConstraintContext(
      selection: const NetworkSelection('fleet', 'selected'),
    );
    RoutingConstraint restriction({String? condition}) => RoutingConstraint(
          family: 'fleet',
          networks: ['selected'],
          source: 'test',
          condition: condition,
        );
    RoadGraph constrained({
      Map<String, Iterable<RoutingConstraint>> edges = const {},
      Map<GraphTurn, Iterable<RoutingConstraint>> turns = const {},
      bool detour = false,
    }) {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(1))
        ..node('C', east(2))
        ..node('D', east(1, 0.01));
      f
        ..road('ab', 'A', 'B', twoWay: false)
        ..road('bc', 'B', 'C', twoWay: false);
      if (detour) {
        f
          ..road('bd', 'B', 'D', twoWay: false)
          ..road('db', 'D', 'B', twoWay: false);
      }
      final graph = f.build();
      return RoadGraph(
        nodes: graph.nodes,
        edges: graph.edges,
        constraints: RoutingConstraints(
          edges: edges,
          turns: turns,
          validNetworks: {
            'fleet': ['selected']
          },
        ),
      );
    }

    test('permitted routes and conditional same-edge slices', () {
      final graph = constrained(edges: {
        'ab': [restriction(condition: 'verified condition')],
      });
      for (final destination in [east(0.75), east(2)]) {
        expect(
          () =>
              route(graph, east(0.25), destination, constraintContext: context),
          throwsA(isA<RouteFailureException>()),
        );
        final result = route(graph, east(0.25), destination,
            constraintContext: RoutingConstraintContext(
              selection: context.selection,
              satisfiedConditions: {'verified condition'},
            ));
        expect(result.edges.first.id, 'ab');
        expect(result.cost, closeTo(result.distanceMetres, 1e-6));
      }
    });

    test('same-edge reachability distinguishes graph and policy blocks', () {
      final blocked = constrained(edges: {
        'ab': [restriction(condition: 'verified condition')],
      });
      expect(
        failure(() => route(blocked, east(0.25), east(0.75),
            constraintContext: context)).reason,
        RouteFailureReason.disconnected,
      );
      final permitted = RoutingConstraintContext(
        selection: context.selection,
        satisfiedConditions: {'verified condition'},
      );
      expect(
        failure(() => route(blocked, east(0.25), east(0.75),
            policy: const _RejectEdges({'ab'}),
            constraintContext: permitted)).reason,
        RouteFailureReason.noTraversablePath,
      );
      expect(
        route(blocked, east(0.25), east(0.25),
                policy: const _NeverCalled(), constraintContext: context)
            .cost,
        0,
      );
    });

    test('blocked full, departure and arrival edges cannot be bypassed', () {
      for (final blocked in ['ab', 'bc']) {
        final graph = constrained(edges: {
          blocked: [restriction()]
        });
        for (final start in [east(0), east(0.5)]) {
          for (final destination in [east(1.5), east(2)]) {
            expect(
              () =>
                  route(graph, start, destination, constraintContext: context),
              throwsA(isA<RouteFailureException>()),
            );
          }
        }
      }
    });

    test('turns apply to full edges and both partial-edge boundaries', () {
      for (final start in [east(0), east(0.5)]) {
        for (final destination in [east(1.5), east(2)]) {
          final blocked = {
            ('ab', 'bc'): [restriction()]
          };
          expect(
            failure(() => route(constrained(turns: blocked), start, destination,
                constraintContext: context)).reason,
            RouteFailureReason.disconnected,
          );
          final result = route(
              constrained(turns: blocked, detour: true), start, destination,
              constraintContext: context);
          expect(result.edges.map((e) => e.id), ['ab', 'bd', 'db', 'bc']);
          expect(result.cost, closeTo(result.distanceMetres, 1e-6));
        }
      }
    });

    test('policy-blocked boundary detours remain structurally reachable', () {
      final graph = constrained(turns: {
        ('ab', 'bc'): [restriction()]
      }, detour: true);
      for (final start in [east(0), east(0.5)]) {
        for (final destination in [east(1.5), east(2)]) {
          expect(
            failure(() => route(graph, start, destination,
                policy: const _RejectEdges({'bd'}),
                constraintContext: context)).reason,
            RouteFailureReason.noTraversablePath,
          );
        }
      }
    });

    test('node endpoints do not invent incoming or outgoing turns', () {
      final graph = constrained(turns: {
        ('ab', 'bc'): [restriction()]
      });
      expect(
          route(graph, east(0.5), east(1), constraintContext: context)
              .edges
              .map((e) => e.id),
          ['ab']);
      expect(
          route(graph, east(1), east(1.5), constraintContext: context)
              .edges
              .map((e) => e.id),
          ['bc']);
    });

    test('missing or invalid selection cannot bypass validation at same node',
        () {
      final graph = constrained();
      for (final permissions in [
        null,
        RoutingConstraintContext(
            selection: const NetworkSelection('fleet', 'unknown')),
        RoutingConstraintContext(
            selection: const NetworkSelection('unknown', 'selected')),
      ]) {
        expect(
          failure(() => route(graph, east(1), east(1),
              constraintContext: permissions)).reason,
          RouteFailureReason.invalidRequest,
        );
      }
      expect(
          route(graph, east(1), east(1), constraintContext: context).cost, 0);
    });
  });

  test('routes and geometry stay short across the antimeridian', () {
    final f = GraphFixture()
      ..node('A', coord(0, 179.999))
      ..node('B', coord(0, -179.999));
    f.road('crossing', 'A', 'B');
    final result = route(f.build(), coord(0, 180), coord(0, -179.999));
    final expected = haversineMetres(coord(0, 180), coord(0, -179.999));
    expect(result.edges.map((edge) => edge.id), ['crossing']);
    expect(result.distanceMetres, closeTo(expected, 0.01));
    expect(result.geometry.first.longitude, 180);
    expect(result.geometry.last.longitude, -179.999);
    expect(
      haversineMetres(result.geometry.first, result.geometry.last),
      closeTo(result.distanceMetres, 0.01),
    );

    final reverse = route(f.build(), coord(0, -179.999), coord(0, 180));
    expect(reverse.edges.map((edge) => edge.id), ['crossing~r']);
    expect(reverse.distanceMetres, closeTo(expected, 0.01));
    expect(reverse.geometry.first.longitude, -179.999);
    expect(reverse.geometry.last.longitude, 180);
  });

  test('exact node anchors ignore the selected edge direction', () {
    final startFixture = GraphFixture()
      ..node('A', east(0))
      ..node('B', east(0, 0.01))
      ..node('C', east(1))
      ..node('D', east(-1));
    startFixture
      ..road('a-in', 'D', 'A', twoWay: false)
      ..road('z-out', 'A', 'C', twoWay: false);

    final destinationFixture = GraphFixture()
      ..node('A', east(0))
      ..node('B', east(1))
      ..node('C', east(-1))
      ..node('D', east(0, 0.01));
    destinationFixture
      ..road('a-out', 'A', 'B', twoWay: false)
      ..road('z-in', 'C', 'A', twoWay: false);

    for (final graph in [
      startFixture.build(),
      startFixture.build(reverseInsertion: true),
    ]) {
      final result = route(graph, east(0), east(1));
      expect(result.startPosition.edge.id, 'a-in');
      expect(result.edges.map((edge) => edge.id), ['z-out']);
      expect(
        failure(
          () => route(
            graph,
            east(0),
            east(1),
            policy: const _RejectEdges({'z-out'}),
          ),
        ).reason,
        RouteFailureReason.noTraversablePath,
      );
    }

    for (final graph in [
      destinationFixture.build(),
      destinationFixture.build(reverseInsertion: true),
    ]) {
      final result = route(graph, east(-1), east(0));
      expect(result.destinationPosition.edge.id, 'a-out');
      expect(result.edges.map((edge) => edge.id), ['z-in']);
      expect(
        failure(
          () => route(
            graph,
            east(-1),
            east(0),
            policy: const _RejectEdges({'z-in'}),
          ),
        ).reason,
        RouteFailureReason.noTraversablePath,
      );
    }
  });

  group('anchors on partial edges', () {
    final graph = lineGraph();

    test('start halfway along an edge pays only the remaining distance', () {
      final result = route(graph, east(0.5), east(2));
      final ab = graph.edgeById('ab')!;
      expect(result.edges.map((e) => e.id), ['ab', 'bc']);
      expect(result.legs.first.isPartial, isTrue);
      expect(result.legs.last.isPartial, isFalse);
      expect(
        result.distanceMetres,
        closeTo(ab.lengthMetres / 2 + graph.edgeById('bc')!.lengthMetres, 0.01),
      );
      expect(result.distanceMetres, lessThan(ab.lengthMetres * 2));
    });

    test('destination halfway along an edge pays only the head distance', () {
      final result = route(graph, east(0), east(1.5));
      expect(result.edges.map((e) => e.id), ['ab', 'bc']);
      expect(result.legs.last.isPartial, isTrue);
      expect(
        result.distanceMetres,
        closeTo(graph.edgeById('ab')!.lengthMetres * 1.5, 0.01),
      );
    });

    test('start and destination halfway along separate edges', () {
      final result = route(graph, east(0.5), east(1.5));
      expect(result.legs.map((l) => l.edge.id), ['ab', 'bc']);
      expect(result.legs.every((l) => l.isPartial), isTrue);
      expect(
        result.distanceMetres,
        closeTo(haversineMetres(east(0.5), east(1.5)), 0.01),
      );
      expect(
        result.legs.first.distanceMetres + result.legs.last.distanceMetres,
        closeTo(result.distanceMetres, 1e-9),
      );
    });

    test('both positions on the same edge use only the slice between them', () {
      final result = route(graph, east(0.2), east(0.7));
      expect(result.legs, hasLength(1));
      expect(result.legs.single.kind, TraversalKind.sameEdgePartial);
      expect(result.edges.single.id, 'ab');
      expect(
        result.distanceMetres,
        closeTo(haversineMetres(east(0.2), east(0.7)), 0.01),
      );
      expect(result.diagnostics.usedSameEdgeRoute, isTrue);
      expect(result.geometry.first, result.startPosition.coordinate);
      expect(result.geometry.last, result.destinationPosition.coordinate);
    });

    test('reverse traversal uses the corresponding directed edge', () {
      final result = route(graph, east(0.7), east(0.2));
      expect(result.edges.single.id, 'ab~r');
      expect(
        result.distanceMetres,
        closeTo(haversineMetres(east(0.2), east(0.7)), 0.01),
      );
      expect(
        result.geometry.first.longitude,
        greaterThan(result.geometry.last.longitude),
      );

      final long = route(graph, east(1.5), east(0.5));
      expect(long.edges.map((e) => e.id), ['bc~r', 'ab~r']);
    });

    test('same-edge route against a one-way edge goes around the loop', () {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(1))
        ..node('C', east(0.5, 0.01));
      f
        ..road('ab', 'A', 'B', twoWay: false)
        ..road('bc', 'B', 'C', twoWay: false)
        ..road('ca', 'C', 'A', twoWay: false);
      final loop = f.build();
      final result = route(loop, east(0.8), east(0.2));
      expect(result.edges.map((e) => e.id), ['ab', 'bc', 'ca', 'ab']);
      expect(
        result.distanceMetres,
        closeTo(
          haversineMetres(east(0.8), east(1)) +
              loop.edgeById('bc')!.lengthMetres +
              loop.edgeById('ca')!.lengthMetres +
              haversineMetres(east(0), east(0.2)),
          0.01,
        ),
      );
    });
  });

  group('directed graph', () {
    test('exact nodes permit all directed branches and respect policy', () {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(1))
        ..node('C', east(0, 0.01))
        ..node('D', east(-1));
      f
        ..road('a-ab', 'A', 'B', twoWay: false)
        ..road('b-ac', 'A', 'C', twoWay: false)
        ..road('c-da', 'D', 'A', twoWay: false);
      for (final graph in [f.build(), f.build(reverseInsertion: true)]) {
        final from = route(graph, east(0), east(0, 0.01));
        expect(from.startPosition.edge.id, 'a-ab');
        expect(from.edges.map((e) => e.id), ['b-ac']);
        final to = route(graph, east(-1), east(0));
        expect(to.destinationPosition.edge.id, 'a-ab');
        expect(to.edges.map((e) => e.id), ['c-da']);
        final same = route(
          graph,
          east(0),
          east(0),
          policy: const _NeverCalled(),
        );
        expect(same.edges, isEmpty);
        expect(same.distanceMetres, 0);
        expect(same.cost, 0);
        expect(same.diagnostics.edgesConsidered, 0);
        expect(
          failure(
            () => route(
              graph,
              east(0),
              east(0, 0.01),
              policy: const _RejectEdges({'b-ac'}),
            ),
          ).reason,
          RouteFailureReason.noTraversablePath,
        );
        expect(
          failure(
            () => route(
              graph,
              east(-1),
              east(0),
              policy: const _RejectEdges({'c-da'}),
            ),
          ).reason,
          RouteFailureReason.noTraversablePath,
        );
      }
    });

    test('destination at selected one-way to-node accepts another branch', () {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(1))
        ..node('C', east(0, 0.01));
      f
        ..road('a-ba', 'B', 'A', twoWay: false)
        ..road('b-ca', 'C', 'A', twoWay: false);
      for (final graph in [f.build(), f.build(reverseInsertion: true)]) {
        final result = route(graph, east(0, 0.01), east(0));
        expect(result.destinationPosition.edge.id, 'a-ba');
        expect(result.edges.map((edge) => edge.id), ['b-ca']);
        expect(
          failure(
            () => route(
              graph,
              east(0, 0.01),
              east(0),
              policy: const _RejectEdges({'b-ca'}),
            ),
          ).reason,
          RouteFailureReason.noTraversablePath,
        );
      }
    });

    test('short edges disable heuristic so cheaper long chain wins', () {
      const count = 1000;
      final f = GraphFixture();
      for (var i = 0; i <= count; i++) {
        f.node('n$i', east(i / 100));
      }
      final directLength = haversineMetres(east(0), east(10)) + 1;
      f.road(
        'a-direct',
        'n0',
        'n$count',
        twoWay: false,
        lengthMetres: directLength,
      );
      for (var i = 0; i < count; i++) {
        final chord = haversineMetres(east(i / 100), east((i + 1) / 100));
        f.road(
          'chain$i',
          'n$i',
          'n${i + 1}',
          twoWay: false,
          lengthMetres: chord - 0.005,
        );
      }
      final result = route(f.build(), east(0), east(10));
      expect(result.diagnostics.heuristicEnabled, isFalse);
      expect(result.edges, hasLength(count));
      expect(result.cost, lessThan(directLength));
    });

    test('one-way edges are not treated as undirected', () {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(1));
      f.road('ab', 'A', 'B', twoWay: false);
      final graph = f.build();
      expect(route(graph, east(0.1), east(0.9)).edges.single.id, 'ab');
      final e = failure(() => route(graph, east(0.9), east(0.1)));
      expect(e.reason, RouteFailureReason.disconnected);
    });
  });

  group('route geometry', () {
    test('WA clipped distances match geometry in both directions', () {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(100))
        ..node('C', east(200));
      f
        ..road('ab', 'A', 'B')
        ..road('bc', 'B', 'C');
      final graph = f.build();
      for (final endpoints in [
        (east(50), east(150)),
        (east(150), east(50)),
        (east(25), east(75)),
        (east(75), east(25)),
      ]) {
        final result = route(graph, endpoints.$1, endpoints.$2);
        expect(
          result.distanceMetres,
          closeTo(polylineMetres(result.geometry), 1e-6),
        );
        expect(result.cost, closeTo(result.distanceMetres, 1e-6));
        for (final leg in result.legs) {
          expect(
            leg.distanceMetres,
            closeTo(
              haversineMetres(
                leg == result.legs.first
                    ? result.startPosition.coordinate
                    : east(100),
                leg == result.legs.last
                    ? result.destinationPosition.coordinate
                    : east(100),
              ),
              1e-6,
            ),
          );
        }
      }
    });
    test('follows traversal order, keeps detail, has no duplicate joins', () {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(2, 0.01))
        ..node('C', east(4));
      final via1 = east(0.7, 0.004), via2 = east(1.4, 0.008);
      final via3 = east(3, 0.006);
      f
        ..road('ab', 'A', 'B', via: [via1, via2])
        ..road('bc', 'B', 'C', via: [via3]);
      final graph = f.build();

      final result = route(graph, east(0.1, 0.0003), east(3.5, 0.002));
      final geometry = result.geometry;
      expect(geometry.first, result.startPosition.coordinate);
      expect(geometry.last, result.destinationPosition.coordinate);
      expect(geometry, containsAllInOrder([via1, via2, east(2, 0.01), via3]));
      expect(geometry.where((c) => c == east(2, 0.01)), hasLength(1));
      for (var i = 1; i < geometry.length; i++) {
        expect(geometry[i], isNot(geometry[i - 1]));
      }
      // Polyline distance of the returned geometry matches the route distance.
      expect(polylineMetres(geometry), closeTo(result.distanceMetres, 0.01));

      final back = route(graph, east(3.5, 0.002), east(0.1, 0.0003));
      expect(
        back.geometry,
        containsAllInOrder([via3, east(2, 0.01), via2, via1]),
      );
      expect(back.geometry.first, back.startPosition.coordinate);
    });

    test('a start exactly on a node starts the geometry at that node', () {
      final result = route(lineGraph(), east(1), east(2));
      expect(result.geometry.first, east(1));
      expect(result.geometry.last, east(2));
      expect(result.edges.map((e) => e.id), ['bc']);
      expect(
        result.distanceMetres,
        closeTo(lineGraph().edgeById('bc')!.lengthMetres, 1e-9),
      );
    });
  });

  group('routing policy', () {
    // A -- B -- D (short) and A -- C -- D (longer), all two-way.
    RoadGraph square({int abNetwork = 1}) {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(1, 0.002))
        ..node('C', east(1, -0.02))
        ..node('D', east(2));
      f
        ..road('ab', 'A', 'B', maxNetwork: abNetwork)
        ..road('bd', 'B', 'D')
        ..road('ac', 'A', 'C')
        ..road('cd', 'C', 'D');
      return f.build();
    }

    test('default policy permits all edges and costs distance', () {
      final graph = square();
      final result = route(graph, east(0), east(2));
      expect(result.edges.map((e) => e.id), ['ab', 'bd']);
      expect(result.cost, closeTo(result.distanceMetres, 1e-9));
      expect(result.diagnostics.heuristicEnabled, isTrue);
    });

    test('custom policy rejecting an edge changes the route', () {
      final result = route(
        square(),
        east(0),
        east(2),
        policy: const _RejectEdges({'ab'}),
      );
      expect(result.edges.map((e) => e.id), ['ac', 'cd']);
    });

    test('custom cost policy can alter route choice', () {
      final graph = square();
      final result = route(
        graph,
        east(0),
        east(2),
        policy: const _Weighted({'bd': 10}),
      );
      expect(result.edges.map((e) => e.id), ['ac', 'cd']);
      // Distance is physical; cost reflects the policy.
      expect(
        result.distanceMetres,
        closeTo(
          graph.edgeById('ac')!.lengthMetres +
              graph.edgeById('cd')!.lengthMetres,
          1e-9,
        ),
      );
      expect(result.cost, closeTo(result.distanceMetres, 1e-9));
    });

    test('partial legs are costed for the covered distance only', () {
      final result = route(
        lineGraph(),
        east(0.5),
        east(1.5),
        policy: const _Weighted({'ab': 2, 'bc': 3}),
      );
      final ab = result.legs.first, bc = result.legs.last;
      expect(ab.cost, closeTo(ab.distanceMetres * 2, 1e-9));
      expect(bc.cost, closeTo(bc.distanceMetres * 3, 1e-9));
      expect(result.cost, closeTo(ab.cost + bc.cost, 1e-9));
    });

    test('source network attributes do not influence routing', () {
      final low = route(square(abNetwork: 0), east(0), east(2));
      final high = route(square(abNetwork: 99), east(0), east(2));
      expect(low.edges.map((e) => e.id), high.edges.map((e) => e.id));
      expect(low.distanceMetres, high.distanceMetres);
    });

    test('routing code never inspects Main Roads network attributes', () {
      final dir = Directory('lib/features/navigation/application/routing');
      final files = dir.listSync().whereType<File>().toList();
      expect(files, isNotEmpty);
      for (final file in files) {
        final text = file.readAsStringSync().toLowerCase();
        for (final forbidden in [
          'maxnetwork',
          'networkcategory',
          'networktype',
        ]) {
          expect(
            text.contains(forbidden),
            isFalse,
            reason: '${file.path} mentions $forbidden',
          );
        }
      }
    });

    test(
      'clipped multi-segment geometry retains and measures interior vertices',
      () {
        final f = GraphFixture()
          ..node('A', east(0))
          ..node('B', east(300));
        f.road('ab', 'A', 'B', via: [east(100), east(200)]);
        final graph = f.build();
        for (final endpoints in [
          (east(50), east(250)),
          (east(250), east(50)),
        ]) {
          final result = route(graph, endpoints.$1, endpoints.$2);
          expect(
            result.geometry,
            endpoints.$1.longitude < endpoints.$2.longitude
                ? [endpoints.$1, east(100), east(200), endpoints.$2]
                : [endpoints.$1, east(200), east(100), endpoints.$2],
          );
          expect(
            result.distanceMetres,
            closeTo(polylineMetres(result.geometry), 1e-6),
          );
          expect(result.cost, closeTo(result.distanceMetres, 1e-6));
        }
      },
    );

    test('policy returning an invalid cost is a typed failure', () {
      for (final bad in [-1.0, double.nan, double.infinity]) {
        final e = failure(
          () =>
              route(lineGraph(), east(0.2), east(1.5), policy: _FixedCost(bad)),
        );
        expect(e.reason, RouteFailureReason.invalidPolicy);
      }
    });
  });

  group('topology separation', () {
    RoadGraph parallelRoads() {
      final f = GraphFixture()
        ..node('A1', east(0))
        ..node('B1', east(1))
        ..node('A2', east(0, 0.0002))
        ..node('B2', east(1, 0.0002));
      f
        ..road('one', 'A1', 'B1')
        ..road('two', 'A2', 'B2');
      return f.build();
    }

    test('nearby but unconnected roads stay disconnected', () {
      final graph = parallelRoads();
      final e = failure(() => route(graph, east(0.5), east(0.5, 0.0002)));
      expect(e.reason, RouteFailureReason.disconnected);
    });

    test('snapping to one road does not link it to another', () {
      final graph = parallelRoads();
      final before = graph.edges.toList();
      // A request between the roads is nearer to 'two' but may not cross to 'one'.
      final result = route(graph, east(0.2, 0.00018), east(0.9, 0.00019));
      expect(result.edges.map((e) => e.id).toSet(), {'two'});
      expect(graph.edges.toList(), before);
      expect(graph.outgoingEdges('A1').map((e) => e.toNodeId), ['B1']);
      expect(graph.outgoingEdges('A2').map((e) => e.toNodeId), ['B2']);
    });

    test('roads that cross without a shared node are not connected', () {
      final f = GraphFixture()
        ..node('W', east(0))
        ..node('E', east(2))
        ..node('S', east(1, -0.01))
        ..node('N', east(1, 0.01));
      f
        ..road('ew', 'W', 'E')
        ..road('ns', 'S', 'N');
      final e = failure(() => route(f.build(), east(0.2), east(1, 0.005)));
      expect(e.reason, RouteFailureReason.disconnected);
    });
  });

  group('provenance', () {
    test('Main Roads edge provenance survives routing', () {
      final result = route(lineGraph(), east(0.5), east(1.5));
      expect(result.edges.map((e) => e.mainRoadsSource!.provenance.globalId), [
        'ab',
        'bc',
      ]);
      expect(
        result.startPosition.edge.mainRoadsSource!.provenance.globalId,
        'ab',
      );
      expect(result.destinationPosition.edge.id, 'bc');
    });

    test('source contract and graph are available on results', () {
      final graph = lineGraph();
      final contract = MainRoadsNetworkSourceContract(
        serviceUrl: 'https://example.test/layer',
        layerId: 78,
        layerName: 'Test',
        sourceWkid: 4283,
        sourceLatestWkid: 7844,
        requestedOutputWkid: 4326,
        retrievedAt: DateTime.utc(2026),
        datumTransformationRequested: true,
        datumTransformation: 'x',
      );
      final engine = MainRoadsRoadGraphResult(
        graph: graph,
        sourceContract: contract,
        pageCount: 3,
        sourceFeatureCount: 2,
      ).createRoutingEngine();
      final result = engine.route(
        RouteRequest(start: east(0.2), destination: east(1.8)),
      );
      final provenance = result.graphProvenance! as MainRoadsGraphProvenance;
      expect(provenance.sourceContract, same(contract));
      expect(provenance.pageCount, 3);
      expect(result.graph, same(graph));
      expect(result.requestedStart, east(0.2));
      expect(result.requestedDestination, east(1.8));
    });
  });

  group('immutability and reuse', () {
    test('result collections are unmodifiable', () {
      final result = route(lineGraph(), east(0.5), east(1.5));
      expect(
        () => result.edges.add(result.edges.first),
        throwsUnsupportedError,
      );
      expect(() => result.legs.clear(), throwsUnsupportedError);
      expect(() => result.geometry.add(east(0)), throwsUnsupportedError);
    });

    test('routing leaves the graph unchanged and the engine reusable', () {
      final graph = lineGraph();
      final nodes = graph.nodes.toList(), edges = graph.edges.toList();
      final engine = RoutingEngine(graph);
      final index = engine.spatialIndex;
      final first = engine.route(
        RouteRequest(start: east(0.3), destination: east(1.7)),
      );
      final second = engine.route(
        RouteRequest(start: east(0.3), destination: east(1.7)),
      );
      expect(graph.nodes.toList(), nodes);
      expect(graph.edges.toList(), edges);
      expect(engine.spatialIndex, same(index));
      expect(second.distanceMetres, first.distanceMetres);
      expect(second.geometry, first.geometry);
    });

    test('an index for another graph is rejected', () {
      final other = RoutingEngine(lineGraph()).spatialIndex;
      expect(
        () => RoutingEngine(lineGraph(), spatialIndex: other),
        throwsArgumentError,
      );
    });
  });

  group('diagnostics', () {
    test('report snapping and search effort separately from the route', () {
      final result = route(lineGraph(), east(0.5, 0.0005), east(1.5, 0.0005));
      final d = result.diagnostics;
      expect(d.startSnap.candidateEdgesConsidered, greaterThan(0));
      expect(d.destinationSnap.candidateEdgesConsidered, greaterThan(0));
      expect(d.startSnap.snapDistanceMetres, closeTo(55.6, 0.5));
      expect(d.nodesExpanded, greaterThan(0));
      expect(d.edgesConsidered, greaterThan(0));
      expect(d.routedDistanceMetres, result.distanceMetres);
    });
  });

  group('failures', () {
    final graph = lineGraph();

    test('non-finite edge lengths fail before indexing or policy', () {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(1))
        ..node('C', east(2));
      f
        ..road('valid', 'A', 'B', twoWay: false)
        ..road(
          'invalid',
          'B',
          'C',
          twoWay: false,
          lengthMetres: double.infinity,
        );
      final malformed = f.build();
      final engine = RoutingEngine(malformed);
      expect(engine.spatialIndex.graphIssue, isNotNull);
      expect(engine.spatialIndex.edgeCount, 0);
      expect(engine.spatialIndex.cellCount, 0);
      for (final policy in [
        const DistanceRoutingPolicy(),
        const _FixedCost(1),
        const _NeverCalled(),
      ]) {
        expect(
          failure(
            () => engine.route(
              RouteRequest(
                start: east(0),
                destination: east(2),
                policy: policy,
              ),
            ),
          ).reason,
          RouteFailureReason.invalidGraphState,
        );
      }
      for (final bad in [double.nan, double.negativeInfinity]) {
        expect(
          () => RoadEdge(
            id: 'bad',
            fromNodeId: 'A',
            toNodeId: 'B',
            lengthMetres: bad,
          ),
          throwsA(isA<AssertionError>()),
        );
      }
    });

    test('NaN lengths fail validation with assertions disabled', () async {
      final result = await Process.run('dart', [
        'run',
        '--no-enable-asserts',
        'test/features/navigation/routing/routing_release_check.dart',
      ]);
      expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    });

    test('empty graph is unavailable', () {
      final e = failure(
        () => RoutingEngine(RoadGraph(nodes: [], edges: []))
            .route(RouteRequest(start: east(0), destination: east(1))),
      );
      expect(e.reason, RouteFailureReason.graphUnavailable);
    });

    test('invalid coordinates', () {
      var e = failure(() => route(graph, coord(double.nan, 115.8), east(1)));
      expect(e.reason, RouteFailureReason.invalidCoordinate);
      expect(e.endpoint, RouteEndpoint.start);
      e = failure(() => route(graph, east(0), coord(-91, 115.8)));
      expect(e.reason, RouteFailureReason.invalidCoordinate);
      expect(e.endpoint, RouteEndpoint.destination);
      e = failure(() => route(graph, east(0), coord(-31.9, 181)));
      expect(e.reason, RouteFailureReason.invalidCoordinate);
    });

    test('invalid snap distance', () {
      for (final bad in [0.0, -1.0, double.nan, double.infinity]) {
        final e = failure(() => route(graph, east(0), east(1), maxSnap: bad));
        expect(e.reason, RouteFailureReason.invalidRequest);
      }
    });

    test('start or destination with no road nearby', () {
      var e = failure(() => route(graph, east(500), east(1)));
      expect(e.reason, RouteFailureReason.startNotMatched);
      expect(e.endpoint, RouteEndpoint.start);
      e = failure(() => route(graph, east(1), east(500)));
      expect(e.reason, RouteFailureReason.destinationNotMatched);
      expect(e.endpoint, RouteEndpoint.destination);
    });

    test('excessive snap distance', () {
      final e = failure(
        () => route(graph, east(0.5, 0.004), east(1.5), maxSnap: 100),
      );
      expect(e.reason, RouteFailureReason.snapDistanceExceeded);
      expect(e.endpoint, RouteEndpoint.start);
      expect(e.diagnostics, isNotNull);
      // The same request succeeds with a larger limit.
      expect(
        route(graph, east(0.5, 0.004), east(1.5), maxSnap: 1000),
        isNotNull,
      );
    });

    test('disconnected components', () {
      final f = GraphFixture()
        ..node('A', east(0))
        ..node('B', east(1))
        ..node('C', east(0, 0.1))
        ..node('D', east(1, 0.1));
      f
        ..road('ab', 'A', 'B')
        ..road('cd', 'C', 'D');
      final e = failure(() => route(f.build(), east(0.5), east(0.5, 0.1)));
      expect(e.reason, RouteFailureReason.disconnected);
    });

    test('policy leaving no traversable path', () {
      final e = failure(
        () => route(
          graph,
          east(0.5),
          east(1.5),
          policy: const _RejectEdges({'bc', 'bc~r'}),
        ),
      );
      expect(e.reason, RouteFailureReason.noTraversablePath);
      final all = failure(
        () => route(
          graph,
          east(0.5),
          east(1.5),
          policy: const _RejectEdges({'ab', 'ab~r', 'bc', 'bc~r'}),
        ),
      );
      expect(all.reason, RouteFailureReason.noTraversablePath);
    });
  });
}
