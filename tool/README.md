# Tool: interactive graph visualizer

This is a standalone Flutter entry point, not part of the application or its
normal test suite. From the repository root, with a current stable Flutter SDK:

```bash
flutter pub get
flutter run -d chrome -t tool/graph_visualizer.dart
```

Chrome needs internet access to load the actual Main Roads layer 78, and the
service must allow the browser's cross-origin requests (CORS). A proxy, browser
policy or service outage can prevent loading; errors are shown in the tool.
Alternatively use `flutter run -d linux -t tool/graph_visualizer.dart` with
Linux desktop build prerequisites installed; desktop is not subject to browser
CORS. Loading fetches the complete layer and can take minutes and substantial
memory; compilation and the initial drawing/index creation can pause the UI.
Dataset buttons are disabled until a live load succeeds or fails.

Choose **Open synthetic demonstration** for an offline example, or **Load
actual layer 78** for the real graph. Choose a network, drag to pan and use the
wheel/pinch to zoom. Tap two eligible road nodes (zoom in to select), then
**Calculate route**. **Fit graph to view** resets pan and zoom. Changing network
or filter clears the endpoints and route.
Blue denotes eligible edges, grey optionally shows filtered edges, orange marks
blocked graph edge constraints, red diamonds mark prohibited directed turns,
dark dots mark eligible nodes, green/purple mark endpoints and magenta shows
returned route geometry. At broad zoom levels dots are sampled to keep large
graphs responsive; zoom in to see more. Node selection searches all eligible
nodes even when their dots are sampled. The selected node's first 12 outgoing
directed edges and source road metadata are shown in the side panel; edge
eligibility alone does not establish that a turn is permitted. The
route can fail for disconnected or restricted endpoints; no automatic topology
joins are made. Before routing, the tool checks that the engine's coordinate
snap attaches each endpoint to the selected node ID. If it snaps to a different
node or an edge interior (for example at coincident disconnected nodes or
crossing geometry), the tool reports an ambiguous snap rather than showing a
misleading route. A point with no match is also reported as a failure. This
check does not join roads or change how the routing engine snaps.

The synthetic graph, coordinates, bridge and turn are invented. The bridge
blocks BC in networks 3–10 unless the synthetic condition switch is on. The
AB → BC turn is prohibited in networks 6–10 even with that switch on. Both
are enforced by the existing graph constraint and routing APIs; the alternative
road is AD → DC. The switch is not an approval of a real bridge condition.

The live graph uses the existing layer-78 loader and `TandemDriveRoutingPolicy`
(`MAX_NETWORK`) only. **It is not a compliance or safety assessment**, including
for Network 1: the verified Network 1 exclusion list and bridge/intersection
bindings do not exist in production. No live restrictions are invented, loaded
as graph associations, or represented by the synthetic switch. Network 1's
MAX_NETWORK view is only a metadata visualization, not its eligibility rule.
The source retrieval's mixed-revision and exact-topology limitations in the
root README also apply.

Choose a network and **Load selected network diagnostics** to retrieve its
complete navigation data via the production repository, compile its road
snapshot and run `MainRoadsAssociationAnalyzer`. The panel shows outcome counts,
source and revision limitations, and previous/next feature details including
candidate edge IDs, node IDs, distances and possible directed movements.
Source points are cyan for one candidate, amber for multiple candidates and red
for no candidates. Selected candidate edges or nodes are purple. Malformed or
provenance-invalid features may lack a safely drawable point; inspect their
details and counts instead. Polyline matches require an exactly shared
consecutive segment and do not establish full coverage. Analysis uses a 30 m
point search radius, not an authoritative matching tolerance.

After loading diagnostics, choose **Copy diagnostic JSON** and paste the
clipboard into a file for comparison. The export includes network and source
contracts, outcome counts, original features, candidate identities and
measurements, reasons and limitations. Object keys and diagnostic collections
are ordered deterministically; retrieval timestamps are omitted because they
are not source revisions. Coordinates and other source arrays retain their
original order. This artefact is not evidence of route compliance.

Candidates are diagnostic only: even a unique candidate does not become a
restriction, and category names or possible turns do not establish access
semantics. No common source revision or verified Network 1 exclusion list is
available. Loading a different network clears the displayed diagnostic report;
load that network's data explicitly. Live routing still uses the existing
metadata-only policy and must not be interpreted as compliant routing.

On 2026-12-03, a live layer-78 GeoJSON query returned features without the
`GlobalID` required by the existing road parser. In that case the shared
retrieval fails before diagnostics can be displayed; no partial graph is
published. This affects the existing live graph loader as well. Resolving the
source identity contract is separate from inferring diagnostic associations.
The loader now reports a typed `MainRoadsNetworkIdentityException` containing
the source contract and structured parser failure when layer 78 has missing,
invalid or duplicate `GlobalID`; it does not substitute `OBJECTID`. The
standalone visualizer remains manual and uses the same fail-closed loader.

To run the visualizer's isolated checks explicitly (not part of `flutter test`):

```bash
flutter test tool/graph_visualizer/visualizer_test.dart
```

# Tool: Main Roads schema probe

Read-only research tooling. Not imported by `lib/`; does not touch the production service URL.

Source: `https://gisservices.mainroads.wa.gov.au/arcgis/rest/services/OpenData/HVS_Networks_DataPortal/MapServer`
(not the `HVS_Networks_2_DataPortal` service used by `lib/providers/network_data_service.dart`).

Layers: 78; 29-32; 34-37; 74-77. Attribute-only (`returnGeometry=false`) paginated GET queries, sequential with a short delay.

## Run (live service)

```
flutter pub get
dart run tool/main_roads_schema_probe.dart
```

Options: `--output-report=PATH`, `--output-json=PATH`, `--sample-limit=N` (default 3).

Writes `docs/main_roads_schema_investigation.md` and `tool/output/main_roads_schema_summary.json`.
Exits with code 2 and marks the report INCOMPLETE if any layer fails or pagination is partial.
The schema probe relies on the transfer-limit flag and does not independently
verify counts or OBJECTID sets. Its pagination status is not a guarantee of
complete-snapshot retrieval; production uses stricter checks.

For the identity investigation alone, use `--identity-only` (also exits 2 if
any identity request fails). It records service and layer metadata separately
from bounded, ordered layer-78 Esri JSON and GeoJSON geometry-query samples.
Each request records its exact URI and parameters even on failure. Complete
metadata responses preserve declarations and field definitions; samples preserve
raw attributes, response metadata, missing/invalid counts, and duplicate counts
after trimming non-empty string GlobalIDs as the production parser does.
The comparison groups only exact integer OBJECTIDs and identifies ambiguous or
unmatched observations without assuming that representations or revisions are
equivalent. It is not a complete snapshot: sample uniqueness, matching
OBJECTIDs, or a field name alone does not prove stable provenance. Repeat across
authoritative source revisions before considering any production contract
change. The full probe includes the same identity section; failures remain
visible in the report and cause a nonzero exit.

In GitHub Actions, manually run **Main Roads schema probe** on the desired ref,
selecting `coherence-only` (the default), `identity-only` or `full`. Download the
`main-roads-schema-investigation` artifact from that run, including failed
runs. Outputs are written to a fresh runner-temporary directory, so an early
failure cannot publish checked-in stale evidence. A successful identity-only
run means the four bounded requests succeeded, not that stable identity or
full-dataset uniqueness was established. The workflow does not modify the
service or publish a generated branch.

The [live report](../docs/main_roads_schema_identity_live_2026-12-03.md) and
[JSON](output/main_roads_schema_identity_live_2026-12-03.json) preserve the
successful [PR #53 identity-only run](https://github.com/bmo937/heavy_vehicle_road_network_WA/actions/runs/47230835536)
unchanged. They record generation at 2026-12-03 23:49:59 UTC, the source
service, exact request URIs and parameters, and bounded observations—not a
full-layer or revision-stability test. See the root README for the separate
identity decision; production still requires `GlobalID` and fails closed.

The default-path [sandbox report](../docs/main_roads_schema_investigation.md)
and [JSON](output/main_roads_schema_summary.json) preserve a different,
failed 2026-12-03 run in which the hostname could not be resolved. They are
not the successful live evidence. Use explicit `--output-report` and
`--output-json` paths to avoid overwriting these historical captures when
rerunning the probe; a new live run observes a potentially different revision.

### Layer 78 coherence experiment

The [durable PR #55 coherence decision](../docs/main_roads_layer_78_coherence_decision.md)
records the successful live run and closes the investigation on observational
evidence only. Do not reopen the snapshot/revision-pinning path without
materially new authoritative Main Roads capabilities or evidence.

To investigate new evidence, run **Main Roads schema probe** with
`mode=coherence-only`, then download the `main-roads-schema-investigation`
artifact, including for a failed run. Artifacts expire after 14 days. Never
overwrite the PR #53 live evidence or the separate failed sandbox capture.
To reproduce locally without overwriting either:

```bash
flutter pub get
dart run tool/main_roads_schema_probe.dart --coherence-only \
  --output-report=/tmp/main-roads-coherence/report.md \
  --output-json=/tmp/main-roads-coherence/summary.json
```

The read-only experiment records before/after service and layer metadata,
explicit absent declarations, HTTP status, relevant response headers, UTC
times, exact query URIs, raw responses, count, sorted full ID sets before and
after, two bounded ordered geometry pages and a repeat of the first page.
The ID set may be large; geometry retrieval is limited to two pages of 10.
Pagination queries run only when query, pagination and ordering capabilities
are explicitly declared. If historic-moment querying is advertised and the
layer supplies an integer `editingInfo.lastEditDate`, the probe also tries
count, IDs and a first page using that source date as `historicMoment`. An
edit date is not a source-issued snapshot token. Replica/extract and other
capabilities are recorded but no state-changing job is created. Examine raw
responses and declarations before drawing any conclusion; absence, malformed
values, HTTP failures and contradictory transfer-limit flags are not success.
The generated JSON and Markdown use identical evidence; timestamps reflect
observations, not source revisions.

| Evidence outcome | Decision |
| --- | --- |
| Source-issued revision pinning and immutable complete retrieval conclusively established | Independently verify the source contract, then design and test an explicit end-to-end provenance contract. This probe does not automatically grant production permission. |
| Only immediate repeatability and count/ID-set consistency observed | Observational only: contents may still come from different revisions; no immutable snapshot proof. |
| Unsupported, contradictory, failed or inconclusive | Request further authoritative evidence; production stays fail-closed. |

The recorded live experiment did not establish a source-issued immutable
retrieval boundary. Even a successful historic query does not prove retention,
immutability, or complete pinned paging. Production still requires verified
unique `GlobalID`; `OBJECTID` is not cross-revision identity. Enabling a
snapshot-scoped model would additionally require complete retrieval, cache
separation, graph transfer/rebinding and verified constraint boundaries.

## Tests (no network)

```
flutter test test/tool/main_roads_schema_probe_test.dart
flutter test test/tool/main_roads_coherence_test.dart
```

# Tool: Main Roads topology probe

Read-only research tooling for layer 78 PHYSICAL geometry topology. Not imported by `lib/`. It builds no `RoadGraph`, snaps no coordinates, creates no junctions and does not interpret `MAX_NETWORK`, network eligibility or restrictions.

Retrieves all layer-78 features with geometry (`where=1=1`, `outFields=*`, `returnGeometry=true`, `outSR=4326`, `f=geojson`), paginated by `OBJECTID`. All pages are merged into one FeatureCollection and parsed with the production `MainRoadsNetworkParser` (so duplicate-GlobalID detection spans all pages). The run is INCOMPLETE (exit code 2, no analysis) if any page fails, pagination is partial, the retrieved count differs from the service's `returnCountOnly` total, or the parser rejects any feature.

## Run (live service)

```
flutter pub get
dart run tool/main_roads_topology_probe.dart
```

Options: `--output-report=PATH`, `--output-json=PATH`. Writes `docs/main_roads_topology_investigation.md` and `tool/output/main_roads_topology_summary.json`.

Cloud: run the manually triggered **Main Roads topology probe** workflow (Actions tab -> Run workflow). Successful COMPLETE runs publish the two result files to `generated/topology-investigation`, so the latest COMPLETE investigation can be read through the GitHub repository API without downloading an Actions artifact. Incomplete or failed runs do not modify that branch. The `main-roads-topology-investigation` artifact is still uploaded for diagnostics, including failed or incomplete runs where files exist. The generated branch contains research output only; it is not production application state.

## Method notes

- Distances in metres use haversine on lon/lat degrees; exact equality (identical doubles) is kept separate from distance buckets.
- Endpoint proximity: grid candidate filter, 10 m search radius.
- Crossings: uniform lon/lat grid -> bounding-box filter -> exact segment intersection (axis-scaling invariant, no tolerance). Crossings are not junctions.

## Tests (no network)

```
flutter test test/tool/main_roads_topology_probe_test.dart
```

## Endpoint-to-segment diagnostic

For each valid source-part endpoint, the topology probe searches finite segments
belonging to other source features within 10 m, excluding exact contacts at
target vertices already represented in shared-vertex evidence. When invoked
directly, the analyzer skips and counts parts with fewer than two vertices or
non-finite coordinates as malformed. The live end-to-end probe instead fails
closed during parsing of such parts, before the analyzer runs. Endpoints with
exact foreign-feature vertex contacts remain eligible; the represented-contact
count includes contacts with target endpoints or internal vertices and counts
each source endpoint at most once. It uses a spatial candidate index rather than
comparing every endpoint with every segment.

The nearest point is located by a local planar projection, and the reported
distance to that point uses haversine metres. Exact collinear contacts are
identified from the source coordinates without a snapping tolerance.

The JSON includes aggregate counts of eligible endpoints and source endpoints
with a represented exact target-vertex contact
(`representedExactTargetVertexContactCount`); endpoints with and without a candidate;
deterministic distance buckets; target location kinds;
ROAD / ROUTE_NE_ID relations; index, fallback, candidate and comparison counts;
malformed-part and zero-length-segment counts. Represented exact contacts and
endpoints without a retained candidate have aggregate counts only. Bounded
detail records are emitted only for endpoints with a retained candidate, with
source/target identity, projected coordinate, distance, bucket and target
location evidence. Equal-distance candidates are selected deterministically by
target `GlobalID`, part index and segment index. Detail truncation does not
truncate aggregate measurements.

These measurements are diagnostic geometry evidence only. They are not proof
of connectivity, permission to snap, an at-grade junction, network eligibility
or restriction semantics. The probe does not select a production snapping
tolerance, split features or modify routing.

Dedicated offline checks:

```bash
flutter test test/tool/endpoint_segment_proximity_test.dart
flutter test test/tool/endpoint_segment_proximity_boundary_test.dart
flutter test test/tool/topology_report_proximity_test.dart
```
