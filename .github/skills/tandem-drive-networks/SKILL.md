---
name: tandem-drive-networks
description: Change or review Main Roads Tandem Drive network eligibility, bridges, or intersection restrictions.
---

# Tandem Drive Networks 1–10

- Networks are data-driven. Road eligibility is
  `selectedNetwork <= maxNetwork`; constraint applicability is inclusive:
  `minNetwork <= selectedNetwork <= maxNetwork`.
- Consolidate bridges by physical `STR_NO` and intersection restrictions by
  `NO_NODE_ID` plus exact raw `CONDITION`. Multiple conditions at one physical
  node remain separate movement restrictions. Preserve the raw condition text;
  do not parse free text into executable turn rules.
- Reject internal gaps, invalid network labels, conflicting records, and
  contradictory source data. Do not generalise Network 1's special semantics
  to Networks 2–10 or other vehicle/network families.
- Full bridge traversal and turn-restriction enforcement are not implemented;
  do not add them unless explicitly requested.
- Inspect `tandem_drive_network.dart`, `tandem_drive_constraints.dart`, and
  their tests under `test/features/navigation/source/main_roads/`, as well as
  the routing and Main Roads data skills.
