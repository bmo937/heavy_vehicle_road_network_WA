import '../../domain/road_edge.dart';
import '../../domain/road_graph.dart';
import '../../domain/routing/road_graph_provenance.dart';
import '../../domain/routing/route_failure.dart';
import '../../domain/routing/route_request.dart';
import '../../domain/routing/route_result.dart';
import '../../domain/routing/routing_diagnostics.dart';
import '../../domain/routing/routing_policy.dart';
import '../../domain/routing/snapped_road_position.dart';
import '../../domain/source_coordinate.dart';
import 'geo_math.dart';
import 'graph_pathfinder.dart';
import 'road_position_snapper.dart';
import 'road_spatial_index.dart';
import 'route_anchors.dart';

/// A-to-B routing over one immutable [RoadGraph].
///
/// Construction builds the spatial index once; every [route] call reuses it
/// and the graph, neither of which is ever modified. Per request the engine:
///
/// 1. snaps the start and destination onto edge geometry (query-scoped, no
///    topology change),
/// 2. builds temporary [RouteAnchors] for partial first/last edges,
/// 3. runs [GraphPathfinder] with costs supplied by the request's
///    [RoutingPolicy],
/// 4. assembles ordered geometry, distance and diagnostics.
///
/// Failures are thrown as [RouteFailureException]; a successful result is
/// never empty.
class RoutingEngine {
  factory RoutingEngine(
    RoadGraph graph, {
    RoadGraphProvenance? provenance,
    RoadSpatialIndex? spatialIndex,
    double cellSizeDegrees = RoadSpatialIndex.defaultCellSizeDegrees,
  }) {
    if (spatialIndex != null && !identical(spatialIndex.graph, graph)) {
      throw ArgumentError('spatialIndex was built for a different graph');
    }
    return RoutingEngine._(
      graph,
      provenance: provenance,
      spatialIndex: spatialIndex ??
          RoadSpatialIndex(graph, cellSizeDegrees: cellSizeDegrees),
    );
  }

  RoutingEngine._(
    this.graph, {
    this.provenance,
    required this.spatialIndex,
  }) : _pathfinder = GraphPathfinder(graph);

  final RoadGraph graph;
  final RoadGraphProvenance? provenance;

  /// Built once and shared by every route request.
  final RoadSpatialIndex spatialIndex;

  final GraphPathfinder _pathfinder;

  RouteResult route(RouteRequest request) {
    _validate(request);

    final snapper = RoadPositionSnapper(spatialIndex);
    final startAttempt = snapper.snap(
      request.start,
      maxDistanceMetres: request.maxSnapDistanceMetres,
    );
    final destinationAttempt = snapper.snap(
      request.destination,
      maxDistanceMetres: request.maxSnapDistanceMetres,
    );
    final startSnap = SnapDiagnostics(
      candidateEdgesConsidered: startAttempt.candidateCount,
      snapDistanceMetres: startAttempt.position?.snapDistanceMetres,
    );
    final destinationSnap = SnapDiagnostics(
      candidateEdgesConsidered: destinationAttempt.candidateCount,
      snapDistanceMetres: destinationAttempt.position?.snapDistanceMetres,
    );
    RoutingDiagnostics diagnostics({
      int nodes = 0,
      int edges = 0,
      bool heuristic = false,
    }) =>
        RoutingDiagnostics(
          startSnap: startSnap,
          destinationSnap: destinationSnap,
          nodesExpanded: nodes,
          edgesConsidered: edges,
          heuristicEnabled: heuristic,
        );

    _requireMatch(startAttempt, RouteEndpoint.start, request, diagnostics());
    _requireMatch(
      destinationAttempt,
      RouteEndpoint.destination,
      request,
      diagnostics(),
    );
    final start = startAttempt.position!;
    final destination = destinationAttempt.position!;

    final anchors = RouteAnchors.build(spatialIndex, start, destination);
    final policy = request.policy;

    final departureCosts = [
      for (final leg in anchors.departures) _legCost(leg, request),
    ];
    final arrivalCosts = [
      for (final leg in anchors.arrivals) _legCost(leg, request),
    ];
    final directCosts = [
      for (final leg in anchors.direct) _legCost(leg, request),
    ];

    final seedLegs = <AnchorLeg?>[];
    final seeds = <PathSeed>[];
    if (anchors.startNodeId != null) {
      seedLegs.add(null);
      seeds.add(PathSeed(anchors.startNodeId!, 0));
    }
    for (var i = 0; i < anchors.departures.length; i++) {
      final cost = departureCosts[i];
      if (cost == null) continue;
      seedLegs.add(anchors.departures[i]);
      seeds.add(
        PathSeed(
          anchors.departures[i].edge.toNodeId,
          cost,
          incomingEdgeId: anchors.departures[i].isEmpty
              ? null
              : anchors.departures[i].edge.id,
        ),
      );
    }
    final goalLegs = <AnchorLeg?>[];
    final goals = <PathGoal>[];
    if (anchors.destinationNodeId != null) {
      goalLegs.add(null);
      goals.add(PathGoal(anchors.destinationNodeId!, 0));
    }
    for (var i = 0; i < anchors.arrivals.length; i++) {
      final cost = arrivalCosts[i];
      if (cost == null) continue;
      goalLegs.add(anchors.arrivals[i]);
      goals.add(
        PathGoal(
          anchors.arrivals[i].edge.fromNodeId,
          cost,
          outgoingEdgeId:
              anchors.arrivals[i].isEmpty ? null : anchors.arrivals[i].edge.id,
        ),
      );
    }

    AnchorLeg? directLeg;
    double? directCost;
    for (var i = 0; i < anchors.direct.length; i++) {
      final cost = directCosts[i];
      if (cost != null && (directCost == null || cost < directCost)) {
        directLeg = anchors.direct[i];
        directCost = cost;
      }
    }

    final useHeuristic =
        policy.minimumCostPerMetre > 0 && spatialIndex.heuristicSafe;
    PathSearchOutcome? outcome;
    if (anchors.startNodeId != null &&
        anchors.startNodeId == anchors.destinationNodeId) {
      outcome = const PathSearchOutcome(
        path: PathSearchResult(seedIndex: 0, goalIndex: 0, cost: 0, edges: []),
        nodesExpanded: 0,
        edgesConsidered: 0,
      );
    } else if (seeds.isNotEmpty && goals.isNotEmpty) {
      final scale = policy.minimumCostPerMetre;
      outcome = _pathfinder.search(
        seeds: seeds,
        goals: goals,
        edgeCost: (edge) => _fullEdgeCost(edge, request),
        heuristic: useHeuristic
            ? (node) =>
                scale *
                haversineMetres(
                  SourceCoordinate(
                    latitude: node.latitude,
                    longitude: node.longitude,
                  ),
                  destination.coordinate,
                )
            : null,
        upperBound: directCost ?? double.infinity,
        constraintContext: request.constraintContext,
      );
    }
    final path = outcome?.path;
    final nodesExpanded = outcome?.nodesExpanded ?? 0;
    final edgesConsidered = outcome?.edgesConsidered ?? 0;

    final legs = <RouteLeg>[];
    final pieces = <List<SourceCoordinate>>[];
    late final double totalCost;
    if (path != null) {
      final departure = seedLegs[path.seedIndex];
      final arrival = goalLegs[path.goalIndex];
      if (departure != null) {
        _addAnchorLeg(
          legs,
          pieces,
          departure,
          start,
          destination,
          request,
          seeds[path.seedIndex].cost,
        );
      }
      for (final edge in path.edges) {
        final geometry = spatialIndex.geometryOf(edge)!;
        legs.add(
          RouteLeg(
            edge: edge,
            kind: TraversalKind.fullEdge,
            startOffsetMetres: 0,
            endOffsetMetres: geometry.lengthMetres,
            distanceMetres: edge.lengthMetres,
            cost: _fullEdgeCost(edge, request)!,
          ),
        );
        pieces.add(geometry.coordinates);
      }
      if (arrival != null) {
        _addAnchorLeg(
          legs,
          pieces,
          arrival,
          start,
          destination,
          request,
          goals[path.goalIndex].cost,
        );
      }
      totalCost = path.cost;
    } else if (directLeg != null) {
      _addAnchorLeg(
        legs,
        pieces,
        directLeg,
        start,
        destination,
        request,
        directCost!,
        keepEmpty: true,
      );
      totalCost = directCost;
    } else {
      final constraints = request.constraintContext;
      final structurallyReachable = anchors.direct.any(
            (leg) =>
                leg.isEmpty ||
                constraints == null ||
                graph.canTraverseEdge(
                  leg.edge.id,
                  constraints.selection,
                  satisfiedConditions: constraints.satisfiedConditions,
                ),
          ) ||
          _pathfinder.areAnchorsReachable(
            seeds: [
              if (anchors.startNodeId != null)
                PathSeed(anchors.startNodeId!, 0),
              for (final leg in anchors.departures)
                PathSeed(leg.edge.toNodeId, 0,
                    incomingEdgeId: leg.isEmpty ? null : leg.edge.id),
            ],
            goals: [
              if (anchors.destinationNodeId != null)
                PathGoal(anchors.destinationNodeId!, 0),
              for (final leg in anchors.arrivals)
                PathGoal(leg.edge.fromNodeId, 0,
                    outgoingEdgeId: leg.isEmpty ? null : leg.edge.id),
            ],
            constraintContext: request.constraintContext,
          );
      final failureDiagnostics = diagnostics(
        nodes: nodesExpanded,
        edges: edgesConsidered,
        heuristic: useHeuristic,
      );
      if (!structurallyReachable) {
        throw RouteFailureException(
          RouteFailureReason.disconnected,
          'The destination is not reachable from the start in this graph',
          diagnostics: failureDiagnostics,
        );
      }
      throw RouteFailureException(
        RouteFailureReason.noTraversablePath,
        'The routing policy leaves no traversable path',
        diagnostics: failureDiagnostics,
      );
    }

    final geometry = _joinGeometry(pieces, start, destination);
    final distance = legs.fold<double>(
      0,
      (sum, leg) => sum + leg.distanceMetres,
    );
    return RouteResult(
      request: request,
      graph: graph,
      graphProvenance: provenance,
      startPosition: start,
      destinationPosition: destination,
      legs: legs,
      geometry: geometry,
      distanceMetres: distance,
      cost: totalCost,
      diagnostics: RoutingDiagnostics(
        startSnap: startSnap,
        destinationSnap: destinationSnap,
        nodesExpanded: nodesExpanded,
        edgesConsidered: edgesConsidered,
        heuristicEnabled: useHeuristic,
        usedSameEdgeRoute: path == null,
        routedDistanceMetres: distance,
        routeCost: totalCost,
      ),
    );
  }

  void _validate(RouteRequest request) {
    _pathfinder.validateConstraintContext(request.constraintContext);
    if (spatialIndex.graphIssue != null) {
      throw RouteFailureException(
        RouteFailureReason.invalidGraphState,
        spatialIndex.graphIssue!,
      );
    }
    if (spatialIndex.edgeCount == 0) {
      throw const RouteFailureException(
        RouteFailureReason.graphUnavailable,
        'The road graph has no edges',
      );
    }
    final snap = request.maxSnapDistanceMetres;
    if (!(snap > 0) || !snap.isFinite) {
      throw RouteFailureException(
        RouteFailureReason.invalidRequest,
        'maxSnapDistanceMetres must be positive and finite, got $snap',
      );
    }
    if (!_isValid(request.start)) {
      throw RouteFailureException(
        RouteFailureReason.invalidCoordinate,
        'Invalid start coordinate ${request.start}',
        endpoint: RouteEndpoint.start,
      );
    }
    if (!_isValid(request.destination)) {
      throw RouteFailureException(
        RouteFailureReason.invalidCoordinate,
        'Invalid destination coordinate ${request.destination}',
        endpoint: RouteEndpoint.destination,
      );
    }
  }

  static bool _isValid(SourceCoordinate c) =>
      c.latitude.isFinite &&
      c.longitude.isFinite &&
      c.latitude.abs() <= 90 &&
      c.longitude.abs() <= 180;

  void _requireMatch(
    SnapAttempt attempt,
    RouteEndpoint endpoint,
    RouteRequest request,
    RoutingDiagnostics diagnostics,
  ) {
    if (attempt.position != null) return;
    final label = endpoint == RouteEndpoint.start ? 'start' : 'destination';
    if (attempt.nearestDistanceMetres == null) {
      throw RouteFailureException(
        endpoint == RouteEndpoint.start
            ? RouteFailureReason.startNotMatched
            : RouteFailureReason.destinationNotMatched,
        'No road geometry near the $label coordinate',
        endpoint: endpoint,
        diagnostics: diagnostics,
      );
    }
    throw RouteFailureException(
      RouteFailureReason.snapDistanceExceeded,
      'Nearest road to the $label is '
      '${attempt.nearestDistanceMetres!.toStringAsFixed(1)} m away; maximum is '
      '${request.maxSnapDistanceMetres} m',
      endpoint: endpoint,
      diagnostics: diagnostics,
    );
  }

  /// Policy cost of an anchor leg, or null if forbidden. Zero-length legs
  /// travel nothing and are free.
  double? _legCost(AnchorLeg leg, RouteRequest request) {
    if (leg.isEmpty) return 0;
    return _policyCost(
      leg.edge,
      TraversalContext(
        request: request,
        kind: leg.effectiveKind,
        traversedMetres: leg.distanceMetres,
      ),
      request.policy,
    );
  }

  double? _fullEdgeCost(RoadEdge edge, RouteRequest request) => _policyCost(
        edge,
        TraversalContext(
          request: request,
          kind: TraversalKind.fullEdge,
          traversedMetres: edge.lengthMetres,
        ),
        request.policy,
      );

  double? _policyCost(
    RoadEdge edge,
    TraversalContext context,
    RoutingPolicy policy,
  ) {
    final constraints = context.request.constraintContext;
    if (constraints != null &&
        !graph.canTraverseEdge(
          edge.id,
          constraints.selection,
          satisfiedConditions: constraints.satisfiedConditions,
        )) {
      return null;
    }
    if (!policy.canTraverse(edge, context)) return null;
    final cost = policy.cost(edge, context);
    if (cost.isNaN || cost.isInfinite || cost < 0) {
      throw RouteFailureException(
        RouteFailureReason.invalidPolicy,
        'Policy returned invalid cost $cost for edge ${edge.id}',
      );
    }
    return cost;
  }

  void _addAnchorLeg(
    List<RouteLeg> legs,
    List<List<SourceCoordinate>> pieces,
    AnchorLeg leg,
    SnappedRoadPosition start,
    SnappedRoadPosition destination,
    RouteRequest request,
    double cost, {
    bool keepEmpty = false,
  }) {
    if (leg.isEmpty && !keepEmpty) return;
    legs.add(
      RouteLeg(
        edge: leg.edge,
        kind: leg.effectiveKind,
        startOffsetMetres: leg.startOffset,
        endOffsetMetres: leg.endOffset,
        distanceMetres: leg.distanceMetres,
        cost: cost,
      ),
    );
    final coordinates = leg.geometry.coordinates;
    switch (leg.kind) {
      case TraversalKind.startPartial:
        pieces.add(
          leg.geometry.slice(
            leg.startOffset,
            start.coordinate,
            leg.endOffset,
            coordinates.last,
          ),
        );
      case TraversalKind.destinationPartial:
        pieces.add(
          leg.geometry.slice(
            leg.startOffset,
            coordinates.first,
            leg.endOffset,
            destination.coordinate,
          ),
        );
      case TraversalKind.sameEdgePartial:
        pieces.add(
          leg.geometry.slice(
            leg.startOffset,
            start.coordinate,
            leg.endOffset,
            destination.coordinate,
          ),
        );
      case TraversalKind.fullEdge:
        pieces.add(coordinates);
    }
  }

  /// Concatenates pieces in order, dropping coordinates equal to the one
  /// before, and pins the ends to the snapped start and destination.
  static List<SourceCoordinate> _joinGeometry(
    List<List<SourceCoordinate>> pieces,
    SnappedRoadPosition start,
    SnappedRoadPosition destination,
  ) {
    final result = <SourceCoordinate>[start.coordinate];
    for (final piece in pieces) {
      for (final coordinate in piece) {
        if (coordinate != result.last) result.add(coordinate);
      }
    }
    if (result.last != destination.coordinate) {
      result.add(destination.coordinate);
    }
    return result;
  }
}
