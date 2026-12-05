# Tool: interactive graph visualizer

This is a standalone Flutter entry point, not part of the application or its normal test suite. From the repository root, with a current stable Flutter SDK:

```bash
flutter pub get
flutter run -d chrome -t tool/graph_visualizer.dart
```

See the root README and the tool UI for its controls, constraints and safety limitations. The visualizer remains manual, diagnostic-only tooling and does not establish compliant routing.

To run its isolated checks explicitly:

```bash
flutter test tool/graph_visualizer/visualizer_test.dart
```

# Tool: Main Roads schema probe

Read-only research tooling for the Main Roads service. It does not modify production behaviour. See the root README and durable investigation documents for the identity and coherence decisions.

## Tests (no network)

```bash
flutter test test/tool/main_roads_schema_probe_test.dart
flutter test test/tool/main_roads_coherence_test.dart
```

# Tool: Main Roads topology probe

Read-only research tooling for Layer 78 physical geometry topology. It is not imported by `lib/`. It builds no `RoadGraph`, snaps no coordinates, creates no junctions and does not interpret `MAX_NETWORK`, network eligibility or restrictions.

## Run (live service)

```bash
flutter pub get
dart run tool/main_roads_topology_probe.dart
```

Options: `--output-report=PATH`, `--output-json=PATH`.

## Endpoint-to-segment diagnostic

For each valid source-part endpoint that does not already have an exact endpoint partner on another feature, the probe searches for finite segments belonging to other source features within 10 m. It uses a spatial candidate index rather than comparing every endpoint with every segment.

The JSON records:

- exact shared endpoint and eligible endpoint counts;
- endpoints with and without a candidate inside the radius;
- nearest finite-segment and nearest-interior distance buckets;
- nearest target location kind and ROAD / ROUTE_NE_ID relation;
- indexed, oversized-fallback, candidate and comparison counts;
- skipped malformed-part and zero-length-segment counts;
- bounded details containing source and target identities, projected coordinate, distance, bucket, projection parameter and target location kind.

Equal-distance candidates are selected deterministically by target `GlobalID`, part index and segment index. Detail truncation does not truncate aggregate measurements.

Distance buckets are: exact/on-segment, >0-0.1 m, >0.1-0.5 m, >0.5-1 m, >1-2 m, >2-5 m, >5-10 m, and no candidate within 10 m.

These measurements are diagnostic geometry evidence only. They are not proof of connectivity, permission to snap, an at-grade junction, network eligibility or restriction semantics. The probe does not select a production snapping tolerance, split features or modify routing.

## Tests (no network)

```bash
flutter test test/tool/main_roads_topology_probe_test.dart
flutter test test/tool/endpoint_segment_proximity_test.dart
flutter test test/tool/topology_report_proximity_test.dart
```

Full verification remains:

```bash
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test
```
