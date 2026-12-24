import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';

/// Module 4: Word details with examples.
class WordDetailScreen extends StatelessWidget {
  const WordDetailScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Word Details')),
      body: const ModulePlaceholder(
        title: 'Word Details & Examples',
        description:
            'Opposite pair breakdown, example sentences, usage tip, and study toggles.',
        icon: Icons.compare_arrows,
      ),
    );
  }
}
