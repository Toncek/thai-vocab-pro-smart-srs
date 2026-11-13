import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thajcina/ui/widgets/drills/consonant_cluster_drill_widget.dart';
import 'package:thajcina/ui/theme/app_theme.dart';

void main() {
  group('ConsonantClusterDrillWidget', () {
    final mockCards = [
      const ClusterDrillCard(
        id: '1',
        thaiWord: 'ครู',
        clusterLetters: 'คร',
        isTrueCluster: true,
        romanization: 'khruu',
        ipaPhoneme: 'kʰruː',
      ),
      const ClusterDrillCard(
        id: '2',
        thaiWord: 'ทราบ',
        clusterLetters: 'ทร',
        isTrueCluster: false,
        romanization: 'saap',
        ipaPhoneme: 's',
      ),
    ];

    Widget createWidgetUnderTest({
      required List<ClusterDrillCard> cards,
      required Function(bool isCorrect, ClusterDrillCard card)
          onAnswerSubmitted,
    }) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ConsonantClusterDrillWidget(
            cards: cards,
            onAnswerSubmitted: onAnswerSubmitted,
          ),
        ),
      );
    }

    testWidgets('renders correctly with no cards', (WidgetTester tester) async {
      await tester.pumpWidget(
        createWidgetUnderTest(cards: [], onAnswerSubmitted: (_, __) {}),
      );
      expect(find.text('No cards available.'), findsOneWidget);
    });

    testWidgets('displays Thai word and buttons', (WidgetTester tester) async {
      await tester.pumpWidget(
        createWidgetUnderTest(
          cards: mockCards,
          onAnswerSubmitted: (_, __) {},
        ),
      );

      expect(find.text('ครู'), findsOneWidget);
      expect(find.text('Cluster: คร'), findsOneWidget);
      expect(find.text('[kʰruː]'), findsOneWidget);
      expect(find.text('True Cluster (ควบแท้)'), findsOneWidget);
      expect(find.text('False Cluster (ควบไม่แท้)'), findsOneWidget);
    });

    testWidgets(
        'select true cluster correctly triggers callback and shows feedback',
        (WidgetTester tester) async {
      bool? isCorrectResult;
      ClusterDrillCard? cardResult;

      await tester.pumpWidget(
        createWidgetUnderTest(
          cards: mockCards,
          onAnswerSubmitted: (isCorrect, card) {
            isCorrectResult = isCorrect;
            cardResult = card;
          },
        ),
      );

      await tester.tap(find.text('True Cluster (ควบแท้)'));
      await tester.pump();

      expect(isCorrectResult, true);
      expect(cardResult, mockCards[0]);

      expect(find.text('Correct!'), findsOneWidget);
      expect(
        find.text('True Cluster: Both consonants are pronounced together.'),
        findsOneWidget,
      );
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets(
        'select false cluster correctly triggers callback and shows feedback',
        (WidgetTester tester) async {
      bool? isCorrectResult;
      ClusterDrillCard? cardResult;

      await tester.pumpWidget(
        createWidgetUnderTest(
          cards: mockCards,
          onAnswerSubmitted: (isCorrect, card) {
            isCorrectResult = isCorrect;
            cardResult = card;
          },
        ),
      );

      await tester.tap(find.text('False Cluster (ควบไม่แท้)'));
      await tester.pump();

      expect(isCorrectResult, false);
      expect(cardResult, mockCards[0]);

      expect(find.text('Incorrect'), findsOneWidget);
      expect(
        find.text('True Cluster: Both consonants are pronounced together.'),
        findsOneWidget,
      );
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('moves to next card correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        createWidgetUnderTest(
          cards: mockCards,
          onAnswerSubmitted: (_, __) {},
        ),
      );

      await tester.tap(find.text('True Cluster (ควบแท้)'));
      await tester.pump();

      await tester.tap(find.text('Next'));
      await tester.pump();

      expect(find.text('ทราบ'), findsOneWidget);
      expect(find.text('Cluster: ทร'), findsOneWidget);
      expect(find.text('[s]'), findsOneWidget);

      await tester.tap(find.text('False Cluster (ควบไม่แท้)'));
      await tester.pump();

      expect(find.text('Correct!'), findsOneWidget);
      expect(
        find.text(
            'False Cluster: The pronunciation changes or the second consonant is silent.'),
        findsOneWidget,
      );
      expect(find.text('Finish'), findsOneWidget);
    });
  });
}
