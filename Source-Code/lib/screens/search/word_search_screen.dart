import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Module 3: Word search.
class WordSearchScreen extends StatelessWidget {
  const WordSearchScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: OpporaAppBar(title: 'Search Words'),
      body: ModulePlaceholder(
        title: 'Word Search',
        description:
            'Search instantly across words, opposites, and example sentences.',
        icon: Icons.search,
      ),
    );
  }
}
