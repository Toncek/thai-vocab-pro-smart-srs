import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/utils/language_helper.dart';
import 'package:thajcina/ui/widgets/tone_discrimination_game_widget.dart';
import 'package:thajcina/ui/widgets/tone_rule_calculator_interactive_widget.dart';
import 'package:thajcina/ui/widgets/tone_rule_matrix_widget.dart';

/// Screen providing comprehensive, optional tone practice and rule references.
class ToneStudioScreen extends ConsumerWidget {
  const ToneStudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTexts.toneStudioTitle(lang)),
      ),
      body: const ToneStudioTabs(showSubTabBar: true),
    );
  }
}

/// Reusable tabs for Tone Studio, usable as a standalone screen body or embedded tab.
class ToneStudioTabs extends ConsumerStatefulWidget {
  final bool showSubTabBar;
  final TabController? tabController;

  const ToneStudioTabs({
    super.key,
    this.showSubTabBar = true,
    this.tabController,
  });

  @override
  ConsumerState<ToneStudioTabs> createState() => _ToneStudioTabsState();
}

class _ToneStudioTabsState extends ConsumerState<ToneStudioTabs>
    with SingleTickerProviderStateMixin {
  TabController? _internalController;

  TabController get _effectiveController =>
      widget.tabController ?? _internalController!;

  List<TonePairQuestion> _buildSampleTonePairs(String lang) => [
        TonePairQuestion(
          id: 'tp_1',
          promptWord: AppTexts.tonePair1Prompt(lang),
          toneA: AppTexts.toneMid(lang),
          wordA: 'มา',
          toneB: AppTexts.toneFalling(lang),
          wordB: 'ม่า',
          correctWordIndex: 0,
        ),
        TonePairQuestion(
          id: 'tp_2',
          promptWord: AppTexts.tonePair2Prompt(lang),
          toneA: AppTexts.toneRising(lang),
          wordA: 'ขาว',
          toneB: AppTexts.toneFalling(lang),
          wordB: 'ข้าว',
          correctWordIndex: 1,
        ),
        TonePairQuestion(
          id: 'tp_3',
          promptWord: AppTexts.tonePair3Prompt(lang),
          toneA: AppTexts.toneMid(lang),
          wordA: 'ไกล',
          toneB: AppTexts.toneFalling(lang),
          wordB: 'ใกล้',
          correctWordIndex: 0,
        ),
      ];

  @override
  void initState() {
    super.initState();
    if (widget.tabController == null) {
      _internalController = TabController(length: 3, vsync: this);
    }
  }

  @override
  void didUpdateWidget(covariant ToneStudioTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tabController != oldWidget.tabController) {
      if (widget.tabController == null && _internalController == null) {
        _internalController = TabController(length: 3, vsync: this);
      } else if (widget.tabController != null && _internalController != null) {
        _internalController!.dispose();
        _internalController = null;
      }
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final controller = _effectiveController;

    final tabBarView = TabBarView(
      controller: controller,
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ToneRuleCalculatorInteractiveWidget(
            onToneCalculated: (tone, rationale) {},
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ToneRuleMatrixWidget(language: lang),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ToneDiscriminationGameWidget(
            questions: _buildSampleTonePairs(lang),
            onGameComplete: (score, total) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppTexts.toneStudioScore(lang, score, total)),
                  backgroundColor: Colors.teal,
                ),
              );
            },
          ),
        ),
      ],
    );

    if (!widget.showSubTabBar) {
      return tabBarView;
    }

    return Column(
      children: [
        TabBar(
          controller: controller,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: context.themePrimary,
          indicatorColor: context.themePrimary,
          tabs: [
            Tab(
              icon: const Icon(Icons.calculate_outlined),
              text: AppTexts.toneStudioTabCalculator(lang),
            ),
            Tab(
              icon: const Icon(Icons.grid_on_outlined),
              text: AppTexts.toneStudioTabMatrix(lang),
            ),
            Tab(
              icon: const Icon(Icons.music_note_outlined),
              text: AppTexts.toneStudioTabPractice(lang),
            ),
          ],
        ),
        Expanded(child: tabBarView),
      ],
    );
  }
}
