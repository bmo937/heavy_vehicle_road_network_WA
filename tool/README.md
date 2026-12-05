# Tool: interactive graph visualizer

This is a standalone Flutter entry point, not part of the application or its normal test suite. From the repository root, with a current stable Flutter SDK:

```bash
flutter pub get
flutter run -d chrome -t tool/graph_visualizer.dart
```

Chrome needs internet access to load Main Roads layer 78 and the service must allow browser CORS. Alternatively use `flutter run -d linux -t tool/graph_visualizer.dart` with Linux desktop prerequisites. Loading the complete layer can take substantial time and memory.

Choose **Open synthetic demonstration** for an offline example or **Load actual layer 78** for the real graph. Choose a network, pan/zoom, select two eligible nodes and calculate a route. Blue denotes eligible edges, grey filtered edges, orange blocked constraints, red prohibited turns, dark dots eligible nodes, green/purple endpoints and magenta returned route geometry. Broad zoom levels sample dots for responsiveness, but selection still searches all eligible nodes.

The tool checks that coordinate snapping attaches endpoints to the selected node IDs. Ambiguous, edge-interior or missing matches are reported instead of displaying a misleading route. This diagnostic check does not join roads or change routing behaviour.

The synthetic bridge, turn and conditions are invented. The live graph uses the existing layer-78 loader and metadata-only `TandemDriveRoutingPolicy`. It is not a compliance or safety assessment. In particular, Network 1's `MAX_NETWORK` view is not its eligibility rule and Tandem Drive Network 1 semantics are not generalised.

Selected-network diagnostics use the production repository and `MainRoadsAssociationAnalyzer`. Candidate identities, measurements and possible movements remain diagnostic only. A unique candidate does not become a restriction, and no common source revision or verified Network 1 exclusion list is implied.

The live loader fails closed when required `GlobalID` values are missing, invalid or duplicated and does not substitute `OBJECTID`. The standalone visualizer uses the same contract.

Isolated checks:

```bash
flutter test tool/graph_visualizer/visualizer_test.dart
```

# Tool: Main Roads schema probe

Read-only research tooling. It is not imported by `lib/` and does not modify the production service.

Source: `https://<scrubbed-url-domain>/arcgis/rest/services/OpenData/HVS_Networks_DataPortal/MapServer%60

Layers: 78; 29-32; 34-37; 74-77. Queries are attribute-only, paginated GET requests.

## Run (live service)

```bash
flutter pub get
dart run tool/main_roads_schema_probe.dart
```

Options: `--output-report=PATH`, `--output-json=PATH`, `--sample-limit=N`.

The probe writes the schema investigation report and JSON summary. It exits with code 2 and marks the report INCOMPLETE if a layer fails or pagination is partial. Pagination evidence is not proof of complete immutable snapshot retrieval.

`--identity-only` records service/layer metadata and bounded Esri JSON and GeoJSON samples. Requests preserve exact parameters and raw evidence. Comparisons group exact integer `OBJECTID` values without treating them as durable identity. Sample uniqueness, matching IDs or a field name do not prove stable provenance.

The manually triggered **Main Roads schema probe** workflow supports coherence-only, identity-only and full modes. Outputs are diagnostic artefacts and do not modify the service or production contract.

The durable Layer 78 coherence decision remains closed on observational evidence. The experiment did not establish a source-issued immutable retrieval boundary. `GlobalID` remains required and `OBJECTID` is not cross-revision identity. Do not reopen snapshot/revision pinning without materially new authoritative evidence.

Offline checks:

```bash
flutter test test/tool/main_roads_schema_probe_test.dart
flutter test test/tool/main_roads_coherence_test.dart
```

# Tool: Main Roads topology probe

Read-only research tooling for Layer 78 physical geometry topology. It is not imported by `lib/`. It builds no `RoadGraph`, snaps no coordinates, creates no junctions and does not interpret `MAX_NETWORK`, eligibility or restrictions.

It retrieves all Layer 78 features with geometry, paginated by `OBJECTID`, merges pages and parses them with the production parser. The run is INCOMPLETE with no analysis if retrieval is partial, counts disagree or parsing rejects a feature.

## Run (live service)

```bash
flutter pub get
dart run tool/main_roads_topology_probe.dart
```

Options: `--output-report=PATH`, `--output-json=PATH`.

The manually triggered **Main Roads topology probe** workflow publishes complete research output to the generated investigation branch and uploads diagnostic artefacts. Incomplete runs do not publish generated branch state.

## Method notes

- Metre distances use lon/lat calculations; identical coordinate doubles remain distinguishable as exact equality.
- Endpoint proximity uses a grid candidate filter and 10 m search radius.
- Crossings use a uniform grid, bounding-box filter and exact segment intersection without tolerance. Crossings are not junctions.

## Endpoint-to-segment diagnostic

For each valid source-part endpoint without an exact endpoint partner on another feature, the probe searches finite segments belonging to other source features within 10 m. It uses a spatial candidate index rather than comparing every endpoint with every segment.

The JSON records:

- exact shared and eligible endpoint counts;
- endpoints with and without a candidate inside the radius;
- nearest finite-segment and nearest-interior distance buckets;
- target location kinds and ROAD / ROUTE_NE_ID relations;
- indexed, oversized-fallback, candidate and comparison counts;
- skipped malformed-part and zero-length-segment counts;
- bounded details with source/target identities, projected coordinate, distance, bucket, projection parameter and target location kind.

Equal-distance candidates are selected deterministically by target `GlobalID`, part index and segment index. Detail truncation does not truncate aggregate measurements.

Distance buckets are exact/on-segment, >0-0.1 m, >0.1-0.5 m, >0.5-1 m, >1-2 m, >2-5 m, >5-10 m and no candidate within 10 m.

These measurements are diagnostic geometry evidence only. They are not proof of connectivity, permission to snap, an at-grade junction, network eligibility or restriction semantics. The probe does not select a production snapping tolerance, split features or modify routing.

## Tests (no network)

```bash
flutter test test/tool/main_roads_topology_probe_test.dart
flutter test test/tool/endpoint_segment_proximity_test.dart
flutter test test/tool/endpoint_segment_proximity_boundary_test.dart
flutter test test/tool/topology_report_proximity_test.dart
```

Full verification:

```bash
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test
```
