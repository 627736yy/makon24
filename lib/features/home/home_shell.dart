import 'package:flutter/material.dart';

import '../../models/property_filter.dart';
import '../../services/app_state.dart';
import '../favorites/favorites_screen.dart';
import '../map/map_screen.dart';
import '../profile/profile_screen.dart';
import '../search/search_screen.dart';
import 'home_feed_screen.dart';

/// Asosiy qobiq: pastki navigatsiya va tablar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedTab = 0;
  final Set<int> _visited = {0};

  /// Bosh sahifadan qidiruvga filtr bilan o'tish uchun.
  final ValueNotifier<PropertyFilter?> searchRequest = ValueNotifier(null);

  @override
  void dispose() {
    searchRequest.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() {
      selectedTab = index;
      _visited.add(index);
    });
    if (index == 4) InquiryBadgeController.instance.refresh();
  }

  void openSearch(PropertyFilter filter) {
    searchRequest.value = filter;
    _select(1);
  }

  Widget _tab(int index) {
    if (!_visited.contains(index)) return const SizedBox.shrink();
    return switch (index) {
      0 => HomeFeedScreen(onOpenSearch: openSearch, onOpenTab: _select),
      1 => SearchScreen(requests: searchRequest),
      2 => FavoritesScreen(onBrowse: () => _select(0)),
      3 => const MapScreen(),
      _ => const ProfileScreen(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: selectedTab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: selectedTab,
          children: List.generate(5, _tab),
        ),
        bottomNavigationBar: ListenableBuilder(
          listenable: InquiryBadgeController.instance,
          builder: (context, _) {
            final count = InquiryBadgeController.instance.newCount;
            return NavigationBar(
              selectedIndex: selectedTab,
              onDestinationSelected: _select,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Bosh sahifa',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.search),
                  label: 'Qidiruv',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.favorite_border),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'Sevimlilar',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map),
                  label: 'Xarita',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Icon(Icons.person_outline),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Icon(Icons.person),
                  ),
                  label: 'Profil',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
