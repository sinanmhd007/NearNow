import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nearnow/core/constants/app_constants.dart';
import 'package:nearnow/domain/entities/emergency_category.dart';
import 'package:nearnow/domain/repositories/places_repository.dart';
import 'package:nearnow/presentation/bloc/places/places_bloc.dart';
import 'package:nearnow/presentation/bloc/places/places_event.dart';
import 'package:nearnow/presentation/bloc/settings/settings_cubit.dart';
import 'package:nearnow/presentation/navigation/route_transitions.dart';
import 'package:nearnow/presentation/screens/category_results_screen.dart';
import 'package:nearnow/presentation/widgets/app_background.dart';
import 'package:nearnow/presentation/widgets/category_grid_card.dart';
import 'package:nearnow/presentation/widgets/glass_panel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emergency =
        context.select((SettingsCubit c) => c.state.emergencyRed);
    return AppBackground(
      emergencyRed: emergency,
      child: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: GlassPanel(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(
                        Icons.emergency_share_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 30,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appName,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'Tap a category — nearest help, instantly.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.05,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final category = EmergencyCategory.values[index];
                    final heroTag = 'category_${category.name}';
                    return CategoryGridCard(
                      category: category,
                      heroTag: heroTag,
                      onTap: () {
                        Navigator.of(context).push(
                          RouteTransitions.fadeSlide(
                            BlocProvider(
                              create: (_) => PlacesBloc(
                                repository:
                                    context.read<PlacesRepository>(),
                              )..add(PlacesRequested(category)),
                              child: CategoryResultsScreen(
                                category: category,
                                heroTag: heroTag,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  childCount: EmergencyCategory.values.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
