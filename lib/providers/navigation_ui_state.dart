import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedIndexProvider = StateProvider<int>((ref) => 0);

/// Whether route planning has been opened during this app session.
final routePlanningOpenedProvider = StateProvider<bool>((ref) => false);
