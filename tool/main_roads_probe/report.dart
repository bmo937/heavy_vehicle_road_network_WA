import 'dart:convert';

/// Renders a concise Markdown report from the summary map. Pure function.
String renderReport(Map<String, dynamic> s) {
  final b = StringBuffer()
    ..writeln('# Main Roads HVS schema investigation')
    ..writeln()
    ..writeln('Research evidence only. Nothing here is a routing rule.')
    ..writeln()
    ..writeln('- Source service: `${s['sourceService']}`')
    ..writeln('- Generated (UTC): ${s['generatedAt']}')
    ..writeln('- Regenerate: `dart run tool/main_roads_schema_probe.dart'
        '${s['coherenceOnly'] == true ? ' --coherence-only' : s['identityOnly'] == true ? ' --identity-only' : ''}`')
    ..writeln();

  final failed = (s['failedLayers'] as Map).cast<String, dynamic>();
  final incomplete = (s['incompleteLayers'] as Map).cast<String, dynamic>();
  if (s['coherenceOnly'] == true) {
    final evidence = s['layer78CoherenceEvidence'] as Map?;
    final decision = evidence?['decision'] ?? 'no evidence';
    final status =
        decision == 'observational repeatability and ID/count consistency only'
            ? decision
            : 'INCOMPLETE - $decision';
    b.writeln('**Coherence investigation: $status** '
        '(not proof of an immutable source snapshot).');
  } else if (s['identityOnly'] == true) {
    final success =
        (s['layer78IdentityEvidence'] as Map?)?['allRequestsSuccessful'] ==
            true;
    b.writeln(
        '**Identity-only run: ${success ? 'sample requests succeeded' : 'INCOMPLETE'}** '
        '(full-layer investigation was not run).');
  } else if (s['allLayersCompleteAndSuccessful'] == true &&
      (s['layer78IdentityEvidence'] == null ||
          (s['layer78IdentityEvidence'] as Map)['allRequestsSuccessful'] ==
              true)) {
    b.writeln(
        '**Run status: pagination ended without a reported transfer limit** '
        '(snapshot completeness was not independently verified).');
  } else {
    b.writeln('**Run status: INCOMPLETE - do not rely on this report.**');
    for (final e in failed.entries) {
      b.writeln('- Layer ${e.key} FAILED: ${e.value}');
    }
    for (final e in incomplete.entries) {
      b.writeln('- Layer ${e.key} partial: ${e.value}');
    }
  }
  b.writeln();

  String json(Object? o) => const JsonEncoder.withIndent('  ').convert(o);
  void block(String title, Object? o) {
    b
      ..writeln('### $title')
      ..writeln()
      ..writeln('```json')
      ..writeln(json(o))
      ..writeln('```')
      ..writeln();
  }

  void layerTable(String heading, Map<String, dynamic>? layers) {
    if (layers == null) return;
    b
      ..writeln('## $heading')
      ..writeln()
      ..writeln('| Layer | Name | Records | Complete |')
      ..writeln('|---|---|---|---|');
    for (final e in layers.entries) {
      final l = e.value as Map;
      b.writeln(
          '| ${e.key} | ${l['name']} | ${l['recordCount']} | ${l['complete']} |');
    }
    b.writeln();
    for (final e in layers.entries) {
      final l = Map<String, dynamic>.from(e.value as Map);
      block(
          'Layer ${e.key}: ${l['name']}',
          l
            ..remove('layerId')
            ..remove('name'));
    }
  }

  if (s['layer78'] != null) {
    final l = Map<String, dynamic>.from(s['layer78'] as Map);
    b.writeln('## Layer 78 - Tandem Drive 1-10 All Networks\n');
    block('Summary', l);
  }
  if (s['layer78IdentityEvidence'] != null) {
    b.writeln('## Layer 78 identity evidence\n');
    b.writeln('Metadata declarations and bounded query samples are separate. '
        'Each request includes its URI and parameters, including failures. '
        'Samples are not a complete snapshot and do not establish stability '
        'or a common source revision. Matching OBJECTIDs are observational, '
        'not stable graph identities.\n');
    block('Metadata and representation samples', s['layer78IdentityEvidence']);
    b.writeln('Production currently consumes GeoJSON only. Using Esri JSON '
        'would require preserving all existing CRS, transformation, pagination, '
        'count, OBJECTID, topology and provenance checks; a sample does not '
        'establish that this is possible. Production remains fail closed '
        'without a verified stable GlobalID contract.\n');
  }
  if (s['layer78CoherenceEvidence'] != null) {
    b.writeln('## Layer 78 coherence evidence\n');
    b.writeln('Count and ID-set agreement and immediate repeated responses '
        'are observations, not revision pinning or proof of immutable snapshot '
        'coherence. The ID set is sorted client-side, not a durable identity. '
        'HTTP cache validators and edit dates are not assumed to pin query '
        'requests. Full raw declarations, responses, request parameters, '
        'timestamps and relevant HTTP headers follow.\n');
    block('Coherence experiment', s['layer78CoherenceEvidence']);
  }
  layerTable(
      'Bridges (29, 34, 74)', (s['bridges'] as Map?)?.cast<String, dynamic>());
  layerTable('With/Without Conditions (31, 32, 36, 37, 76, 77)',
      (s['conditions'] as Map?)?.cast<String, dynamic>());
  layerTable('Intersections (30, 35, 75)',
      (s['intersections'] as Map?)?.cast<String, dynamic>());
  if (s['maxNetworkComparison'] != null) {
    b.writeln('## MAX_NETWORK comparison\n');
    block('Evidence', s['maxNetworkComparison']);
  }
  b.writeln('## Limitations\n');
  b
    ..writeln(
        '- Identity samples request geometry but do not validate topology, intersections or joins; other schema queries omit geometry.')
    ..writeln(
        '- Attribute pagination relies on the service transfer-limit flag; counts and OBJECTID sets are not independently verified by this schema probe.')
    ..writeln(
        '- "Ambiguous" means multiple layer-78 candidates; no candidate was forced.')
    ..writeln(
        '- Blank condition fields are not evidence of an unrestricted road.')
    ..writeln('- Textual observations need later semantic interpretation.');
  return b.toString();
}
