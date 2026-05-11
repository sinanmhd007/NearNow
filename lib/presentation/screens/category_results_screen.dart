import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nearnow/domain/entities/emergency_category.dart';
import 'package:nearnow/domain/entities/place.dart';
import 'package:nearnow/presentation/bloc/places/places_bloc.dart';
import 'package:nearnow/presentation/bloc/places/places_event.dart';
import 'package:nearnow/presentation/bloc/places/places_state.dart';
import 'package:nearnow/presentation/bloc/settings/settings_cubit.dart';
import 'package:nearnow/presentation/widgets/app_background.dart';
import 'package:nearnow/presentation/widgets/place_result_card.dart';
import 'package:nearnow/presentation/widgets/skeleton_place_list.dart';

class CategoryResultsScreen extends StatefulWidget {
  const CategoryResultsScreen({
    super.key,
    required this.category,
    required this.heroTag,
  });

  final EmergencyCategory category;
  final Object heroTag;

  @override
  State<CategoryResultsScreen> createState() => _CategoryResultsScreenState();
}

class _CategoryResultsScreenState extends State<CategoryResultsScreen> {
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _restartAutoTimer(context.read<SettingsCubit>().state.autoRefresh);
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }

  void _restartAutoTimer(bool enabled) {
    _autoTimer?.cancel();
    _autoTimer = null;
    if (!enabled) return;
    _autoTimer = Timer.periodic(const Duration(seconds: 90), (_) {
      if (!mounted) return;
      context.read<PlacesBloc>().add(PlacesRequested(widget.category));
    });
  }

  @override
  Widget build(BuildContext context) {
    final emergency =
        context.select((SettingsCubit c) => c.state.emergencyRed);

    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (prev, next) => prev.autoRefresh != next.autoRefresh,
      listener: (context, state) {
        _restartAutoTimer(state.autoRefresh);
      },
      child: AppBackground(
        emergencyRed: emergency,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Row(
              children: [
                Hero(
                  tag: widget.heroTag,
                  child: Icon(
                    widget.category.icon,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          body: BlocBuilder<PlacesBloc, PlacesState>(
            builder: (context, state) {
              if (state is PlacesLoading) {
                return const SkeletonPlaceList();
              }
              if (state is PlacesError) {
                return _ErrorPane(
                  message: state.message,
                  permissionDenied: state.permissionDenied,
                  onRetry: () => context
                      .read<PlacesBloc>()
                      .add(PlacesRequested(widget.category)),
                );
              }

              final offline = state is PlacesOffline;
              final List<Place> places = switch (state) {
                PlacesLoaded(:final places) => places,
                PlacesOffline(:final places) => places,
                _ => <Place>[],
              };

              return Column(
                children: [
                  if (offline)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: _OfflineBanner(),
                    ),
                  Expanded(
                    child: RefreshIndicator(
                      color: Theme.of(context).colorScheme.primary,
                      onRefresh: () async {
                        final bloc = context.read<PlacesBloc>();
                        bloc.add(PlacesRequested(widget.category));
                        await bloc.stream.firstWhere(
                          (s) => s is! PlacesLoading,
                        );
                      },
                      child: places.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(24),
                              children: [
                                const SizedBox(height: 40),
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 56,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No nearby places found in this radius.',
                                  textAlign: TextAlign.center,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 32),
                              itemCount: places.length,
                              separatorBuilder: (context, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                return PlaceResultCard(
                                  place: places[index],
                                  category: widget.category,
                                );
                              },
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: scheme.errorContainer,
        border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.cloud_off_rounded, color: scheme.onErrorContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Offline — showing your last saved results for this category.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorPane extends StatelessWidget {
  const _ErrorPane({
    required this.message,
    required this.permissionDenied,
    required this.onRetry,
  });

  final String message;
  final bool permissionDenied;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 40),
        Icon(
          permissionDenied
              ? Icons.location_off_rounded
              : Icons.wifi_tethering_error_rounded,
          size: 56,
        ),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: onRetry,
          child: const Text('Try again'),
        ),
      ],
    );
  }
}
