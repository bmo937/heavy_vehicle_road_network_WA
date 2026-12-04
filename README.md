# Roads Map (Heavy Vehicles Road Network WA)

Flutter application for viewing and interacting with Western Australia heavy vehicle road network data using MapLibre.

## Overview

Roads Map provides a map-first experience for heavy vehicle route planning and network exploration. The app combines:

- MapLibre map rendering and style switching.
- Road network and POI layer filtering.
- Place search and location lookup.
- Feature tap details (for roads, incidents, services, and related map entities).
- Persisted app settings and map selections using Hive.

## Tech Stack

- Flutter (stable channel, with its bundled Dart SDK)
- Riverpod and Hooks Riverpod for state management
- Hive CE for local persistence
- MapLibre GL for map display and interaction
- Dio for network requests
- Freezed and Json Serializable for typed models

## Project Structure

Primary directories:

- `lib/widgets/`: UI screens and composable widgets (map, navigation panel, feature display)
- `lib/providers/`: app and map state, layer coordination, network/POI selections
- `lib/services/`: external services (traffic, places, online layers)
- `lib/features/navigation/`: source parsing and directed road graph models
- `lib/models/`: data models and generated adapters/serializers
- `lib/utils/`: constants, map style utilities, icon and layer helpers
- `assets/`: JSON configs, icons, fonts, and geo assets

The Main Roads edge builder accepts an explicitly selected source part and
inclusive vertex range; it does not discover junctions or build a graph.
Each edge retains the original feature attributes and its own ordered geometry.
Reversing an edge reverses its geometry, not the source attributes or their
feature-wide SLK and distance ranges. The edge builder does not interpret
network metadata.

The production Main Roads layer-78 loader records the source WKID, requested
output WKID, and any datum transformation in its load result. Exact coordinate
identity is only meaningful within the same recorded CRS and transformation
contract; coordinates from different contracts must not be joined by equality.

`MainRoadsRoadGraphLoader` connects the loader to the exact-topology compiler
and returns a `MainRoadsRoadGraphResult` holding the graph and the
`MainRoadsNetworkSourceContract` of the data it was built from. Graphs are only
compiled after a fully successful load; retrieval, CRS and parse failures
propagate and never produce a partial or empty graph.

### Routing core

`RoutingEngine` (`lib/features/navigation/application/routing/`) routes between
two coordinates over one immutable `RoadGraph`. It builds a grid spatial index
of edge geometry once, snaps each coordinate onto the nearest point of an edge
polyline (query-scoped; it never joins roads or changes topology), attaches the
snapped points as temporary partial-edge anchors, and runs A* over directed
edges. `RouteResult` carries ordered legs/edges, detailed geometry, distance in
metres, the source graph/provenance and diagnostics; failures throw
`RouteFailureException` with a typed `RouteFailureReason`.

An exact endpoint snap attaches to that graph node, without requiring a reverse
edge. Partial legs are measured along their clipped geometry. A* falls back to
Dijkstra if stored edge lengths are shorter than their node-to-node chords or
the policy does not provide a positive lower bound on cost per metre. The
spatial index traverses cells along each segment, including boundary touches;
its cell size must be finite and at least 180 / 2^52 degrees. Non-finite edge
lengths are reported as invalid graph state before indexing.

Eligibility and cost come from a `RoutingPolicy` on the `RouteRequest`
(`canTraverse` / `cost`); the default is every edge traversable at its physical
distance. `TandemDriveRoutingPolicy(TandemDriveNetwork(n))` can instead be
supplied on a request: it permits Main Roads edges only when their valid
`MAX_NETWORK` is at least the selected network (1–10). Unknown or invalid
source metadata is excluded. It does not interpret `NETWORK_CATEGORY` or
generalize Network 1's special exclusion-road semantics. The search never
reads Main Roads attributes. `MainRoadsRoadGraphResult.createRoutingEngine()`
keeps the `MainRoadsNetworkSourceContract` on results.

`MainRoadsTandemDriveConstraintLoader` retrieves the authoritative bridge and
intersection layers for Tandem Drive Networks 1–10 from the configured Main
Roads service. It uses `MainRoadsNetworkLoader`'s stable-OBJECTID, pagination,
and CRS checks and creates one complete `TandemDriveConstraintBatch` per
network and kind, including successfully retrieved empty layers. It returns
immutable compiled constraints and the source contract for every retrieved
layer. Retrieval failures never become empty batches.

`TandemDriveConstraintCompiler` groups bridges by `STR_NO` and restrictions by
`NO_NODE_ID` and exact raw `CONDITION`. It rejects conflicting service/CRS/
transformation contracts, malformed or conflicting records, and gaps in
network membership. Each constraint retains its inclusive applicability
interval, location, raw condition and immutable original features with layer
provenance. Conditions are not parsed.

`TandemDriveGraphConstraints` translates those records into source-neutral graph
constraints. The caller must bind it to the exact `MainRoadsNetworkLoadResult`,
provide the 20 constraint-layer source contracts, a complete Network 1
excluded-feature list with its provenance, bridge-to-directed-edge bindings and
intersection-to-directed-turn bindings. Constrained compilation must use that
same load result; bare segment lists, different road snapshots, and conflicting
source/CRS contracts are rejected. These associations must be verified
externally: point proximity, feature-wide SLK ranges and free-text conditions
do not establish an exact graph association or a turn direction. Network 1
alone uses the separately sourced exclusion list; Networks 2–10 use layer 78's
`MAX_NETWORK`. Bridge and turn applicability remains explicit and independent
of that road threshold.

`RoadGraph.canTraverseEdge` and `canTraverseTurn` evaluate the attached
constraints for a registered `NetworkSelection`; unregistered families and
networks fail closed. A conditional bridge is blocked unless the caller
explicitly supplies its `bridgeCondition` token after verifying the exact raw
source condition. Turn mappings identify prohibited movements; the raw
condition is retained for audit rather than interpreted as code. These APIs
evaluate whole graph edges and movements, not clipped partial-edge positions.
`GraphPathfinder.search`, `isReachable` and `RouteRequest` accept an explicit
`RoutingConstraintContext` containing a registered `NetworkSelection` and
exact satisfied condition tokens. Constrained graphs require this context;
missing or unregistered selections fail closed, including zero-edge routes.
Search enforces edge and directed-turn constraints, retaining distinct incoming
edges at intersections. The engine also checks non-empty partial-edge and
same-edge traversals against whole-edge constraints and enforces turns at
partial-edge boundaries. It does not infer a starting turn or a finishing turn
at an exact node. Unconstrained callers need no context. The existing
`TandemDriveRoutingPolicy` on an unconstrained graph still checks only road
metadata; its route results are not bridge- or turn-compliant. No automatic
source association is included.

### Application state

`roadGraphProvider` and `routeProvider`
(`lib/features/navigation/application/state/routing_providers.dart`) expose the
routing stack through Riverpod. `roadGraphProvider` loads the layer-78 graph
once through `MainRoadsRoadGraphLoader` and yields `RoadGraphLoading`,
`RoadGraphReady` (compiled result plus one shared `RoutingEngine`) or
`RoadGraphFailure` (original error retained; `reload()` retries).
`routeProvider.notifier.calculate(RouteRequest)` passes the request unchanged
to that engine and yields `RouteIdle`, `RouteCalculating`, `RouteSuccess`,
`RouteFailure` (typed `RouteFailureException`), `RouteGraphUnavailable` (graph
not ready; no routing attempted) or `RouteUnexpectedError`. The loader and
engine factory are replaceable via `roadGraphSourceProvider` and
`routingEngineFactoryProvider`, so tests need no network.
Graph state changes reset route state and cancel pending calculations.

### Navigation data architecture

Map display and navigation use different retrieval strategies and must not be
mixed:

```
Map rendering
  -> viewport/bounding-box Main Roads retrieval (lib/providers/network_data_service.dart)

Navigation road/network data
  -> complete network-scoped retrieval of layer 78

Navigation constraint source data
  -> complete network-specific Bridges / Intersections /
     With Conditions / Without Conditions retrieval

Main Roads association diagnostics
  -> production exact-topology graph compiled from that same road snapshot
  -> reports candidate relationships without attaching constraints

RoutingEngine
  -> remains generic
```

Navigation retrieval never depends on the map viewport. It reuses
`MainRoadsNetworkLoader.loadFeatureCollection`, so ArcGIS pagination,
`maxRecordCount`, `exceededTransferLimit`, OBJECTID stability, count checks and
source-CRS/datum-transformation validation are identical to the layer-78 loader;
a truncated or failed page fails the whole retrieval.

Layer 78 additionally requires a non-empty, unique string `GlobalID` for each
road feature: graph IDs, source provenance and verified restriction bindings use
that identity. `OBJECTID` proves pagination completeness for the retrieved
snapshot; the available evidence does not establish it as an equivalent stable
feature identity. Missing, invalid or duplicate `GlobalID` therefore fails the
complete load with `MainRoadsNetworkIdentityException`, retaining the layer
source contract and structured parser failure; no partial graph or navigation
data is published. A live response observed on 2026-12-03 omitted `GlobalID`;
this remains unsupported until the source identity contract can be verified.
Other network layers retain their raw source attributes and their existing
per-operation validation; no replacement identity is inferred.

#### Layer 78 identity decision

The preserved [live report](docs/main_roads_schema_identity_live_2026-12-03.md)
and [JSON](tool/output/main_roads_schema_identity_live_2026-12-03.json)
contain the exact requests and captured responses from the successful
2026-12-03 identity-only investigation. The
[PR #53 Actions run](https://github.com/bmo937/heavy_vehicle_road_network_WA/actions/runs/47230835536)
is supplementary provenance. The separate
[sandbox report](docs/main_roads_schema_investigation.md) and
[JSON](tool/output/main_roads_schema_summary.json) record an earlier failed
run, not the live capture. The successful run is not a full-layer or
revision-stability test. Its layer metadata declared:

- Layer 78 is a polyline feature layer, with `Query,Map,Data`, a maximum
  record count of 2000, and pagination and ordering support. The service and
  layer advertised JSON, geoJSON and PBF.
- `OBJECTID` has type `esriFieldTypeOID` and a unique `OBJECTID` index
  (`R340462_pk`). There were no `objectIdField`, `objectIdFieldName`,
  `globalIdField`, `globalIdFieldName`, or `uniqueIdField` properties in the
  response, and no `GlobalID` field. `ROUTE_NE_ID`, the SLK and distance
  fields, and `MAX_NETWORK` are doubles; `ROAD` and `ROAD_NAME` are strings.
  The response also listed a unique index on `GEOLOC`; it does not declare a
  durable road identity or a safe attribute/geometry composite key.
- `isDataVersioned` and `isDataArchived` were false and
  `supportsQueryWithHistoricMoment` was false; service-level
  `supportsHistoricMoment` was false. Editing-info and edit-fields-info
  properties were absent. `canModifyLayer: true` is not evidence that the data
  is immutable or that a caller can pin a data revision.
- Both ten-feature samples omitted `GlobalID`; their integer OBJECTIDs 1–10
  matched. Neither that match nor the index proves identity across revisions,
  or that separately requested pages and representations share a revision.

These are distinct guarantees:

| Guarantee | Required identity and current boundary |
| --- | --- |
| Features within a verified retrieval | A unique identifier scoped to that retrieval can suffice. The loader checks the count, unique OBJECTID sets before and after paging, and exact agreement with retrieved IDs; these checks establish ID-set completeness, not that feature contents came from one source revision. |
| Graph edges and slices | Deterministic feature, part, vertex-range and direction identifiers suffice within the same immutable road snapshot. Today the compiler derives them from `GlobalID`; coordinate node IDs additionally depend on the recorded CRS/transformation contract. |
| Rebinding the exact road snapshot | The load result's opaque snapshot token survives isolate transfer; rebinding rejects a different load result, even if its contents look equal. This token identifies the assembled result, not an authoritative Main Roads revision. Diagnostics and constraint attachment also check the original graph/snapshot provenance. |
| Cross-revision identity | Matching a road or reusing an authoritative binding across independent source revisions needs a separately verified stable source identity and revision relationship. A validated non-empty unique string alone does not prove that stability. |
| Verified constraints | Bridge edge IDs, intersection turns and Network 1 exclusions must be independently verified against the specific road snapshot and applicable constraint sources. Snapshot-scoped identifiers can refer to an explicitly verified same-snapshot binding, but cannot justify carrying that binding to another retrieval; candidates and proximity do not verify it. |

**Decision:** retain the current `GlobalID` requirement and fail-closed
production path. An OBJECTID-based graph key, even namespaced by the existing
snapshot token, would distinguish assembled loads but would not prove that
their pages represent a coherent source snapshot: an attribute or geometry can
change without changing the count or OBJECTID set. Nor does an OBJECTID
establish a durable identity for rebinding across revisions. A hash or
composite of validated attributes and geometry has the same snapshot problem;
duplicates, edits, geometry representation and CRS transformations also prevent
inferring a stable source identity from it. Hashing the assembled result would
identify those bytes, not prove their common revision or verify a restriction.

Before enabling snapshot-scoped graph identity, obtain reproducible,
layer-specific evidence and a retrieval mechanism that pins an immutable
revision or otherwise authoritatively guarantees a consistent complete
snapshot. The [PR #55 coherence decision](docs/main_roads_layer_78_coherence_decision.md)
closes that feasibility investigation on observational evidence only; reopen
it only for materially new authoritative Main Roads capabilities or evidence.
Then explicitly namespace feature and graph IDs to that snapshot,
retain the pagination/count/uniqueness checks, and keep cross-revision
identity and verified bindings separate and fail-closed. The current cache,
worker-isolate transfer and diagnostics protect against mixing assembled
results; they do not supply a source revision. No visualiser-only fallback or
change to routing and Network 1 semantics is warranted by this evidence.

- `NavigationLayerCatalogue` resolves a Tandem Drive network (1–10) to its four
  layers from the existing `assets/menu_assets.json` catalogue (no second layer
  list) and rejects missing, duplicated or inconsistent entries.
- `MainRoadsNavigationDataSource` retrieves the complete layers.
  `NavigationNetworkData` keeps the road network and the Bridges, Intersections,
  With Conditions and Without Conditions datasets as separate **source**
  datasets, with each layer's `MainRoadsNetworkSourceContract` and the assembly
  time. It is published only when every layer succeeded. Source GeoJSON is
  recursively copied and frozen so callers cannot corrupt cached features,
  properties or coordinates.
- `NavigationDataRepository` is the session cache. It is keyed by
  `NavigationNetworkKey` (service, network, layer ids, output CRS, datum
  transformation, accepted source WKIDs), so Network 3 → 4 → 3 reuses Network 3.
  Concurrent requests share one in-flight retrieval. `refresh` and `clear`
  supersede in-flight retrievals; a superseded retrieval never writes to the
  cache. The layer-78 road network is shared across networks within the cache.
- `navigationDataProvider` (`NavigationDataIdle`, `Loading`, `Ready`,
  `Failure`) exposes the state; `select(network)` and `refresh()` drive it.
  Nothing downloads until a network is selected, and widgets hold no transport
  code.
- `selectedAssociationDiagnosticsProvider` is an opt-in observer of the app's
  selected layer. For Tandem Drive Networks 1–10 it selects the corresponding
  navigation data and analyses a graph compiled from that exact road snapshot;
  other selected families yield an unsupported state. It exposes idle, loading,
  ready, limited and failure states. Refresh using
  `navigationDataProvider.notifier.refresh()` re-fetches and re-analyses the
  current network. Superseded retrievals and analyses cannot replace the
  current selection. The existing route graph and route calculations are not
  modified by these observations.

On native platforms diagnostic graph compilation and analysis run together in a
Flutter worker isolate. The trusted result is rebound to the original road
snapshot and validated graph on return; generation and snapshot guards discard
stale successes and failures, including after disposal. Started workers are
not cancelled and can overlap during rapid changes. Isolate transfer and
reconstructing the graph still consume time and memory on the calling isolate.
Flutter web runs `compute` on the calling event loop, so large analyses can
still block the UI there.

`MainRoadsAssociationAnalyzer` takes a `NavigationNetworkData` and the graph
compiled from its exact road load result. It checks the network, layer,
service, source CRS and transformation contracts before producing candidates.
Because the retrieval key does not carry an alias-equivalence contract, a
distinct source `latestWkid` is conservatively rejected even if a custom
loader was configured to accept that alias.
For bridge points it groups directed edges by their source road slice and
reports slices within a configurable radius (30 m by default); for intersections
it reports nearby connected graph nodes and their topologically possible
directed movements. With/Without Conditions polylines report road slices
sharing at least one exactly equal consecutive coordinate segment, not
necessarily complete feature coverage. These are geometric observations, not
verified associations. Unique means one candidate under the stated rule, not
one authoritative match. Each result retains its source feature and contract,
outcome, reason, candidates and distances where applicable. The report includes
outcome counts and semantic/revision limitations.

Ambiguous means multiple candidates satisfy the diagnostic rule; unmatched
means none do. Incompatible means the input or geometry could not be analysed,
and provenance mismatch means the source, graph snapshot or coordinate
contract could not be safely compared. None of these classifications establishes
whether travel is permitted. Even when all source contracts match, the
separately retrieved layers are not proven to share a revision.

The analyzer does not modify the graph, attach constraints, interpret free text
or infer access from layer names. Unmatched, ambiguous, malformed, incompatible
and provenance-invalid features remain unbound. Network 1's special inverse
restriction-list rule requires a separately verified exclusion list that this
retrieval does not provide; it is not applied or generalized to Networks 2–10.
No shared revision identifier exists, so equal service/CRS contracts or nearby
retrieval times are not proof that the datasets have the same revision. The
standalone visualizer can inspect these diagnostics; they do not change route
calculation or represent heavy-vehicle compliance.

### Planning a route

Open **Plan route** in the map navigation bar and enter start and destination
as WGS84 `latitude, longitude` coordinates. Opening the planner loads the road graph;
calculate to display the shortest-distance route and its distance. If roads are
still loading, calculate again when loading finishes. Loading failures can be
retried, and editing either coordinate or clearing the route removes the
previous result. The route is restored when the map style changes.

This route uses the default distance policy, not the selected map network. It
does **not** verify heavy-vehicle network eligibility, bridges, intersections,
or other restrictions; do not treat it as an approved heavy-vehicle route.

The production graph carries no Tandem Drive constraints because verified
bridge/intersection-to-graph bindings are not available. Requests with a
`RoutingConstraintContext` therefore fail with a typed `invalidRequest` rather
than routing unconstrained.

### Known limitation: mixed-revision retrieval

Layer 78 and each Tandem Drive constraint layer are retrieved with one or more
paginated requests. The loaders validate service-reported feature counts,
initial/final OBJECTID stability, retrieved OBJECTIDs, pagination completeness,
and source CRS before and after each layer retrieval. The public Main Roads
ArcGIS service does not expose a reliable dataset revision/snapshot identifier,
so a loader cannot prove every page—or all 20 constraint layers—came from the
same revision. If Main Roads changes source data during retrieval without
changing the affected OBJECTIDs or total feature count, a result could combine
revisions.

Accepted as a non-blocking residual risk. If suspected, reload the affected
dataset after the Main Roads update has completed. Revisit if inconsistent
topology or constraints are observed in production, Main Roads changes its
update behaviour, a reliable revision/snapshot mechanism becomes available, or
mixed retrievals prove frequent enough to justify stronger verification.

## Requirements

Install the following before running locally:

- Current stable Flutter SDK (satisfying `pubspec.yaml` and `pubspec.lock`)
- Dart SDK (bundled with Flutter)
- Android Studio or Xcode tooling (depending on target platform)
- A connected device or emulator/simulator

Copilot setup, CI, and the probe workflows follow the stable Flutter channel
without a fixed Flutter release pin. `pubspec.yaml` constrains the Dart SDK;
the committed `pubspec.lock` preserves application dependency versions and records
their effective minimum Dart and Flutter SDK requirements. Use a compatible SDK
rather than upgrading or downgrading dependencies for infrastructure-only work.

## Getting Started

1. Install dependencies:

```bash
flutter pub get
```

2. Generate Riverpod/Freezed/JSON/Hive code artifacts:

```bash
dart run build_runner build --delete-conflicting-outputs
```

3. Run the app:

```bash
flutter run
```

## Development Commands

Run static analysis:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

Regenerate code while developing:

```bash
dart run build_runner watch --delete-conflicting-outputs
```

## Local PR checks

Enable the version-controlled hooks in each fresh clone:

```powershell
git config core.hooksPath .githooks
git config --get core.hooksPath
```

The second command should print `.githooks`. Before a commit, the hooks check
Dart formatting and run `flutter analyze`. Before a push, they also run
`flutter test` and check the committed diff for whitespace errors against
`origin/main`, or local `main` if the remote-tracking branch is unavailable.
No fetch is required.

Run a local PR-style review from the repository root with:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tool/local_review.ps1
```

The review runs the full checks and shows branch commits and a diff summary.
Hooks and scripts are check-only by default: a formatting failure does not
save the reported changes. To save Dart formatting and rerun validation:

```powershell
# Format and run the fast commit checks.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tool/local_checks.ps1 -Mode Commit -FixFormat

# Or format and run the full local review.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tool/local_review.ps1 -FixFormat
```

`-FixFormat` formats all Dart files in the repository, then checks formatting
again and runs the usual validation. It never stages files. Review and stage
the resulting changes before retrying the commit; before retrying a push,
commit them too. The hooks remain check-only to protect partially staged edits.

Test the check scripts in isolation (no Flutter commands run):

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File test/tool/local_checks_test.ps1
```

Hooks can be bypassed with Git's `--no-verify` in an emergency, but should not
be bypassed routinely.

## Configuration Notes

- App initialization registers Hive adapters and opens required boxes before UI startup.
- The app is portrait-only (configured in `main.dart`).
- Google Places and map API keys are currently referenced from `lib/utils/constants.dart`.

## Security Recommendation

Move API keys out of source control before production use. Recommended approaches:

- pass keys via `--dart-define`
- load keys from secure platform configuration
- rotate keys and restrict by app signature/bundle identifier

## Build

Android release build:

```bash
flutter build apk --release
```

iOS release build:

```bash
flutter build ios --release
```

## Notes

- Generated files (`*.g.dart`) are expected and required for parts of the app to function.
- If map layers or menu assets appear out of sync, rerun code generation and restart the app.
