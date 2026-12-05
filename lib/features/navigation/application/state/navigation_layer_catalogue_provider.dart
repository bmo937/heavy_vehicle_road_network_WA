import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../source/main_roads/navigation_layer_catalogue.dart';

const String _menuAssetsPath = 'assets/menu_assets.json';

/// The app's existing layer catalogue, resolved to per-network source layers.
final navigationLayerCatalogueProvider =
    FutureProvider<NavigationLayerCatalogue>((ref) async {
      final json = jsonDecode(await rootBundle.loadString(_menuAssetsPath));
      return NavigationLayerCatalogue.fromMenuAssetsJson(
        Map<String, dynamic>.from(json as Map),
      );
    });
