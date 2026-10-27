import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/services/onboarding_service.dart';
import 'package:thajcina/services/tts_service.dart';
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
          extra: Builder(builder: (context) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    ref.read(languageProvider.notifier).setLanguage('sk');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: lang == 'sk' ? context.themePrimary : null,
                    foregroundColor: lang == 'sk' ? Colors.white : null,
                  ),
                  child: const Text('Slovenčina 🇸🇰'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.read(languageProvider.notifier).setLanguage('cs');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: lang == 'cs' ? context.themePrimary : null,
                    foregroundColor: lang == 'cs' ? Colors.white : null,
                  ),
                  child: const Text('Čeština 🇨🇿'),
                ),
              ],
            );
          }),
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
                    const SizedBox(height: 16),
                    Consumer(builder: (context, ref, child) {
                      return ElevatedButton.icon(
                        onPressed: () => ref.read(ttsServiceProvider).speak('สวัสดี'),
                        icon: const Icon(Icons.volume_up),
                        label: Text(lang == 'sk' ? 'Vypočuť' : 'Poslechnout'),
                      );
                    }),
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
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Icon(
              data.icon,
              size: 100,
              color: context.themePrimary,
            ),
            const SizedBox(height: 48),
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
              const SizedBox(height: 32),
              data.extra!,
            ],
            const SizedBox(height: 40),
          ],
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
