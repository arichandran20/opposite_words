import 'package:flutter/material.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';

/// Module 1: Home dashboard.
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Oppora')),
      body: const ModulePlaceholder(
        title: 'Home Dashboard',
        description:
            'Daily opposite-word pair, quick stats, streak, and category shortcuts.',
        icon: Icons.home_outlined,
      ),
    );
  }
}
