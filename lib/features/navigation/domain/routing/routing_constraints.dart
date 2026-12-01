/// A selected network within a source-neutral vehicle/network family.
class NetworkSelection {
  const NetworkSelection(this.family, this.network);

  final String family;
  final String network;
}

/// Explicit, source-neutral permissions for one routing query.
class RoutingConstraintContext {
  RoutingConstraintContext({
    required this.selection,
    Set<String> satisfiedConditions = const {},
  }) : satisfiedConditions = Set.unmodifiable(satisfiedConditions);

  final NetworkSelection selection;
  final Set<String> satisfiedConditions;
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
    Map<String, Iterable<String>> validNetworks = const {},
  })  : edges = Map.unmodifiable({
          for (final entry in edges.entries)
            entry.key: List<RoutingConstraint>.unmodifiable(entry.value),
        }),
        turns = Map.unmodifiable({
          for (final entry in turns.entries)
            entry.key: List<RoutingConstraint>.unmodifiable(entry.value),
        }),
        validNetworks = Map.unmodifiable({
          for (final entry in validNetworks.entries)
            entry.key: Set<String>.unmodifiable(entry.value),
        }) {
    for (final constraint in [
      for (final restrictions in this.edges.values) ...restrictions,
      for (final restrictions in this.turns.values) ...restrictions,
    ]) {
      final registeredNetworks = this.validNetworks[constraint.family];
      if (registeredNetworks == null ||
          !registeredNetworks.containsAll(constraint.networks)) {
        throw ArgumentError(
          'Constraint references an unregistered family or network',
        );
      }
    }
  }

  final Map<String, List<RoutingConstraint>> edges;
  final Map<GraphTurn, List<RoutingConstraint>> turns;
  final Map<String, Set<String>> validNetworks;

  bool get isEmpty => edges.isEmpty && turns.isEmpty && validNetworks.isEmpty;

  bool isValidSelection(NetworkSelection selection) =>
      validNetworks[selection.family]?.contains(selection.network) ?? false;

  bool canTraverseEdge(
    String edgeId,
    NetworkSelection selection, {
    Set<String> satisfiedConditions = const {},
  }) =>
      isValidSelection(selection) &&
      (edges[edgeId] ?? const <RoutingConstraint>[]).every(
        (constraint) => constraint.allows(selection, satisfiedConditions),
      );

  bool canTraverseTurn(
    GraphTurn turn,
    NetworkSelection selection, {
    Set<String> satisfiedConditions = const {},
  }) =>
      isValidSelection(selection) &&
      (turns[turn] ?? const <RoutingConstraint>[]).every(
        (constraint) => constraint.allows(selection, satisfiedConditions),
      );
}
