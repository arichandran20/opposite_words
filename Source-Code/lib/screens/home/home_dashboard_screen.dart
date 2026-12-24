import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_constants.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/module_placeholder.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';

/// Module 1: Home dashboard.
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: OpporaAppBar(
        title: AppConstants.appName,
        subtitle: AppConstants.appTagline,
        showBrandMark: true,
        automaticallyImplyLeading: false,
      ),
      body: ModulePlaceholder(
        title: 'Home Dashboard',
        description:
            'Daily opposite-word pair, quick stats, streak, and category shortcuts.',
        icon: Icons.home_outlined,
      ),
    );
  }
}
