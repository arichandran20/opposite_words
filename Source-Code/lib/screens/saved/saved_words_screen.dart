import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_button_styles.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';
import 'package:oppora/widgets/oppora_card.dart';
import 'package:oppora/widgets/opposite_pair_card.dart';

/// Module 9: Saved / favourite opposite-word pairs with meanings and quick review.
class SavedWordsScreen extends StatelessWidget {
  const SavedWordsScreen({
    super.key,
    required this.appState,
    this.onExploreDictionary,
  });

  final AppState appState;

  /// Optional callback to switch to the Dictionary tab inside [AppShell].
  final VoidCallback? onExploreDictionary;

  void _openWordDetail(BuildContext context, OppositePair pair) {
    Navigator.of(context).pushNamed(AppRoutes.wordDetail, arguments: pair);
  }

  Future<void> _removeWithUndo(BuildContext context, OppositePair pair) async {
    await appState.toggleSaved(pair.id);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Removed "${pair.word} ↔ ${pair.opposite}" from saved'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              appState.toggleSaved(pair.id);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final savedIds = appState.progress.savedIds;
        final savedPairs = appState.pairs
            .where((pair) => savedIds.contains(pair.id))
            .toList();
        final horizontal = AppSpacing.horizontalPadding(context);

        return Scaffold(
          appBar: OpporaAppBar(
            title: 'Saved Words',
            subtitle: savedPairs.isEmpty
                ? 'Your favourite pairs'
                : savedPairs.length == 1
                    ? '1 favourite pair'
                    : '${savedPairs.length} favourite pairs',
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                tooltip: 'Search opposite words',
                icon: const Icon(Icons.search_rounded),
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.search);
                },
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: savedPairs.isEmpty
                    ? _SavedEmptyState(
                        onExplore: onExploreDictionary ??
                            () {
                              Navigator.of(context).pushNamed(AppRoutes.search);
                            },
                      )
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(
                          horizontal,
                          AppSpacing.lg,
                          horizontal,
                          AppSpacing.xxl,
                        ),
                        itemCount: savedPairs.length,
                        itemBuilder: (context, index) {
                          final pair = savedPairs[index];
                          return Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.md),
                            child: Dismissible(
                              key: ValueKey('saved_${pair.id}'),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xl,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.errorSoft,
                                  borderRadius: AppSpacing.borderRadiusLg,
                                ),
                                child: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.error,
                                ),
                              ),
                              onDismissed: (_) => _removeWithUndo(context, pair),
                              child: OppositePairCard(
                                pair: pair,
                                categoryLabel: appState.repository
                                    .categoryNameById(pair.categoryId),
                                isSaved: true,
                                showMeanings: true,
                                onToggleSave: () =>
                                    _removeWithUndo(context, pair),
                                onTap: () => _openWordDetail(context, pair),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SavedEmptyState extends StatelessWidget {
  const _SavedEmptyState({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.screenPadding(context),
        child: OpporaCard(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: AppColors.primaryPurpleLight,
                  borderRadius: AppSpacing.borderRadiusLg,
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  size: 34,
                  color: AppColors.primaryPurple,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'No saved words yet',
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Tap the heart icon on any opposite word pair to save it here for quick revision.',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton.icon(
                style: AppButtonStyles.primary(),
                onPressed: onExplore,
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: const Text('Explore Words'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
