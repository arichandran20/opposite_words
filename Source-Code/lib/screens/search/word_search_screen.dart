import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';

/// Module 3: Word search.
class WordSearchScreen extends StatelessWidget {
  const WordSearchScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Words')),
      body: const ModulePlaceholder(
        title: 'Word Search',
        description:
            'Search instantly across words, opposites, and example sentences.',
        icon: Icons.search,
      ),
    );
  }
}
