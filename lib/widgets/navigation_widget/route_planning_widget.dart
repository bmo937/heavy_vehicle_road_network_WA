import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roads_map/features/navigation/application/state/road_graph_state.dart';
import 'package:roads_map/features/navigation/application/state/route_state.dart';
import 'package:roads_map/features/navigation/application/state/routing_providers.dart';
import 'package:roads_map/features/navigation/domain/routing/route_request.dart';
import 'package:roads_map/features/navigation/domain/source_coordinate.dart';

class RoutePlanningWidget extends ConsumerStatefulWidget {
  const RoutePlanningWidget({super.key});

  @override
  ConsumerState<RoutePlanningWidget> createState() =>
      _RoutePlanningWidgetState();
}

class _RoutePlanningWidgetState extends ConsumerState<RoutePlanningWidget> {
  final _formKey = GlobalKey<FormState>();
  final _start = TextEditingController();
  final _destination = TextEditingController();

  @override
  void dispose() {
    _start.dispose();
    _destination.dispose();
    super.dispose();
  }

  SourceCoordinate? _coordinate(String value) {
    final parts = value.split(',');
    if (parts.length != 2) return null;
    final latitude = double.tryParse(parts[0].trim());
    final longitude = double.tryParse(parts[1].trim());
    if (latitude == null ||
        longitude == null ||
        !latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      return null;
    }
    return SourceCoordinate(latitude: latitude, longitude: longitude);
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(routeProvider.notifier).calculate(
          RouteRequest(
            start: _coordinate(_start.text)!,
            destination: _coordinate(_destination.text)!,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final route = ref.watch(routeProvider);
    final graph = ref.watch(roadGraphProvider);
    final calculating = route is RouteCalculating;
    String? validate(String? value) => _coordinate(value ?? '') == null
        ? 'Enter valid latitude, longitude'
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Plan a route', style: Theme.of(context).textTheme.titleLarge),
            const Text(
              'Enter coordinates as latitude, longitude. Routes are shortest '
              'distance only and are not verified for heavy vehicle access.',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _start,
              decoration: const InputDecoration(
                labelText: 'Start (latitude, longitude)',
                hintText: '-31.95, 115.86',
              ),
              validator: validate,
              onChanged: (_) => ref.read(routeProvider.notifier).reset(),
            ),
            TextFormField(
              controller: _destination,
              decoration: const InputDecoration(
                labelText: 'Destination (latitude, longitude)',
                hintText: '-31.94, 115.87',
              ),
              validator: validate,
              onChanged: (_) => ref.read(routeProvider.notifier).reset(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: calculating ? null : _calculate,
                  child: const Text('Calculate route'),
                ),
                TextButton(
                  onPressed: () {
                    _formKey.currentState!.reset();
                    _start.clear();
                    _destination.clear();
                    ref.read(routeProvider.notifier).reset();
                  },
                  child: const Text('Clear route'),
                ),
              ],
            ),
            if (graph is RoadGraphLoading) const Text('Loading road graph…'),
            if (graph is RoadGraphFailure) ...[
              const Text('Road graph could not be loaded.'),
              TextButton(
                onPressed: () => ref.read(roadGraphProvider.notifier).reload(),
                child: const Text('Retry loading roads'),
              ),
            ],
            if (route is RouteCalculating) ...[
              const CircularProgressIndicator(),
              const Text('Calculating route…'),
            ] else if (route is RouteSuccess) ...[
              Text(
                'Route distance: ${(route.result.distanceMetres / 1000).toStringAsFixed(2)} km',
              ),
            ] else if (route is RouteGraphUnavailable) ...[
              Text(route.graphState is RoadGraphLoading
                  ? 'Roads are still loading. Try calculating again when ready.'
                  : 'Roads are unavailable. Retry loading roads.'),
            ] else if (route is RouteFailure) ...[
              Text(
                  'Route failed (${route.reason.name}): ${route.failure.message}'),
              TextButton(onPressed: _calculate, child: const Text('Try again')),
            ] else if (route is RouteUnexpectedError) ...[
              const Text('Route calculation failed unexpectedly.'),
              TextButton(onPressed: _calculate, child: const Text('Try again')),
            ],
          ],
        ),
      ),
    );
  }
}
