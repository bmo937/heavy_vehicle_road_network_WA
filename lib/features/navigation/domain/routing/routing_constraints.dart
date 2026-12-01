/// A selected network within a source-neutral vehicle/network family.
class NetworkSelection {
  const NetworkSelection(this.family, this.network);

  final String family;
  final String network;
}

/// A restriction applying to an explicit set of networks in one family.
///
/// A non-null condition must be explicitly satisfied by the caller. Source
/// records are retained for auditing, not interpreted by the routing core.
class RoutingConstraint {
  RoutingConstraint({
    required this.family,
    required Iterable<String> networks,
    required this.source,
    this.condition,
  }) : networks = Set.unmodifiable(networks);

  final String family;
  final Set<String> networks;
  final Object source;
  final String? condition;

  bool allows(NetworkSelection selection, Set<String> satisfiedConditions) =>
      family != selection.family ||
      !networks.contains(selection.network) ||
      (condition != null && satisfiedConditions.contains(condition));
}

/// A directed movement through a node, identified by its two directed edges.
typedef GraphTurn = (String incomingEdgeId, String outgoingEdgeId);

/// Immutable edge and movement restrictions independent of their source.
class RoutingConstraints {
  RoutingConstraints({
    Map<String, Iterable<RoutingConstraint>> edges = const {},
    Map<GraphTurn, Iterable<RoutingConstraint>> turns = const {},
  })  : edges = Map.unmodifiable({
          for (final entry in edges.entries)
            entry.key: List<RoutingConstraint>.unmodifiable(entry.value),
        }),
        turns = Map.unmodifiable({
          for (final entry in turns.entries)
            entry.key: List<RoutingConstraint>.unmodifiable(entry.value),
        });

  final Map<String, List<RoutingConstraint>> edges;
  final Map<GraphTurn, List<RoutingConstraint>> turns;

  bool canTraverseEdge(
    String edgeId,
    NetworkSelection selection, {
    Set<String> satisfiedConditions = const {},
  }) =>
      (edges[edgeId] ?? const <RoutingConstraint>[]).every(
        (constraint) => constraint.allows(selection, satisfiedConditions),
      );

  bool canTraverseTurn(
    GraphTurn turn,
    NetworkSelection selection, {
    Set<String> satisfiedConditions = const {},
  }) =>
      (turns[turn] ?? const <RoutingConstraint>[]).every(
        (constraint) => constraint.allows(selection, satisfiedConditions),
      );
}
