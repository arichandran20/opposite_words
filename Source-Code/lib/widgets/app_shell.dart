import 'package:flutter/material.dart';
import 'package:oppora/screens/dictionary/dictionary_screen.dart';
import 'package:oppora/screens/home/home_dashboard_screen.dart';
import 'package:oppora/screens/practice/practice_hub_screen.dart';
import 'package:oppora/screens/profile/profile_settings_screen.dart';
import 'package:oppora/screens/saved/saved_words_screen.dart';
import 'package:oppora/services/app_state.dart';

/// Five-tab bottom navigation shell for Oppora.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.appState});

  final AppState appState;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeDashboardScreen(
        appState: widget.appState,
        onSelectTab: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
      DictionaryScreen(appState: widget.appState),
      PracticeHubScreen(appState: widget.appState),
      SavedWordsScreen(
        appState: widget.appState,
        onExploreDictionary: () {
          setState(() => _selectedIndex = 1);
        },
      ),
      ProfileSettingsScreen(appState: widget.appState),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Dictionary',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
