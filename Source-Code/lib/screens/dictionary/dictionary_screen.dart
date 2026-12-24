import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Module 2: Opposite words dictionary.
class DictionaryScreen extends StatelessWidget {
  const DictionaryScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: OpporaAppBar(
        title: 'Dictionary',
        automaticallyImplyLeading: false,
      ),
      body: ModulePlaceholder(
        title: 'Opposite Words Dictionary',
        description:
            'Browse curated opposite-word pairs with quick bookmarking and filters.',
        icon: Icons.menu_book_outlined,
      ),
    );
  }
}
