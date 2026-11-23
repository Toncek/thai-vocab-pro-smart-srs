import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/data/repositories/vocab_repository.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/ui/widgets/word_bottom_sheet.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Word> _searchResults = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final results =
        await ref.read(vocabRepositoryProvider).searchWords(query.trim());

    if (mounted) {
      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      backgroundColor: context.themeBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: context.themeTextPrimary,
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: AppTexts.searchHint(lang),
            border: InputBorder.none,
            hintStyle: TextStyle(color: context.themeTextSecondary),
          ),
          style: TextStyle(color: context.themeTextPrimary, fontSize: 18),
          onChanged: _performSearch,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                _performSearch('');
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _searchResults.isEmpty
              ? _searchController.text.trim().isEmpty
                  ? Center(
                      child: Text(
                        AppTexts.enterSearchQuery(lang),
                        style: TextStyle(color: context.themeTextSecondary),
                      ),
                    )
                  : Center(
                      child: Text(
                        AppTexts.noSearchResults(lang),
                        style: TextStyle(color: context.themeTextSecondary),
                      ),
                    )
              : ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final word = _searchResults[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _WordRow(
                        word: word,
                        isHidden:
                            false, // For search results, we can just show them
                        onTap: () {
                          WordBottomSheet.show(context, ref, word);
                        },
                      ),
                    );
                  },
                ),
    );
  }
}

class _WordRow extends ConsumerWidget {
  const _WordRow({
    required this.word,
    required this.isHidden,
    required this.onTap,
  });

  final Word word;
  final bool isHidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final primaryText = AppTexts.primaryText(lang, word.sk, word.cz, word.en);
    final secondaryText =
        AppTexts.secondaryText(lang, word.sk, word.cz, word.en);
    final showSecondary =
        secondaryText != primaryText && secondaryText.isNotEmpty;

    return Card(
      elevation: 0,
      color: context.themeSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Opacity(
          opacity: isHidden ? 0.5 : 1.0,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        primaryText,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              decoration:
                                  isHidden ? TextDecoration.lineThrough : null,
                            ),
                      ),
                      if (showSecondary) ...[
                        const SizedBox(height: 2),
                        Text(
                          secondaryText,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: context.themeTextSecondary,
                                    fontStyle: FontStyle.italic,
                                  ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        AppTexts.wordPhonetic(lang, word),
                        style: TextStyle(
                          color: context.themePrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.right,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        word.th,
                        style: GoogleFonts.sarabun(
                          color: context.themeTextSecondary,
                          fontSize: 14,
                          height: 1.8,
                        ),
                        textAlign: TextAlign.right,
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
  }
}
