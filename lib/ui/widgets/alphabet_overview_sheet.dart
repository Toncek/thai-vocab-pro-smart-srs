import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/ui/view_models/home_view_model.dart';
import 'package:thajcina/data/models/script_element.dart';
import 'package:thajcina/utils/language_helper.dart';

class AlphabetOverviewSheet {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.themeSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Consumer(
              builder: (context, ref, _) {
                final modulesAsync = ref.watch(scriptModulesProvider);
                final lang = ref.watch(languageProvider);

                return modulesAsync.when(
                  data: (curriculum) {
                    return _AlphabetOverviewContent(
                      curriculum: curriculum,
                      scrollController: scrollController,
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Center(child: Text(AppTexts.mapError(lang, e))),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _AlphabetOverviewContent extends ConsumerWidget {
  final ScriptCurriculum curriculum;
  final ScrollController scrollController;

  const _AlphabetOverviewContent({
    required this.curriculum,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          AppTexts.thaiAlphabet(lang),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: context.themeTextPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  tabs: [
                    Tab(text: AppTexts.consonantsCount(lang, 44)),
                    Tab(text: AppTexts.vowelsCount(lang, 32)),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildGrid(
                          context,
                          curriculum.consonants
                              .map((c) => _GridItem(
                                  char: c.char, subtitle: c.localizedName(lang)))
                              .toList()),
                      _buildGrid(
                          context,
                          curriculum.vowels
                              .map((c) => _GridItem(
                                  char: c.char,
                                  subtitle: AppTexts.phoneticFor(lang,
                                      skph: c.transcription,
                                      czph: c.transcription)))
                              .toList()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(BuildContext context, List<_GridItem> items) {
    return GridView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          decoration: BoxDecoration(
            color: context.themeBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: context.themeTextSecondary.withValues(alpha: 0.1)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.char,
                style: TextStyle(
                  fontSize: 28,
                  color: context.themeTextPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.subtitle,
                style: TextStyle(
                  fontSize: 10,
                  color: context.themeTextSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GridItem {
  final String char;
  final String subtitle;

  _GridItem({required this.char, required this.subtitle});
}
