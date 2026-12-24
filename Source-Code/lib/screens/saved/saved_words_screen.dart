import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';

/// Module 9: Saved / favourite words.
class SavedWordsScreen extends StatelessWidget {
  const SavedWordsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Words')),
      body: const ModulePlaceholder(
        title: 'Saved & Favourite Words',
        description:
            'Revisit bookmarked pairs and words marked for extra review.',
        icon: Icons.bookmark_border,
      ),
    );
  }
}
