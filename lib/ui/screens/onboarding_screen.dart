import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/onboarding_service.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  List<_OnboardingPageData> _getPages(String lang) => [
        _OnboardingPageData(
          title: AppTexts.onboarding1Title(lang),
          description: AppTexts.onboarding1Desc(lang),
          icon: Icons.auto_stories_outlined,
          extra: _OnboardingLanguageSelector(
            selectedLang: lang,
            onSelected: (selected) {
              ref.read(languageProvider.notifier).setLanguage(selected);
            },
          ),
        ),
        _OnboardingPageData(
          title: AppTexts.onboarding2Title(lang),
          description: AppTexts.onboarding2Desc(lang),
          icon: Icons.style_outlined,
        ),
        _OnboardingPageData(
          title: AppTexts.onboarding3Title(lang),
          description: AppTexts.onboarding3Desc(lang),
          icon: Icons.record_voice_over_outlined,
          extra: Builder(builder: (context) {
            return Card(
              elevation: 0,
              color: context.themePrimary.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'สวัสดี',
                      style: GoogleFonts.sarabun(
                        fontSize: 32,
                        height: 1.8,
                        fontWeight: FontWeight.bold,
                        color: context.themePrimary,
                      ),
                    ),
                    Text(
                      'sawàtdii',
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppTexts.onboardingExampleMeaning(lang),
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
        _OnboardingPageData(
          title: AppTexts.onboarding4Title(lang),
          description: AppTexts.onboarding4Desc(lang),
          icon: Icons.view_list_outlined,
        ),
      ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final pages = _getPages(lang);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: pages.length,
                itemBuilder: (context, index) {
                  return _OnboardingPage(data: pages[index]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PageIndicator(
                    count: pages.length,
                    currentIndex: _currentPage,
                  ),
                  const SizedBox(height: 32),
                  _buildFooter(context, lang, pages.length),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, String lang, int pagesCount) {
    final isLastPage = _currentPage == pagesCount - 1;

    if (isLastPage) {
      return Column(
        children: [
          ElevatedButton(
            onPressed: () {
              ref.read(onboardingProvider.notifier).completeOnboarding();
            },
            child: Text(AppTexts.startLearningButton(lang)),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              ref.read(onboardingProvider.notifier).completeOnboarding();
            },
            child: Text(AppTexts.viewChaptersButton(lang)),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: () {
            _pageController.animateToPage(
              pagesCount - 1,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            );
          },
          child: Text(AppTexts.skipButton(lang)),
        ),
        FilledButton(
          onPressed: () {
            _pageController.nextPage(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            );
          },
          style: FilledButton.styleFrom(
            minimumSize: const Size(120, 56),
          ),
          child: Text(AppTexts.nextButton(lang)),
        ),
      ],
    );
  }
}

class _OnboardingPageData {
  final String title;
  final String description;
  final IconData icon;
  final Widget? extra;

  const _OnboardingPageData({
    required this.title,
    required this.description,
    required this.icon,
    this.extra,
  });
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingPageData data;

  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    final hasExtra = data.extra != null;
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: hasExtra ? 16 : 40),
            Icon(
              data.icon,
              size: hasExtra ? 72 : 100,
              color: context.themePrimary,
            ),
            SizedBox(height: hasExtra ? 24 : 48),
            Text(
              data.title,
              style: context.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              data.description,
              style: context.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (data.extra != null) ...[
              const SizedBox(height: 24),
              data.extra!,
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _OnboardingLanguageSelector extends StatelessWidget {
  final String selectedLang;
  final ValueChanged<String> onSelected;

  const _OnboardingLanguageSelector({
    required this.selectedLang,
    required this.onSelected,
  });

  static const _options = [
    ('sk', 'Slovenčina', false),
    ('cs', 'Čeština', false),
    ('en', 'English', false),
    ('th', 'ไทย', true),
  ];

  @override
  Widget build(BuildContext context) {
    final normalizedLang = selectedLang == 'enph' ? 'en' : selectedLang;

    return Card(
      elevation: 0,
      color: context.themePrimary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.language, size: 20, color: context.themePrimary),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    AppTexts.onboardingChooseLanguage(selectedLang),
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildOption(context, _options[0], normalizedLang)),
                const SizedBox(width: 8),
                Expanded(child: _buildOption(context, _options[1], normalizedLang)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildOption(context, _options[2], normalizedLang)),
                const SizedBox(width: 8),
                Expanded(child: _buildOption(context, _options[3], normalizedLang)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              AppTexts.onboardingChooseLanguageHint(selectedLang),
              style: context.textTheme.bodySmall?.copyWith(
                color: context.themeTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    (String, String, bool) option,
    String normalizedLang,
  ) {
    final (code, label, isThai) = option;
    final isSelected = normalizedLang == code;
    final labelStyle = isThai
        ? GoogleFonts.sarabun(
            fontSize: 16,
            height: 1.6,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? context.themePrimary : context.themeTextPrimary,
          )
        : context.textTheme.bodyLarge?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? context.themePrimary : context.themeTextPrimary,
          );

    return Material(
      color: isSelected
          ? context.themePrimary.withValues(alpha: 0.14)
          : context.themeSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: Key('onboarding_lang_$code'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => onSelected(code),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? context.themePrimary
                  : context.themeTextSecondary.withValues(alpha: 0.25),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: labelStyle),
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                Icon(Icons.check_circle, size: 18, color: context.themePrimary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;

  const _PageIndicator({
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: isActive ? 24 : 8,
          decoration: BoxDecoration(
            color: isActive
                ? context.themePrimary
                : context.themePrimary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
