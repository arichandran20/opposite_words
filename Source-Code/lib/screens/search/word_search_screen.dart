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

/// Module 3: Live, case-insensitive search across words and their opposites.
class WordSearchScreen extends StatefulWidget {
  const WordSearchScreen({
    super.key,
    required this.appState,
    this.autofocus = true,
  });

  final AppState appState;
  final bool autofocus;

  @override
  State<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends State<WordSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
  }

  void _clearSearch() {
    _controller.clear();
    setState(() => _query = '');
    _focusNode.requestFocus();
  }

  void _applyRecentSearch(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(offset: term.length);
    setState(() => _query = term);
    widget.appState.addRecentSearch(term);
  }

  void _submitSearch(String value) {
    final trimmed = value.trim();
    if (trimmed.isNotEmpty) {
      widget.appState.addRecentSearch(trimmed);
    }
  }

  void _openWordDetail(BuildContext context, OppositePair pair) {
    final trimmed = _query.trim();
    if (trimmed.isNotEmpty) {
      widget.appState.addRecentSearch(trimmed);
    }
    Navigator.of(context).pushNamed(AppRoutes.wordDetail, arguments: pair);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final trimmedQuery = _query.trim();
        final repository = widget.appState.repository;
        final results =
            trimmedQuery.isEmpty ? const <OppositePair>[] : repository.search(trimmedQuery);
        final recentSearches = widget.appState.progress.recentSearches;
        final horizontal = AppSpacing.horizontalPadding(context);

        return Scaffold(
          appBar: const OpporaAppBar(title: 'Search Words'),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        AppSpacing.lg,
                        horizontal,
                        AppSpacing.md,
                      ),
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        autofocus: widget.autofocus,
                        textInputAction: TextInputAction.search,
                        onChanged: _onQueryChanged,
                        onSubmitted: _submitSearch,
                        decoration: InputDecoration(
                          hintText: 'Search by word or opposite...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primaryPurple,
                          ),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: _clearSearch,
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                        ),
                      ),
                    ),
                    Expanded(
                      child: trimmedQuery.isEmpty
                          ? _SearchSuggestionsView(
                              recentSearches: recentSearches,
                              suggestedPairs: widget.appState.pairs.take(4).toList(),
                              categoryNameFor: repository.categoryNameById,
                              savedIds: widget.appState.progress.savedIds,
                              onTapRecent: _applyRecentSearch,
                              onRemoveRecent: widget.appState.removeRecentSearch,
                              onClearRecent: widget.appState.clearRecentSearches,
                              onToggleSave: widget.appState.toggleSaved,
                              onOpenPair: (pair) => _openWordDetail(context, pair),
                            )
                          : results.isEmpty
                              ? _NoResultsState(
                                  query: trimmedQuery,
                                  onClear: _clearSearch,
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        horizontal,
                                        0,
                                        horizontal,
                                        AppSpacing.sm,
                                      ),
                                      child: Text(
                                        results.length == 1
                                            ? '1 matching pair for "$trimmedQuery"'
                                            : '${results.length} matching pairs for "$trimmedQuery"',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Expanded(
                                      child: ListView.builder(
                                        padding: EdgeInsets.fromLTRB(
                                          horizontal,
                                          AppSpacing.xs,
                                          horizontal,
                                          AppSpacing.xxl,
                                        ),
                                        itemCount: results.length,
                                        itemBuilder: (context, index) {
                                          final pair = results[index];
                                          return Padding(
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
                                          );
                                        },
                                      ),
                                    ),
                                  ],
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

class _SearchSuggestionsView extends StatelessWidget {
  const _SearchSuggestionsView({
    required this.recentSearches,
    required this.suggestedPairs,
    required this.categoryNameFor,
    required this.savedIds,
    required this.onTapRecent,
    required this.onRemoveRecent,
    required this.onClearRecent,
    required this.onToggleSave,
    required this.onOpenPair,
  });

  final List<String> recentSearches;
  final List<OppositePair> suggestedPairs;
  final String Function(String categoryId) categoryNameFor;
  final Set<String> savedIds;
  final ValueChanged<String> onTapRecent;
  final ValueChanged<String> onRemoveRecent;
  final VoidCallback onClearRecent;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<OppositePair> onOpenPair;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final horizontal = AppSpacing.horizontalPadding(context);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        horizontal,
        AppSpacing.xs,
        horizontal,
        AppSpacing.xxl,
      ),
      children: [
        if (recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Searches', style: textTheme.titleMedium),
              TextButton(
                style: AppButtonStyles.text(),
                onPressed: onClearRecent,
                child: const Text('Clear all'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: recentSearches.map((term) {
              return InputChip(
                avatar: const Icon(
                  Icons.history_rounded,
                  size: 16,
                  color: AppColors.primaryPurple,
                ),
                label: Text(term),
                onPressed: () => onTapRecent(term),
                onDeleted: () => onRemoveRecent(term),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
        ] else ...[
          OpporaCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                const Icon(
                  Icons.tips_and_updates_outlined,
                  color: AppColors.accentBlue,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Search by either word or its opposite—for example, try "Happy" or "Sad".',
                    style: textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        if (suggestedPairs.isNotEmpty) ...[
          Text('Popular Pairs', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          ...suggestedPairs.map((pair) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: OppositePairCard(
                pair: pair,
                categoryLabel: categoryNameFor(pair.categoryId),
                isSaved: savedIds.contains(pair.id),
                onToggleSave: () => onToggleSave(pair.id),
                onTap: () => onOpenPair(pair),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _NoResultsState extends StatelessWidget {
  const _NoResultsState({
    required this.query,
    required this.onClear,
  });

  final String query;
  final VoidCallback onClear;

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
              const Icon(
                Icons.search_off_rounded,
                size: 52,
                color: AppColors.primaryPurple,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No results for "$query"',
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Try checking your spelling or searching for a simpler word or its opposite.',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                style: AppButtonStyles.primary(),
                onPressed: onClear,
                child: const Text('Clear Search'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
