---
name: main-roads-data
description: Work with Main Roads WA source data, ingestion, provenance, geometry, or CRS contracts.
---

# Main Roads WA data

- Main Roads WA ArcGIS data is an external source, not a generic routing model.
  Keep source attributes and their interpretation in Main Roads adapters,
  compilers, and models, not generic pathfinding algorithms.
- Preserve source provenance, raw attributes needed by the canonical model,
  location and geometry metadata, and applicable CRS/transformation contracts.
  Exact coordinate equality is meaningful only within the same recorded contract.
- Validate source assumptions and reject malformed or contradictory data rather
  than silently broadening eligibility. Do not invent undocumented field
  semantics; derive them from repository code, tests, docs, and validated probes.
- Start with `README.md`, `lib/features/navigation/source/main_roads/`,
  `test/features/navigation/source/main_roads/`, and `tool/README.md`.
  Use the Tandem Drive skill for network-specific rules.
- To run the schema probe when local service access is blocked, dispatch
  `.github/workflows/main-roads-schema-probe.yaml` and inspect the report's
  completeness in the `main-roads-schema-investigation` artifact.
