# Main Roads layer 78 identity investigation

This is the earlier failed sandbox observation, not the successful
[live report](main_roads_schema_identity_live_2026-12-03.md) and
[JSON](../tool/output/main_roads_schema_identity_live_2026-12-03.json).
See the root README for the identity decision based on the live evidence.

## Observation

On 2026-12-03, the schema probe's `--identity-only` run could not connect to
the Main Roads service in this sandbox. All four requests failed: service
metadata, layer metadata, Esri JSON and GeoJSON. DNS resolution of the service
hostname also failed. The machine-readable result is
`tool/output/main_roads_schema_summary.json`; no service metadata or feature
values were observed in this run.
The updated probe was rerun on 2026-12-03 at 22:47 UTC: all four requests
again failed with `connectionError` and no HTTP status. The accompanying JSON
records the exact attempted URI and parameters for every request. It is
INCOMPLETE, not authoritative metadata or a representation sample.

Repeat with `dart run tool/main_roads_schema_probe.dart --identity-only
--output-report=/tmp/main_roads_report.md --output-json=/tmp/main_roads_summary.json`.
The generated report and JSON record the query parameters and independent
request outcomes. For a full schema investigation omit `--identity-only`.
In Actions, manually dispatch **Main Roads schema probe**, select the desired
ref and `identity-only`, then download the `main-roads-schema-investigation`
artifact, even if the run fails. Select `full` for the older full investigation.

## Decision and limitations

The previously documented live GeoJSON response omitted `GlobalID`; this run
cannot establish whether layer 78 declares Global ID, Object ID, unique ID or
supported query formats, nor whether Esri JSON or another representation
returns an authoritative stable identifier. A sample or field name alone cannot
prove stability or full-dataset uniqueness. Obtain service and layer metadata
and matched representation samples from a network with access, then verify
identity semantics and stability across revisions.

The production loader accepts GeoJSON only. An Esri JSON identity observation
cannot be used directly: any future conversion must preserve the existing CRS
and transformation contract, pagination, count and OBJECTID completeness,
exact topology and provenance checks. No evidence here establishes that such a
conversion is safe or that the source has a stable identifier.

Until then production retains its unique, non-empty string `GlobalID`
requirement and fails closed. `OBJECTID` remains a pagination completeness
check, not graph or provenance identity. No routing or association semantics
are inferred from this investigation.
