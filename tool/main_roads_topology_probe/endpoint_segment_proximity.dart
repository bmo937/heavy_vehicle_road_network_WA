import 'dart:math' as math;
import 'dart:typed_data';

import 'package:roads_map/features/navigation/source/main_roads/main_roads_network_segment.dart';

import 'geo.dart';

class EndpointSegmentProximity {
  EndpointSegmentProximity({
    required this.eligibleEndpointCount,
    required this.representedExactTargetVertexContactCount,
    required this.withinRadiusCount,
    required this.withoutCandidateWithinRadius,
    required this.candidateSegmentCount,
    required this.segmentComparisonCount,
    required this.indexedSegmentCount,
    required this.oversizedSegmentCount,
    required this.zeroLengthSegmentCount,
    required this.malformedPartCount,
    required this.nearestSegmentDistanceBuckets,
    required this.nearestInteriorDistanceBuckets,
    required this.nearestLocationKinds,
    required this.byRoadRelation,
    required this.details,
    required this.detailsTruncated,
    required this.searchRadiusMetres,
  });

  final Map<String, int> byRoadRelation;
  final int candidateSegmentCount;
  final List<Map<String, dynamic>> details;
  final bool detailsTruncated;
  final int eligibleEndpointCount;
  final int representedExactTargetVertexContactCount;
  final int indexedSegmentCount;
  final int malformedPartCount;
  final Map<String, int> nearestInteriorDistanceBuckets;
  final Map<String, int> nearestLocationKinds;
  final Map<String, int> nearestSegmentDistanceBuckets;
  final int oversizedSegmentCount;
  final double searchRadiusMetres;
  final int segmentComparisonCount;
  final int withinRadiusCount;
  final int withoutCandidateWithinRadius;
  final int zeroLengthSegmentCount;

  Map<String, dynamic> toJson() => {
        'eligibleEndpointCount': eligibleEndpointCount,
        'representedExactTargetVertexContactCount':
            representedExactTargetVertexContactCount,
        'endpointsWithCandidateWithinRadius': withinRadiusCount,
        'endpointsWithoutCandidateWithinRadius': withoutCandidateWithinRadius,
        'candidateSegmentCount': candidateSegmentCount,
        'segmentComparisonCount': segmentComparisonCount,
        'indexedSegmentCount': indexedSegmentCount,
        'oversizedSegmentCount': oversizedSegmentCount,
        'zeroLengthSegmentCount': zeroLengthSegmentCount,
        'malformedPartCount': malformedPartCount,
        'searchRadiusMetres': searchRadiusMetres,
        'nearestSegmentDistanceBuckets': nearestSegmentDistanceBuckets,
        'nearestInteriorDistanceBuckets': nearestInteriorDistanceBuckets,
        'nearestLocationKinds': nearestLocationKinds,
        'byRoadRelation': byRoadRelation,
        'details': details,
        'detailsTruncated': detailsTruncated,
        'note':
            'Diagnostic only. Candidates are not junctions; no coordinate was snapped and no feature was split.',
      };
}

class _Endpoint {
  _Endpoint(this.feature, this.part, this.isStart, this.lat, this.lng);

  final int feature;
  final bool isStart;
  final double lat;
  final double lng;
  final int part;
}

class _Segment {
  _Segment(this.feature, this.part, this.index, this.a, this.b);

  final SourceCoordinate a;
  final SourceCoordinate b;
  final int feature;
  final int index;
  final int part;

  double get minLat => math.min(a.latitude, b.latitude);

  double get maxLat => math.max(a.latitude, b.latitude);

  double get minLng => math.min(a.longitude, b.longitude);

  double get maxLng => math.max(a.longitude, b.longitude);
}

class _Projection {
  const _Projection(this.distance, this.t, this.lat, this.lng, this.location);

  final double distance;
  final double lat;
  final double lng;
  final String location;
  final double t;
}

class _Match {
  const _Match(this.segment, this.projection);

  final _Projection projection;
  final _Segment segment;
}

Map<String, int> _distanceBuckets() => {
      '0 m': 0,
      '>0 to 0.1 m': 0,
      '>0.1 to 0.5 m': 0,
      '>0.5 to 1 m': 0,
      '>1 to 2 m': 0,
      '>2 to 5 m': 0,
      '>5 to 10 m': 0,
      '>10 m': 0,
    };

const _searchRadiusMetres = 10.0;

String _bucket(double d) {
  if (d == 0) return '0 m';
  if (d > _searchRadiusMetres) return '>10 m';
  return bucketForDistance(d, exact: false).label;
}

// Compare the orientation of the original binary64 coordinates exactly,
// without turning nearby points into contacts through a distance tolerance.
bool _exactlyOnSegment(_Endpoint p, _Segment s) {
  if (p.lat < s.minLat ||
      p.lat > s.maxLat ||
      p.lng < s.minLng ||
      p.lng > s.maxLng) {
    return false;
  }
  final bytes = ByteData(8);
  (BigInt, int) binary(double value) {
    bytes.setFloat64(0, value);
    final high = bytes.getUint32(0);
    final low = bytes.getUint32(4);
    final exponent = (high >> 20) & 0x7ff;
    var mantissa = (BigInt.from(high & 0xfffff) << 32) | BigInt.from(low);
    if (exponent != 0) mantissa |= BigInt.one << 52;
    if (high >> 31 != 0) mantissa = -mantissa;
    return (mantissa, exponent == 0 ? -1074 : exponent - 1075);
  }

  final values = [
    binary(p.lng),
    binary(p.lat),
    binary(s.a.longitude),
    binary(s.a.latitude),
    binary(s.b.longitude),
    binary(s.b.latitude),
  ];
  final exponent = values.map((v) => v.$2).reduce(math.min);
  final ints = values.map((v) => v.$1 << (v.$2 - exponent)).toList();
  return (ints[0] - ints[2]) * (ints[5] - ints[3]) ==
      (ints[1] - ints[3]) * (ints[4] - ints[2]);
}

_Projection _project(_Endpoint p, _Segment s) {
  final cosLat = math.max(0.05, math.cos(p.lat * math.pi / 180));
  final metresPerLng = metresPerDegreeLatitude * cosLat;
  final ax = (s.a.longitude - p.lng) * metresPerLng;
  final ay = (s.a.latitude - p.lat) * metresPerDegreeLatitude;
  final bx = (s.b.longitude - p.lng) * metresPerLng;
  final by = (s.b.latitude - p.lat) * metresPerDegreeLatitude;
  final dx = bx - ax;
  final dy = by - ay;
  final len2 = dx * dx + dy * dy;
  if (len2 == 0) {
    return const _Projection(double.infinity, 0, 0, 0, 'zeroLength');
  }
  final rawT = -(ax * dx + ay * dy) / len2;
  final t = rawT.clamp(0.0, 1.0).toDouble();
  final exact = _exactlyOnSegment(p, s);
  final location = exact
      ? 'segmentInterior'
      : t == 0
          ? 'segmentStart'
          : t == 1
              ? 'segmentEnd'
              : 'segmentInterior';
  final lat = exact
      ? p.lat
      : t == 0
          ? s.a.latitude
          : t == 1
              ? s.b.latitude
              : s.a.latitude + t * (s.b.latitude - s.a.latitude);
  final lng = exact
      ? p.lng
      : t == 0
          ? s.a.longitude
          : t == 1
              ? s.b.longitude
              : s.a.longitude + t * (s.b.longitude - s.a.longitude);
  return _Projection(
    haversineMetres(p.lat, p.lng, lat, lng),
    t,
    lat,
    lng,
    location,
  );
}

int _compareMatches(
  _Match a,
  _Match b,
  List<MainRoadsNetworkSegment> features,
) {
  final distance = a.projection.distance.compareTo(b.projection.distance);
  if (distance != 0) return distance;

  final globalId = features[a.segment.feature]
      .globalId
      .compareTo(features[b.segment.feature].globalId);

  if (globalId != 0) return globalId;

  final part = a.segment.part.compareTo(b.segment.part);
  if (part != 0) return part;

  return a.segment.index.compareTo(b.segment.index);
}

EndpointSegmentProximity analyzeEndpointSegmentProximity(
  List<MainRoadsNetworkSegment> features, {
  int detailLimit = 20000,
}) {
  if (detailLimit < 0) {
    throw ArgumentError.value(detailLimit, 'detailLimit');
  }

  final endpoints = <_Endpoint>[];
  final vertexFeatures = <(double, double), Set<int>>{};
  final segments = <_Segment>[];
  var maxAbsLat = 0.0;
  var malformedPartCount = 0;
  var zeroLengthSegmentCount = 0;

  for (var f = 0; f < features.length; f++) {
    for (var p = 0; p < features[f].parts.length; p++) {
      final part = features[f].parts[p];
      if (part.length < 2 ||
          part.any((c) => !c.latitude.isFinite || !c.longitude.isFinite)) {
        malformedPartCount++;
        continue;
      }
      for (final c in part) {
        (vertexFeatures[(c.longitude, c.latitude)] ??= <int>{}).add(f);
      }
      final ends = [part.first, part.last];
      for (var e = 0; e < ends.length; e++) {
        final c = ends[e];
        endpoints.add(_Endpoint(f, p, e == 0, c.latitude, c.longitude));
        maxAbsLat = math.max(maxAbsLat, c.latitude.abs());
      }
      for (var i = 0; i + 1 < part.length; i++) {
        final a = part[i], b = part[i + 1];
        if (a.latitude == b.latitude && a.longitude == b.longitude) {
          zeroLengthSegmentCount++;
          continue;
        }
        segments.add(_Segment(f, p, i, a, b));
        maxAbsLat =
            math.max(maxAbsLat, math.max(a.latitude.abs(), b.latitude.abs()));
      }
    }
  }

  final cellLat = _searchRadiusMetres * 1.01 / metresPerDegreeLatitude;
  final cosLat = math.max(0.05, math.cos(maxAbsLat * math.pi / 180));
  final cellLng = cellLat / cosLat;
  int cx(double lng) => (lng / cellLng).floor();
  int cy(double lat) => (lat / cellLat).floor();
  final expandLat = _searchRadiusMetres / metresPerDegreeLatitude;
  final expandLng = expandLat / cosLat;
  final grid = <(int, int), List<int>>{};
  final oversizedSegments = <int>[];
  const maxCellsPerSegment = 200000;
  var indexedSegmentCount = 0;
  for (var i = 0; i < segments.length; i++) {
    final s = segments[i];
    final pieces = math.max(
      1,
      math.max(
        ((s.maxLng - s.minLng) / cellLng).ceil(),
        ((s.maxLat - s.minLat) / cellLat).ceil(),
      ),
    );
    if (pieces > maxCellsPerSegment) {
      oversizedSegments.add(i);
      continue;
    }
    final cells = <(int, int)>{};
    final dLng = s.b.longitude - s.a.longitude;
    final dLat = s.b.latitude - s.a.latitude;
    pieceLoop:
    for (var k = 0; k < pieces; k++) {
      final lng0 = s.a.longitude + dLng * k / pieces;
      final lng1 = s.a.longitude + dLng * (k + 1) / pieces;
      final lat0 = s.a.latitude + dLat * k / pieces;
      final lat1 = s.a.latitude + dLat * (k + 1) / pieces;
      final minX = cx(math.min(lng0, lng1) - expandLng);
      final maxX = cx(math.max(lng0, lng1) + expandLng);
      final minY = cy(math.min(lat0, lat1) - expandLat);
      final maxY = cy(math.max(lat0, lat1) + expandLat);
      for (var x = minX; x <= maxX; x++) {
        for (var y = minY; y <= maxY; y++) {
          cells.add((x, y));
          if (cells.length > maxCellsPerSegment) break pieceLoop;
        }
      }
    }
    if (cells.length > maxCellsPerSegment) {
      oversizedSegments.add(i);
      continue;
    }
    indexedSegmentCount++;
    for (final c in cells) {
      (grid[c] ??= []).add(i);
    }
  }

  final nearestBuckets = _distanceBuckets();
  final interiorBuckets = _distanceBuckets();
  final kinds = <String, int>{
    'segmentInterior': 0,
    'segmentStart': 0,
    'segmentEnd': 0,
    'noneWithinRadius': 0,
  };
  final relations = <String, int>{};
  final details = <Map<String, dynamic>>[];
  var truncated = false;
  var eligible = 0;
  var representedExactContacts = 0;
  var within = 0;
  var candidateSegmentCount = 0;
  var segmentComparisonCount = 0;

  for (final e in endpoints) {
    final exactFeatures = vertexFeatures[(e.lng, e.lat)]!;
    if (exactFeatures.any((f) => f != e.feature)) {
      representedExactContacts++;
    }
    eligible++;

    _Match? best;
    _Match? bestInterior;
    final candidates = <int>{
      ...?grid[(cx(e.lng), cy(e.lat))],
      ...oversizedSegments,
    };
    candidateSegmentCount += candidates.length;
    for (final id in candidates) {
      final s = segments[id];
      if (s.feature == e.feature) continue;
      segmentComparisonCount++;
      if ((s.a.latitude == e.lat && s.a.longitude == e.lng) ||
          (s.b.latitude == e.lat && s.b.longitude == e.lng)) {
        continue;
      }
      final projection = _project(e, s);
      if (projection.distance > _searchRadiusMetres) continue;
      final match = _Match(s, projection);
      if (best == null || _compareMatches(match, best, features) < 0) {
        best = match;
      }
      if (projection.location == 'segmentInterior' &&
          (bestInterior == null ||
              _compareMatches(match, bestInterior, features) < 0)) {
        bestInterior = match;
      }
    }

    nearestBuckets.update(
      best == null ? '>10 m' : _bucket(best.projection.distance),
      (v) => v + 1,
    );
    interiorBuckets.update(
      bestInterior == null
          ? '>10 m'
          : _bucket(bestInterior.projection.distance),
      (v) => v + 1,
    );

    if (best == null) {
      kinds['noneWithinRadius'] = kinds['noneWithinRadius']! + 1;
      continue;
    }
    within++;
    kinds[best.projection.location] = kinds[best.projection.location]! + 1;
    final source = features[e.feature];
    final target = features[best.segment.feature];
    final relation =
        '${source.road == target.road ? 'same' : 'different'} ROAD, '
        '${source.routeNeId == target.routeNeId ? 'same' : 'different'} ROUTE_NE_ID';
    relations[relation] = (relations[relation] ?? 0) + 1;

    if (details.length < detailLimit) {
      details.add({
        'sourceGlobalId': source.globalId,
        'sourcePartIndex': e.part,
        'sourceEndpoint': e.isStart ? 'start' : 'end',
        'sourceLongitude': e.lng,
        'sourceLatitude': e.lat,
        'sourceRoad': source.road,
        'sourceRouteNeId': source.routeNeId,
        'targetGlobalId': target.globalId,
        'targetPartIndex': best.segment.part,
        'targetSegmentIndex': best.segment.index,
        'targetRoad': target.road,
        'targetRouteNeId': target.routeNeId,
        'nearestLongitude': best.projection.lng,
        'nearestLatitude': best.projection.lat,
        'distanceMetres': best.projection.distance,
        'distanceBucket': _bucket(best.projection.distance),
        'projectionT': best.projection.t,
        'targetLocation': best.projection.location,
        'sameRoad': source.road == target.road,
        'sameRouteNeId': source.routeNeId == target.routeNeId,
      });
    } else {
      truncated = true;
    }
  }

  return EndpointSegmentProximity(
    eligibleEndpointCount: eligible,
    representedExactTargetVertexContactCount: representedExactContacts,
    withinRadiusCount: within,
    withoutCandidateWithinRadius: eligible - within,
    candidateSegmentCount: candidateSegmentCount,
    segmentComparisonCount: segmentComparisonCount,
    indexedSegmentCount: indexedSegmentCount,
    oversizedSegmentCount: oversizedSegments.length,
    zeroLengthSegmentCount: zeroLengthSegmentCount,
    malformedPartCount: malformedPartCount,
    nearestSegmentDistanceBuckets: nearestBuckets,
    nearestInteriorDistanceBuckets: interiorBuckets,
    nearestLocationKinds: kinds,
    byRoadRelation: relations,
    details: details,
    detailsTruncated: truncated,
    searchRadiusMetres: _searchRadiusMetres,
  );
}
