import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedIndexProvider = StateProvider<int>((ref) => 0);

const navigationSheetMinFraction = 0.12;
const navigationSheetMaxFraction = 0.65;

/// Whether route planning has been opened during this app session.
final routePlanningOpenedProvider = StateProvider<bool>((ref) => false);
