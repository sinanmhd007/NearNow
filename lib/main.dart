import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:nearnow/core/constants/app_constants.dart';
import 'package:nearnow/core/theme/app_theme.dart';
import 'package:nearnow/data/repositories/places_repository_impl.dart';
import 'package:nearnow/data/services/cache_service.dart';
import 'package:nearnow/data/services/favorites_storage.dart';
import 'package:nearnow/data/services/launch_service.dart';
import 'package:nearnow/data/services/location_service.dart';
import 'package:nearnow/data/services/overpass_service.dart';
import 'package:nearnow/data/services/settings_storage.dart';
import 'package:nearnow/domain/repositories/places_repository.dart';
import 'package:nearnow/presentation/bloc/favorites/favorites_cubit.dart';
import 'package:nearnow/presentation/bloc/settings/settings_cubit.dart';
import 'package:nearnow/presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final cacheService = await CacheService.open();
  final settingsStorage = await SettingsStorage.open();
  final favoritesStorage = await FavoritesStorage.open();

  final overpassService = OverpassService();
  final locationService = LocationService();
  final launchService = LaunchService();

  final placesRepository = PlacesRepositoryImpl(
    overpassService: overpassService,
    locationService: locationService,
    cacheService: cacheService,
  );

  runApp(
    NearNowApp(
      placesRepository: placesRepository,
      locationService: locationService,
      launchService: launchService,
      settingsStorage: settingsStorage,
      favoritesStorage: favoritesStorage,
    ),
  );
}

class NearNowApp extends StatelessWidget {
  const NearNowApp({
    super.key,
    required this.placesRepository,
    required this.locationService,
    required this.launchService,
    required this.settingsStorage,
    required this.favoritesStorage,
  });

  /// Keeps the same [Navigator] when theme settings rebuild [MaterialApp].
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  final PlacesRepository placesRepository;
  final LocationService locationService;
  final LaunchService launchService;
  final SettingsStorage settingsStorage;
  final FavoritesStorage favoritesStorage;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PlacesRepository>.value(value: placesRepository),
        RepositoryProvider<LocationService>.value(value: locationService),
        RepositoryProvider<LaunchService>.value(value: launchService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => SettingsCubit(settingsStorage),
          ),
          BlocProvider(
            create: (_) => FavoritesCubit(favoritesStorage),
          ),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          buildWhen: (a, b) =>
              a.themeMode != b.themeMode || a.emergencyRed != b.emergencyRed,
          builder: (context, settings) {
            return MaterialApp(
              navigatorKey: navigatorKey,
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              themeMode: settings.themeMode,
              theme: AppTheme.light(emergencyRed: settings.emergencyRed),
              darkTheme: AppTheme.dark(emergencyRed: settings.emergencyRed),
              home: const SplashScreen(),
            );
          },
        ),
      ),
    );
  }
}
