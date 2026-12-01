---
name: routing-architecture
description: Change or review routing policies, graph models, pathfinding, or navigation architecture.
---

# Routing architecture

- Keep generic A*, Dijkstra, and pathfinding independent of Main Roads semantics
  and source field names. Main Roads eligibility enters routing through
  `RoutingPolicy` and existing abstraction boundaries.
- Preserve separation between source ingestion and canonical modelling,
  routing policy, graph/pathfinder, and application/UI concerns.
- Before changing boundaries, inspect the implementation and regression tests:
  `lib/features/navigation/{source,domain,application}/` and
  `test/features/navigation/`. See the routing core section of `README.md`.
