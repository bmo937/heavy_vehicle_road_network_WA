/// Adds endpoint-to-segment proximity findings to the human-readable topology
/// report. The machine-readable summary remains the source of truth.
String enrichTopologyReportWithEndpointSegmentProximity(
  String report,
  Map<String, dynamic> summary,
) {
  final analysis = summary['analysis'] as Map<String, dynamic>?;
  final proximity =
      analysis?['endpointSegmentProximity'] as Map<String, dynamic>?;
  if (proximity == null) return report;

  final segmentBuckets = proximity['nearestSegmentDistanceBuckets'] as Map;
  final interiorBuckets = proximity['nearestInteriorDistanceBuckets'] as Map;
  final locations = proximity['nearestLocationKinds'] as Map;
  final roadRelation = proximity['byRoadRelation'] as Map;
  final details = proximity['details'] as List;

  final b = StringBuffer()
    ..writeln('## I.1 Endpoint-to-segment proximity')
    ..writeln()
    ..writeln(
      'For each valid-part endpoint, this diagnostic searches for the nearest '
      'finite segment belonging to another source feature within '
      '${proximity['searchRadiusMetres']} m, excluding exact contacts at '
      'target vertices already represented in shared-vertex evidence. '
      'The represented target-vertex contact count counts source endpoints '
      'and overlaps the eligible population.',
    )
    ..writeln()
    ..writeln('| Measure | Count |')
    ..writeln('|---|---:|')
    ..writeln(
      '| Source endpoints with represented exact target-vertex contacts | '
      '${proximity['representedExactTargetVertexContactCount']} |',
    )
    ..writeln(
      '| Eligible valid-part endpoints | ${proximity['eligibleEndpointCount']} |',
    )
    ..writeln(
      '| Endpoints with a foreign-segment candidate within radius | '
      '${proximity['endpointsWithCandidateWithinRadius']} |',
    )
    ..writeln(
      '| Endpoints without a foreign-segment candidate within radius | '
      '${proximity['endpointsWithoutCandidateWithinRadius']} |',
    )
    ..writeln(
        '| Indexed finite segments | ${proximity['indexedSegmentCount']} |')
    ..writeln(
      '| Oversized fallback segments | ${proximity['oversizedSegmentCount']} |',
    )
    ..writeln('| Candidate segment references | '
        '${proximity['candidateSegmentCount']} |')
    ..writeln('| Cross-feature segment comparisons | '
        '${proximity['segmentComparisonCount']} |')
    ..writeln('| Skipped zero-length segments | '
        '${proximity['zeroLengthSegmentCount']} |')
    ..writeln('| Skipped malformed parts | '
        '${proximity['malformedPartCount']} |')
    ..writeln()
    ..writeln('Nearest finite-segment distance: ${_inlineMap(segmentBuckets)}')
    ..writeln()
    ..writeln(
      'Nearest segment-interior distance: ${_inlineMap(interiorBuckets)}',
    )
    ..writeln()
    ..writeln('Nearest target location: ${_inlineMap(locations)}')
    ..writeln()
    ..writeln('By ROAD / ROUTE_NE_ID relation: ${_inlineMap(roadRelation)}')
    ..writeln()
    ..writeln(
      'Detail records: ${details.length}'
      '${proximity['detailsTruncated'] == true ? ' (TRUNCATED)' : ''} '
      'in the JSON.',
    )
    ..writeln()
    ..writeln(
      '**Decision boundary:** proximity is diagnostic geometry evidence only. '
      'It is not proof of connectivity, permission to snap, an at-grade '
      'junction, network eligibility or restriction semantics. No coordinate '
      'was snapped, no feature was split and no junction was created.',
    )
    ..writeln();

  var enriched = report;
  const insertionPoint = '## J. Topology implications';
  if (enriched.contains(insertionPoint)) {
    enriched = enriched.replaceFirst(
      insertionPoint,
      '${b.toString()}## J. Topology implications',
    );
  } else {
    enriched = '$enriched\n${b.toString()}';
  }

  enriched = enriched.replaceAll(
    'endpoint-to-segment proximity (not measured)',
    'endpoint-to-segment proximity (measured; see section I.1)',
  );
  enriched = enriched.replaceAll(
    'near-collinear overlaps and endpoint-to-segment near-misses (no tolerance is applied)',
    'near-collinear overlaps; whether endpoint-to-segment near-misses represent true junctions (no tolerance is applied)',
  );
  return enriched;
}

String _inlineMap(Map values) => values.isEmpty
    ? 'none'
    : values.entries.map((e) => '${e.key}: ${e.value}').join('; ');
