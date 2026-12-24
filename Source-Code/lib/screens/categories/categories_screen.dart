import 'package:flutter/material.dart';
import 'package:oppora/core/constants/app_routes.dart';
import 'package:oppora/core/theme/app_button_styles.dart';
import 'package:oppora/core/theme/app_colors.dart';
import 'package:oppora/core/theme/app_spacing.dart';
import 'package:oppora/core/theme/app_text_styles.dart';
import 'package:oppora/models/learning_category.dart';
import 'package:oppora/models/opposite_pair.dart';
import 'package:oppora/services/app_state.dart';
import 'package:oppora/widgets/oppora_app_bar.dart';
import 'package:oppora/widgets/oppora_card.dart';
import 'package:oppora/widgets/opposite_pair_card.dart';

/// Module 5: Browse learning categories as cards and explore each word list.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({
    super.key,
    required this.appState,
    this.initialCategoryId,
  });

  final AppState appState;

  /// Optional category opened directly (used by deep links or tests).
  final String? initialCategoryId;

  @override
  Widget build(BuildContext context) {
    final routeArg = ModalRoute.of(context)?.settings.arguments;
    final selectedId = initialCategoryId ?? (routeArg is String ? routeArg : null);

    if (selectedId != null) {
      final match = appState.categories
          .where((cat) => cat.id == selectedId)
          .toList();
      if (match.isNotEmpty) {
        return CategoryWordsScreen(
          appState: appState,
          category: match.first,
        );
      }
    }

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final categories = appState.categories;

        return Scaffold(
          appBar: OpporaAppBar(
            title: 'Categories',
            subtitle: '${categories.length} learning topics',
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
                child: categories.isEmpty
                    ? const Center(
                        child: OpporaCard(
                          child: Text('No learning categories available.'),
                        ),
                      )
                    : ListView(
                        padding: AppSpacing.screenPadding(context),
                        children: [
                          Text(
                            'Choose a topic to explore opposite word pairs with clear examples.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final columns =
                                  constraints.maxWidth >= 560 ? 3 : 2;
                              const spacing = AppSpacing.md;
                              final itemWidth = (constraints.maxWidth -
                                      spacing * (columns - 1)) /
                                  columns;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: List.generate(categories.length,
                                    (index) {
                                  final category = categories[index];
                                  final pairs = appState.repository
                                      .byCategory(category.id);
                                  final samplePreview = pairs.isEmpty
                                      ? 'No pairs yet'
                                      : '${pairs.first.word} ↔ ${pairs.first.opposite}';

                                  return SizedBox(
                                    width: itemWidth,
                                    child: _CategoryCard(
                                      category: category,
                                      wordCount: pairs.length,
                                      samplePreview: samplePreview,
                                      isPurpleAccent: index.isEven,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => CategoryWordsScreen(
                                              appState: appState,
                                              category: category,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                }),
                              );
                            },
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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.wordCount,
    required this.samplePreview,
    required this.isPurpleAccent,
    required this.onTap,
  });

  final LearningCategory category;
  final int wordCount;
  final String samplePreview;
  final bool isPurpleAccent;
  final VoidCallback onTap;

  IconData _iconForKey(String key) {
    return switch (key) {
      'mood' => Icons.mood_outlined,
      'straighten' => Icons.straighten_rounded,
      'eco' => Icons.eco_outlined,
      'speed' => Icons.speed_rounded,
      'bolt' => Icons.bolt_outlined,
      'star' => Icons.star_outline_rounded,
      'schedule' => Icons.schedule_rounded,
      'place' => Icons.place_outlined,
      _ => Icons.category_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tint = isPurpleAccent
        ? AppColors.primaryPurpleLight
        : AppColors.accentBlueLight;
    final accent =
        isPurpleAccent ? AppColors.primaryPurple : AppColors.accentBlue;

    return OpporaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: Icon(_iconForKey(category.iconKey), color: accent),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Text(
                  wordCount == 1 ? '1 word' : '$wordCount words',
                  style: AppTextStyles.badge.copyWith(
                    color: accent,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            category.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            samplePreview,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.badge.copyWith(
              color: accent,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            category.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Displays all opposite-word pairs inside a selected learning category.
class CategoryWordsScreen extends StatefulWidget {
  const CategoryWordsScreen({
    super.key,
    required this.appState,
    required this.category,
  });

  final AppState appState;
  final LearningCategory category;

  @override
  State<CategoryWordsScreen> createState() => _CategoryWordsScreenState();
}

class _CategoryWordsScreenState extends State<CategoryWordsScreen> {
  WordDifficulty? _difficultyFilter;

  void _openWordDetail(BuildContext context, OppositePair pair) {
    Navigator.of(context).pushNamed(AppRoutes.wordDetail, arguments: pair);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final allPairs = widget.appState.repository
            .alphabetical(categoryId: widget.category.id);
        final filtered = _difficultyFilter == null
            ? allPairs
            : allPairs
                .where((pair) => pair.difficulty == _difficultyFilter)
                .toList();
        final horizontal = AppSpacing.horizontalPadding(context);

        return Scaffold(
          appBar: OpporaAppBar(
            title: widget.category.name,
            subtitle: filtered.length == 1
                ? '1 opposite pair'
                : '${filtered.length} opposite pairs',
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        AppSpacing.md,
                        horizontal,
                        AppSpacing.sm,
                      ),
                      child: Text(
                        widget.category.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: horizontal),
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.only(right: AppSpacing.sm),
                            child: FilterChip(
                              label: const Text('All'),
                              selected: _difficultyFilter == null,
                              onSelected: (_) {
                                setState(() => _difficultyFilter = null);
                              },
                            ),
                          ),
                          ...WordDifficulty.values.map((level) {
                            return Padding(
                              padding:
                                  const EdgeInsets.only(right: AppSpacing.sm),
                              child: FilterChip(
                                label: Text(level.label),
                                selected: _difficultyFilter == level,
                                onSelected: (selected) {
                                  setState(() {
                                    _difficultyFilter =
                                        selected ? level : null;
                                  });
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: Padding(
                                padding: AppSpacing.screenPadding(context),
                                child: OpporaCard(
                                  padding:
                                      const EdgeInsets.all(AppSpacing.xxl),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.filter_list_off_rounded,
                                        size: 44,
                                        color: AppColors.primaryPurple,
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      Text(
                                        'No matching pairs in this level',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      ElevatedButton(
                                        style: AppButtonStyles.primary(),
                                        onPressed: () {
                                          setState(
                                            () => _difficultyFilter = null,
                                          );
                                        },
                                        child: const Text('Show All Levels'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.fromLTRB(
                                horizontal,
                                AppSpacing.xs,
                                horizontal,
                                AppSpacing.xxl,
                              ),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final pair = filtered[index];
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.md,
                                  ),
                                  child: OppositePairCard(
                                    pair: pair,
                                    categoryLabel: widget.category.name,
                                    isSaved: widget.appState.progress.savedIds
                                        .contains(pair.id),
                                    onToggleSave: () =>
                                        widget.appState.toggleSaved(pair.id),
                                    onTap: () => _openWordDetail(context, pair),
                                  ),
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
