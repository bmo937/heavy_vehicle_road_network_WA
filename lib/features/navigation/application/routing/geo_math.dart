import 'dart:math' as math;

import '../../domain/source_coordinate.dart';

/// Mean Earth radius used by the exact-topology compiler for edge lengths.
const double earthRadiusMetres = 6371008.8;

/// Metres per degree of latitude (and of longitude at the equator).
const double metresPerDegree = earthRadiusMetres * math.pi / 180;

/// Great-circle distance in metres.
double haversineMetres(SourceCoordinate a, SourceCoordinate b) {
  final lat1 = a.latitude * math.pi / 180;
  final lat2 = b.latitude * math.pi / 180;
  final deltaLat = lat2 - lat1;
  var longitudeDifference = b.longitude - a.longitude;
  if (longitudeDifference > 180) {
    longitudeDifference -= 360;
  } else if (longitudeDifference < -180) {
    longitudeDifference += 360;
  }
  final deltaLongitude = longitudeDifference * math.pi / 180;
  final value =
      math.pow(math.sin(deltaLat / 2), 2) +
      math.cos(lat1) *
          math.cos(lat2) *
          math.pow(math.sin(deltaLongitude / 2), 2);
  return 2 * earthRadiusMetres * math.asin(math.min(1, math.sqrt(value)));
}
