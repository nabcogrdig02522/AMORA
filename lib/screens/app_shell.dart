import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'discovery_screen.dart';
import 'profile_screen.dart';
import 'likes_screen.dart';
import 'subscription_screen.dart';
import 'region_settings_screen.dart';
import 'trust_safety_screen.dart';

const _amoraWine = Color(0xFF8B2855);
const _amoraInk = Color(0xFF241923);

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  final pages = const [
    DiscoveryScreen(), LikesScreen(), ProfileScreen(),
    SubscriptionScreen(), RegionSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      scaffoldBackgroundColor: const Color(0xFFFFFAFC),
      colorScheme: Theme.of(context).colorScheme.copyWith(
        primary: _amoraWine,
        secondary: const Color(0xFFD78AA9),
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFFFAFC),
        foregroundColor: _amoraInk,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFF6E3EC),
        labelTextStyle: WidgetStateProperty.resolveWith((states) =>
          TextStyle(fontSize: 11, fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w800 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? _amoraWine : Colors.black54)),
      ),
    ),
    child: Scaffold(
      appBar: AppBar(
        title: const Text('AMORA', style: TextStyle(
          fontWeight: FontWeight.w900, letterSpacing: 2.4,
          color: _amoraWine, fontSize: 21)),
        actions: [
          IconButton(
            tooltip: 'Trust & safety',
            icon: const Icon(Icons.shield_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const TrustSafetyScreen())),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => Supabase.instance.client.auth.signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        height: 70,
        elevation: 8,
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded), label: 'Matches'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
          NavigationDestination(icon: Icon(Icons.workspace_premium_outlined),
            selectedIcon: Icon(Icons.workspace_premium_rounded), label: 'Plans'),
          NavigationDestination(icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public_rounded), label: 'Region'),
        ],
      ),
    ),
  );
}
