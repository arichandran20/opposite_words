import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_button_styles.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';
import 'package:oppora/widgets/oppora_card.dart';
import 'package:oppora/widgets/opposite_pair_card.dart';

/// Module 2: Alphabetical dictionary of English words and their opposites.
class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({
    super.key,
    required this.appState,
    this.pageSize = 25,
  });

  final AppState appState;

  /// Number of entries shown per chunk to keep list rendering lightweight.
  final int pageSize;

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  String? _selectedCategoryId;
  late int _visibleCount;

  @override
  void initState() {
    super.initState();
    _visibleCount = widget.pageSize;
  }

  void _selectCategory(String? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      _visibleCount = widget.pageSize;
    });
  }

  void _loadMore(int totalCount) {
    setState(() {
      final next = _visibleCount + widget.pageSize;
      _visibleCount = next > totalCount ? totalCount : next;
    });
  }

  void _openWordDetail(BuildContext context, OppositePair pair) {
    Navigator.of(context).pushNamed(AppRoutes.wordDetail, arguments: pair);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final repository = widget.appState.repository;
        final categories = widget.appState.categories;
        final allPairs = repository.alphabetical(categoryId: _selectedCategoryId);
        final shownPairs = allPairs.take(_visibleCount).toList();
        final remaining = allPairs.length - shownPairs.length;

        return Scaffold(
          appBar: OpporaAppBar(
            title: 'Dictionary',
            subtitle: '${allPairs.length} opposite pairs (A–Z)',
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.horizontalPadding(context),
                        ),
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.only(right: AppSpacing.sm),
                            child: FilterChip(
                              label: const Text('All'),
                              selected: _selectedCategoryId == null,
                              onSelected: (_) => _selectCategory(null),
                            ),
                          ),
                          ...categories.map((category) {
                            return Padding(
                              padding:
                                  const EdgeInsets.only(right: AppSpacing.sm),
                              child: FilterChip(
                                label: Text(category.name),
                                selected: _selectedCategoryId == category.id,
                                onSelected: (selected) {
                                  _selectCategory(selected ? category.id : null);
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.horizontalPadding(context),
                        AppSpacing.md,
                        AppSpacing.horizontalPadding(context),
                        AppSpacing.sm,
                      ),
                      child: Text(
                        allPairs.isEmpty
                            ? '0 words found'
                            : 'Showing ${shownPairs.length} of ${allPairs.length} words',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Expanded(
                      child: allPairs.isEmpty
                          ? _DictionaryEmptyState(
                              hasActiveFilter: _selectedCategoryId != null,
                              onResetFilter: () => _selectCategory(null),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.fromLTRB(
                                AppSpacing.horizontalPadding(context),
                                AppSpacing.xs,
                                AppSpacing.horizontalPadding(context),
                                AppSpacing.xxl,
                              ),
                              itemCount:
                                  shownPairs.length + (remaining > 0 ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == shownPairs.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      top: AppSpacing.md,
                                    ),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        style: AppButtonStyles.outlined(),
                                        onPressed: () =>
                                            _loadMore(allPairs.length),
                                        icon: const Icon(
                                          Icons.expand_more_rounded,
                                        ),
                                        label: Text(
                                          'Load more ($remaining remaining)',
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                final pair = shownPairs[index];
                                final letter =
                                    pair.word.substring(0, 1).toUpperCase();
                                final previousLetter = index == 0
                                    ? null
                                    : shownPairs[index - 1]
                                        .word
                                        .substring(0, 1)
                                        .toUpperCase();
                                final showHeader = letter != previousLetter;

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (showHeader)
                                      _AlphabetHeader(letter: letter),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.md,
                                      ),
                                      child: OppositePairCard(
                                        pair: pair,
                                        categoryLabel: repository
                                            .categoryNameById(pair.categoryId),
                                        isSaved: widget.appState.progress
                                            .savedIds
                                            .contains(pair.id),
                                        onToggleSave: () => widget.appState
                                            .toggleSaved(pair.id),
                                        onTap: () =>
                                            _openWordDetail(context, pair),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AlphabetHeader extends StatelessWidget {
  const _AlphabetHeader({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primaryPurpleLight,
              borderRadius: AppSpacing.borderRadiusSm,
            ),
            child: Text(
              letter,
              style: AppTextStyles.badge.copyWith(
                color: AppColors.primaryPurpleDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

class _DictionaryEmptyState extends StatelessWidget {
  const _DictionaryEmptyState({
    required this.hasActiveFilter,
    required this.onResetFilter,
  });

  final bool hasActiveFilter;
  final VoidCallback onResetFilter;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding(context),
        child: OpporaCard(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.menu_book_outlined,
                size: 48,
                color: AppColors.primaryPurple,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No opposite words found',
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                hasActiveFilter
                    ? 'Try choosing another category or view all dictionary entries.'
                    : 'Dictionary entries are not available right now.',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              if (hasActiveFilter) ...[
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton(
                  style: AppButtonStyles.primary(),
                  onPressed: onResetFilter,
                  child: const Text('Show All Words'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
