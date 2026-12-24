import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Module 9: Saved / favourite words.
class SavedWordsScreen extends StatelessWidget {
  const SavedWordsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: OpporaAppBar(
        title: 'Saved Words',
        automaticallyImplyLeading: false,
      ),
      body: ModulePlaceholder(
        title: 'Saved & Favourite Words',
        description:
            'Revisit bookmarked pairs and words marked for extra review.',
        icon: Icons.bookmark_border,
      ),
    );
  }
}
