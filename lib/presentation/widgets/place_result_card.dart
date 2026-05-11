import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nearnow/core/utils/distance_utils.dart';
import 'package:nearnow/data/services/favorites_storage.dart';
import 'package:nearnow/data/services/launch_service.dart';
import 'package:nearnow/domain/entities/emergency_category.dart';
import 'package:nearnow/domain/entities/place.dart';
import 'package:nearnow/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:nearnow/presentation/widgets/glass_panel.dart';

class PlaceResultCard extends StatelessWidget {
  const PlaceResultCard({
    super.key,
    required this.place,
    required this.category,
  });

  final Place place;
  final EmergencyCategory category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final distanceLabel = place.distanceMeters != null
        ? formatDistanceMeters(place.distanceMeters!)
        : '—';

    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.25,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      distanceLabel,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              BlocBuilder<FavoritesCubit, List<FavoriteEntry>>(
                buildWhen: (prev, next) {
                  final id = '${category.storageKey}_${place.osmId}';
                  final was = prev.any((e) => e.id == id);
                  final now = next.any((e) => e.id == id);
                  return was != now;
                },
                builder: (context, favorites) {
                  final cubit = context.read<FavoritesCubit>();
                  final isFav = cubit.isFavorite(category, place);
                  return IconButton.filledTonal(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      cubit.toggle(category, place);
                    },
                    icon: Icon(
                      isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                    ),
                  );
                },
              ),
            ],
          ),
          if (place.address != null) ...[
            const SizedBox(height: 8),
            Text(
              place.address!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                HapticFeedback.mediumImpact();
                await context.read<LaunchService>().openDirections(
                      latitude: place.latitude,
                      longitude: place.longitude,
                    );
              },
              icon: const Icon(Icons.directions_rounded),
              label: const Text('Directions'),
            ),
          ),
        ],
      ),
    );
  }
}
