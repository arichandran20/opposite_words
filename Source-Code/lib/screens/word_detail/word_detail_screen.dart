import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Module 4: Word details with examples.
class WordDetailScreen extends StatelessWidget {
  const WordDetailScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: OpporaAppBar(title: 'Word Details'),
      body: ModulePlaceholder(
        title: 'Word Details & Examples',
        description:
            'Opposite pair breakdown, example sentences, usage tip, and study toggles.',
        icon: Icons.compare_arrows,
      ),
    );
  }
}
