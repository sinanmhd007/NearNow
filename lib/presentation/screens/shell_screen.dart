import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nearnow/data/services/location_service.dart';
import 'package:nearnow/presentation/screens/favorites_screen.dart';
import 'package:nearnow/presentation/screens/home_screen.dart';
import 'package:nearnow/presentation/screens/map_screen.dart';
import 'package:nearnow/presentation/screens/settings_screen.dart';
import 'package:nearnow/presentation/widgets/custom_bottom_nav.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;
  var _didWarmLocation = false;

  static const _tabs = <BottomTab>[
    BottomTab(icon: Icons.home_rounded, label: 'Home'),
    BottomTab(icon: Icons.map_rounded, label: 'Map'),
    BottomTab(icon: Icons.star_rounded, label: 'Saved'),
    BottomTab(icon: Icons.settings_rounded, label: 'Settings'),
  ];

  static final _pages = <Widget>[
    const HomeScreen(),
    MapScreen(),
    const FavoritesScreen(),
    const SettingsScreen(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didWarmLocation) {
      _didWarmLocation = true;
      context.read<LocationService>().warmUpPermission();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: IndexedStack(
        index: _index,
        children: _pages,
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _index,
        tabs: _tabs,
        onChanged: (i) => setState(() => _index = i),
      ),
    );
  }
}
