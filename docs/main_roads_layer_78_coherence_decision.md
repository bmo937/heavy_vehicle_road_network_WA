# Layer 78 coherence investigation decision

The successful [PR #55 coherence-only Actions run](https://github.com/bmo937/heavy_vehicle_road_network_WA/actions/runs/47293991089)
used commit `d310f4981f4504f37ef139339b2d9624c308c953`. Its report was
generated at 2026-12-04 08:02:32 UTC against the Main Roads
[HVS Networks MapServer](https://gisservices.mainroads.wa.gov.au/arcgis/rest/services/OpenData/HVS_Networks_DataPortal/MapServer),
layer 78. The run's `main-roads-schema-investigation` artifact contains the
full request/response evidence while it is retained; this document preserves
the decisive findings after the artifact expires. The earlier
[identity capture](main_roads_schema_identity_live_2026-12-03.md) and
[failed sandbox observation](main_roads_schema_investigation.md) are separate.

## Observed evidence

- The service and layer metadata, count, ID-set and page requests succeeded.
  Layer 78 advertised `Query,Map,Data`, pagination and ordering. The count
  query reported **10,025** features; the unique OBJECTID sets before and
  after paging each contained 10,025 IDs and agreed.
- Ordered Esri JSON geometry queries (`where=1=1`, `outFields=*`,
  `returnGeometry=true`, `orderByFields=OBJECTID`, `f=json`) returned two
  pages of 10 at offsets 0 and 10. Their IDs were 1–10 and 11–20 respectively,
  consistent with the ordered ID set. The immediate repeat of the first page
  matched. Only these bounded geometry pages were retrieved, not the complete
  feature contents.
- Before and after metadata responses compared unchanged. Layer metadata
  reported `isDataArchived: false`, and
  `archivingInfo: {supportsQueryWithHistoricMoment: false,
  startArchivingMoment: -1}`. It also reported `isDataVersioned: false` and
  omitted `editingInfo` / `lastEditDate`. The probe therefore did not attempt
  a `historicMoment` query. These are layer metadata values; absent
  declarations are not inferred to be false.

## Decision and boundary

The outcome is **observational repeatability and ID/count consistency only**.
Unchanged metadata, equal ID sets and repeated bounded pages do not establish
that all feature attributes and geometries came from one immutable revision.
Source revision pinning and immutable snapshot coherence were **not
established**. The reported archiving capabilities do not provide a
historic-moment retrieval path for this layer in this observation; the run
does not prove that no future source capability could do so.

Close this feasibility investigation on the present evidence. Do not reopen
the snapshot/revision-pinning path without materially new authoritative Main
Roads capabilities or evidence of an immutable, complete retrieval boundary.
Timestamps, ETags, hashes, edit dates and client-side tokens cannot manufacture
that guarantee.

`OBJECTID` remains snapshot-local/observational evidence for retrieval checks
only; it must not be promoted to durable cross-revision identity. Production's
verified non-empty, unique `GlobalID` contract and fail-closed behaviour remain
unchanged. No graph identity, routing, restriction or Network 1 semantics are
changed by this decision.
