# Main Roads layer 78 identity investigation

## Observation

On 2026-12-03, the schema probe's `--identity-only` run could not connect to
the Main Roads service in this sandbox. All four requests failed: service
metadata, layer metadata, Esri JSON and GeoJSON. DNS resolution of the service
hostname also failed. The machine-readable result is
`tool/output/main_roads_schema_summary.json`; no service metadata or feature
values were observed in this run.
This initial capture predates the probe's failure-query recording; the current
probe includes the attempted query parameters even when a request fails.

Reproduce with `dart run tool/main_roads_schema_probe.dart --identity-only`.
The generated report and JSON record the query parameters and independent
request outcomes. For a full schema investigation omit `--identity-only`.
The manually dispatched Main Roads schema probe workflow uploads both files.

## Decision and limitations

The previously documented live GeoJSON response omitted `GlobalID`; this run
cannot establish whether Esri JSON or another supported representation returns
an authoritative stable identifier. A sample or field name alone cannot prove
stability. Obtain metadata and matched representation samples from a network
with access, then verify identity semantics and stability across revisions.

Until then production retains its unique, non-empty string `GlobalID`
requirement and fails closed. `OBJECTID` remains a pagination completeness
check, not graph or provenance identity. No routing or association semantics
are inferred from this investigation.
