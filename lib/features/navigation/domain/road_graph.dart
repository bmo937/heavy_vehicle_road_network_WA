import 'road_edge.dart';
import 'road_node.dart';
import 'routing/routing_constraints.dart';

/// An immutable directed graph of [RoadNode]s and [RoadEdge]s.
///
/// Invariants enforced at construction (violations throw [ArgumentError]):
/// - node IDs are unique;
/// - edge IDs are unique;
/// - edge lengths are non-negative;
/// - every edge's `fromNodeId` and `toNodeId` refer to a node in the graph.
/// - source geometry, when present, starts and ends at the directed nodes.
///
/// Lookups of unknown IDs return null (or an empty list for outgoing edges);
/// they never throw.
class RoadGraph {
  factory RoadGraph({
    required Iterable<RoadNode> nodes,
    required Iterable<RoadEdge> edges,
    RoutingConstraints? constraints,
    Object? sourceSnapshot,
  }) {
    final nodesById = <String, RoadNode>{};
    for (final node in nodes) {
      if (nodesById.containsKey(node.id)) {
        throw ArgumentError('Duplicate node id: ${node.id}');
      }
      nodesById[node.id] = node;
    }

    final edgesById = <String, RoadEdge>{};
    final outgoing = <String, List<RoadEdge>>{};
    for (final edge in edges) {
      if (edgesById.containsKey(edge.id)) {
        throw ArgumentError('Duplicate edge id: ${edge.id}');
      }
      if (edge.lengthMetres < 0) {
        throw ArgumentError('Edge ${edge.id} has a negative length');
      }
      if (!nodesById.containsKey(edge.fromNodeId)) {
        throw ArgumentError(
          'Edge ${edge.id} references missing from-node: ${edge.fromNodeId}',
        );
      }
      if (!nodesById.containsKey(edge.toNodeId)) {
        throw ArgumentError(
          'Edge ${edge.id} references missing to-node: ${edge.toNodeId}',
        );
      }
      final geometry = edge.mainRoadsSource?.geometry;
      if (geometry != null) {
        final from = nodesById[edge.fromNodeId]!;
        final to = nodesById[edge.toNodeId]!;
        if (geometry.first.latitude != from.latitude ||
            geometry.first.longitude != from.longitude ||
            geometry.last.latitude != to.latitude ||
            geometry.last.longitude != to.longitude) {
          throw ArgumentError(
            'Edge ${edge.id} source geometry does not match its directed nodes',
          );
        }
      }
      edgesById[edge.id] = edge;
      outgoing.putIfAbsent(edge.fromNodeId, () => []).add(edge);
    }

    final graphConstraints = constraints ?? RoutingConstraints();
    for (final edgeId in graphConstraints.edges.keys) {
      if (!edgesById.containsKey(edgeId)) {
        throw ArgumentError('Constraint references missing edge: $edgeId');
      }
    }
    for (final turn in graphConstraints.turns.keys) {
      final incoming = edgesById[turn.$1];
      final outgoingEdge = edgesById[turn.$2];
      if (incoming == null ||
          outgoingEdge == null ||
          incoming.toNodeId != outgoingEdge.fromNodeId) {
        throw ArgumentError('Constraint references invalid turn: $turn');
      }
    }
    return RoadGraph._(
      Map.unmodifiable(nodesById),
      Map.unmodifiable(edgesById),
      Map.unmodifiable({
        for (final entry in outgoing.entries)
          entry.key: List<RoadEdge>.unmodifiable(entry.value),
      }),
      graphConstraints,
      sourceSnapshot,
    );
  }

  const RoadGraph._(
    this._nodesById,
    this._edgesById,
    this._outgoingByNodeId,
    this.constraints,
    this.sourceSnapshot,
  );

  final Map<String, RoadNode> _nodesById;
  final Map<String, RoadEdge> _edgesById;
  final Map<String, List<RoadEdge>> _outgoingByNodeId;
  final RoutingConstraints constraints;

  /// Opaque identity of the source snapshot used by a source-specific compiler.
  final Object? sourceSnapshot;

  Iterable<RoadNode> get nodes => _nodesById.values;
  Iterable<RoadEdge> get edges => _edgesById.values;

  /// The node with [id], or null if there is none.
  RoadNode? nodeById(String id) => _nodesById[id];

  /// The edge with [id], or null if there is none.
  RoadEdge? edgeById(String id) => _edgesById[id];

  /// Evaluates a graph edge against the attached, source-neutral constraints.
  bool canTraverseEdge(
    String edgeId,
    NetworkSelection selection, {
    Set<String> satisfiedConditions = const {},
  }) =>
      _edgesById.containsKey(edgeId) &&
      constraints.canTraverseEdge(
        edgeId,
        selection,
        satisfiedConditions: satisfiedConditions,
      );

  /// Evaluates a connected directed movement, without performing pathfinding.
  bool canTraverseTurn(
    GraphTurn turn,
    NetworkSelection selection, {
    Set<String> satisfiedConditions = const {},
  }) {
    final incoming = _edgesById[turn.$1];
    final outgoing = _edgesById[turn.$2];
    return incoming != null &&
        outgoing != null &&
        incoming.toNodeId == outgoing.fromNodeId &&
        constraints.canTraverseTurn(
          turn,
          selection,
          satisfiedConditions: satisfiedConditions,
        );
  }

  /// Edges that can be travelled away from [nodeId], in insertion order.
  /// Empty for a dead-end or unknown node.
  List<RoadEdge> outgoingEdges(String nodeId) =>
      _outgoingByNodeId[nodeId] ?? const [];

  /// The node an [edge] leads to. Null if [edge] is not part of this graph.
  RoadNode? destinationOf(RoadEdge edge) =>
      _edgesById[edge.id] == edge ? _nodesById[edge.toNodeId] : null;
}
