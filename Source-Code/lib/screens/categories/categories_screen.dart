import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Module 5: Learning categories.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: OpporaAppBar(title: 'Categories'),
      body: ModulePlaceholder(
        title: 'Learning Categories',
        description:
            'Explore opposite words grouped by Daily Life, Emotions, Nature, and more.',
        icon: Icons.category_outlined,
      ),
    );
  }
}
