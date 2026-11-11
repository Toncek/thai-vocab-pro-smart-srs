import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thajcina/services/language_provider.dart';
import 'package:thajcina/ui/theme/app_theme.dart';
import 'package:thajcina/widgets/tone_discrimination_game_widget.dart';
import 'package:thajcina/widgets/tone_rule_calculator_interactive_widget.dart';
import 'package:thajcina/widgets/tone_rule_matrix_widget.dart';

/// Screen providing comprehensive, optional tone practice and rule references.
class ToneStudioScreen extends ConsumerStatefulWidget {
  const ToneStudioScreen({super.key});

  @override
  ConsumerState<ToneStudioScreen> createState() => _ToneStudioScreenState();
}

class _ToneStudioScreenState extends ConsumerState<ToneStudioScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const List<TonePairQuestion> _sampleTonePairs = [
    TonePairQuestion(
      id: 'tp_1',
      promptWord: 'มา (prísť) vs ม่า (babička)',
      toneA: 'Stredný',
      wordA: 'มา',
      toneB: 'Klesavý',
      wordB: 'ม่า',
      correctWordIndex: 0,
    ),
    TonePairQuestion(
      id: 'tp_2',
      promptWord: 'ขาว (biely) vs ข้าว (ryža)',
      toneA: 'Stúpavý',
      wordA: 'ขาว',
      toneB: 'Klesavý',
      wordB: 'ข้าว',
      correctWordIndex: 1,
    ),
    TonePairQuestion(
      id: 'tp_3',
      promptWord: 'ไกล (ďaleko) vs ใกล้ (blízko)',
      toneA: 'Stredný',
      wordA: 'ไกล',
      toneB: 'Klesavý',
      wordB: 'ใกล้',
      correctWordIndex: 0,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tóny a pravidlá'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: context.themePrimary,
          indicatorColor: context.themePrimary,
          tabs: const [
            Tab(icon: Icon(Icons.calculate_outlined), text: 'Kalkulačka'),
            Tab(icon: Icon(Icons.grid_on_outlined), text: 'Matica pravidiel'),
            Tab(icon: Icon(Icons.music_note_outlined), text: 'Cvičenie tónov'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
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
              questions: _sampleTonePairs,
              onGameComplete: (score, total) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Výsledok: $score / $total správne!'),
                    backgroundColor: Colors.teal,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
