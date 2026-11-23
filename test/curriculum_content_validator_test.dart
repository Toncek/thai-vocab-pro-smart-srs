import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Curriculum Content QA Validator (T02)', () {
    final chaptersDir = Directory('assets/chapters');

    test(
        'All 80 chapter files exist exactly once with IDs 1..80 and valid orderIndex',
        () async {
      expect(chaptersDir.existsSync(), isTrue,
          reason: 'assets/chapters must exist');

      final files = chaptersDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList();

      expect(files.length, 80,
          reason: 'There must be exactly 80 chapter JSON files');

      final seenIds = <int>{};
      final seenFiles = <String>{};

      for (int i = 1; i <= 80; i++) {
        final expectedName = 'chapter_${i.toString().padLeft(2, '0')}.json';
        final file = File('${chaptersDir.path}/$expectedName');
        expect(file.existsSync(), isTrue, reason: '$expectedName must exist');

        final content =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        final id = (content['id'] as num?)?.toInt() ??
            (content['chapter_id'] as num?)?.toInt();
        expect(id, i, reason: 'Chapter file $expectedName must have id $i');
        seenIds.add(id!);
        seenFiles.add(expectedName);

        final orderIndex = (content['orderIndex'] as num?)?.toInt();
        expect(orderIndex, isNotNull,
            reason: 'orderIndex must be present in $expectedName');
        expect(orderIndex, inInclusiveRange(0, 80));
      }

      expect(seenIds.length, 80);
      expect(seenFiles.length, 80);
    });

    test(
        'No duplicate content IDs within any chapter or across the entire pack',
        () async {
      final allWordIds = <String>{};
      final allSentenceIds = <String>{};

      for (int i = 1; i <= 80; i++) {
        final fileName = 'chapter_${i.toString().padLeft(2, '0')}.json';
        final file = File('${chaptersDir.path}/$fileName');
        final content =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

        final words = (content['words'] as List<dynamic>? ?? []);
        final sentences = (content['sentences'] as List<dynamic>? ?? []);

        for (final w in words) {
          final id = w['id']?.toString() ?? '';
          expect(id.isNotEmpty, isTrue,
              reason: 'Word in $fileName has empty ID');
          expect(allWordIds.contains(id), isFalse,
              reason: 'Duplicate word ID: $id in $fileName');
          allWordIds.add(id);
        }

        for (final s in sentences) {
          final id = s['id']?.toString() ?? '';
          expect(id.isNotEmpty, isTrue,
              reason: 'Sentence in $fileName has empty ID');
          expect(allSentenceIds.contains(id), isFalse,
              reason: 'Duplicate sentence ID: $id in $fileName');
          allSentenceIds.add(id);
        }
      }

      expect(allWordIds.length, 1560,
          reason: 'Canonical release vocabulary count is 1560');
      expect(allSentenceIds.length, 450,
          reason: 'Canonical baseline sentence count is 450');
    });

    test('Required locale fields exist on all vocabulary and sentence records',
        () async {
      var totalWords = 0;
      var totalSentences = 0;

      for (int i = 1; i <= 80; i++) {
        final fileName = 'chapter_${i.toString().padLeft(2, '0')}.json';
        final file = File('${chaptersDir.path}/$fileName');
        final content =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

        final words = (content['words'] as List<dynamic>? ?? []);
        for (final w in words) {
          totalWords++;
          final id = w['id'];
          expect(w['th']?.toString().isNotEmpty, isTrue,
              reason: 'Missing th in $id ($fileName)');
          expect(w['cz']?.toString().isNotEmpty, isTrue,
              reason: 'Missing cz in $id ($fileName)');
          expect(w['sk']?.toString().isNotEmpty, isTrue,
              reason: 'Missing sk in $id ($fileName)');
          expect(w['en']?.toString().isNotEmpty, isTrue,
              reason: 'Missing en in $id ($fileName)');
          expect(w['czph']?.toString().isNotEmpty, isTrue,
              reason: 'Missing czph in $id ($fileName)');
          expect(w['skph']?.toString().isNotEmpty, isTrue,
              reason: 'Missing skph in $id ($fileName)');
          expect(w['enph']?.toString().isNotEmpty, isTrue,
              reason: 'Missing enph in $id ($fileName)');
        }

        final sentences = (content['sentences'] as List<dynamic>? ?? []);
        for (final s in sentences) {
          totalSentences++;
          final id = s['id'];
          expect(s['th']?.toString().isNotEmpty, isTrue,
              reason: 'Missing th in sentence $id ($fileName)');
          expect(s['cz']?.toString().isNotEmpty, isTrue,
              reason: 'Missing cz in sentence $id ($fileName)');
          expect(s['sk']?.toString().isNotEmpty, isTrue,
              reason: 'Missing sk in sentence $id ($fileName)');
          expect(s['en']?.toString().isNotEmpty, isTrue,
              reason: 'Missing en in sentence $id ($fileName)');
          expect(s['enph']?.toString().isNotEmpty, isTrue,
              reason: 'Missing enph in sentence $id ($fileName)');
        }
      }

      expect(totalWords, 1560);
      expect(totalSentences, 450);
    });

    test(
        'All enph and en fields across chapters and story_curriculum have zero Czech/Slovak diacritics',
        () async {
      final czSkDiacritics = RegExp(r'[áčďéěíĺľňóôřšťúůýžÁČĎÉĚÍĹĽŇÓÔŘŠŤÚŮÝŽ]');

      var wordCount = 0;
      var sentenceCount = 0;
      for (int i = 1; i <= 80; i++) {
        final fileName = 'chapter_${i.toString().padLeft(2, '0')}.json';
        final file = File('${chaptersDir.path}/$fileName');
        final content =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

        final nameEn = content['name_en']?.toString() ?? '';
        expect(nameEn.isNotEmpty, isTrue, reason: 'Missing name_en in $fileName');
        expect(czSkDiacritics.hasMatch(nameEn.replaceAll('Kamzík', '')), isFalse,
            reason: 'Czech/Slovak diacritic in name_en of $fileName: $nameEn');

        final words = (content['words'] as List<dynamic>? ?? []);
        for (final w in words) {
          wordCount++;
          final id = w['id'];
          final enph = w['enph']?.toString() ?? '';
          final en = w['en']?.toString() ?? '';
          expect(enph.isNotEmpty, isTrue,
              reason: 'Empty enph in word $id ($fileName)');
          expect(czSkDiacritics.hasMatch(enph), isFalse,
              reason: 'Czech/Slovak diacritic in word enph $id ($fileName): $enph');
          expect(czSkDiacritics.hasMatch(en.replaceAll('Kamzík', '')), isFalse,
              reason: 'Czech/Slovak diacritic in word en $id ($fileName): $en');
        }

        final sentences = (content['sentences'] as List<dynamic>? ?? []);
        for (final s in sentences) {
          sentenceCount++;
          final id = s['id'];
          final enph = s['enph']?.toString() ?? '';
          final en = s['en']?.toString() ?? '';
          expect(enph.isNotEmpty, isTrue,
              reason: 'Empty enph in sentence $id ($fileName)');
          expect(czSkDiacritics.hasMatch(enph), isFalse,
              reason:
                  'Czech/Slovak diacritic in sentence enph $id ($fileName): $enph');
          expect(czSkDiacritics.hasMatch(en.replaceAll('Kamzík', '')), isFalse,
              reason: 'Czech/Slovak diacritic in sentence en $id ($fileName): $en');
        }
      }
      expect(wordCount, 1560);
      expect(sentenceCount, 450);

      final storyRaw = File('assets/story_curriculum.json').readAsStringSync();
      final storyJson = jsonDecode(storyRaw) as Map<String, dynamic>;

      final dialogueLines =
          (storyJson['dialogueLines'] as List<dynamic>? ?? []);
      expect(dialogueLines.length, 640);
      for (final line in dialogueLines) {
        final id = line['id'];
        final enph = line['enph']?.toString() ?? '';
        expect(enph.isNotEmpty, isTrue,
            reason: 'Empty enph in dialogueLine $id');
        expect(czSkDiacritics.hasMatch(enph), isFalse,
            reason: 'Czech/Slovak diacritic in dialogueLine enph $id: $enph');
      }

      final choices = (storyJson['choices'] as List<dynamic>? ?? []);
      expect(choices.length, 640);
      for (final choice in choices) {
        final id = choice['id'];
        final enph = choice['enph']?.toString() ?? '';
        expect(enph.isNotEmpty, isTrue, reason: 'Empty enph in choice $id');
        expect(czSkDiacritics.hasMatch(enph), isFalse,
            reason: 'Czech/Slovak diacritic in choice enph $id: $enph');
      }

      void checkAllEnFields(dynamic node, String path) {
        if (node is Map<String, dynamic>) {
          for (final entry in node.entries) {
            if (entry.key == 'en' && entry.value is String) {
              final val = (entry.value as String).replaceAll('Kamzík', '');
              expect(czSkDiacritics.hasMatch(val), isFalse,
                  reason:
                      'Czech/Slovak diacritic in story_curriculum $path.en: ${entry.value}');
            } else {
              checkAllEnFields(entry.value, '$path.${entry.key}');
            }
          }
        } else if (node is List<dynamic>) {
          for (var idx = 0; idx < node.length; idx++) {
            checkAllEnFields(node[idx], '$path[$idx]');
          }
        }
      }

      checkAllEnFields(storyJson, 'story_curriculum');
    });

    test(
        'Verified English label corrections (name_en) are accurate in chapter files',
        () async {
      final corrections = {
        15: 'Adjectives I',
        16: 'Adjectives II',
        18: 'Adverbs',
        21: 'Words with ใ (Mai Muan)',
        70: 'Measures and Weights',
        77: 'Mountains, Rivers and Cardinal Directions',
      };

      for (final entry in corrections.entries) {
        final fileName = 'chapter_${entry.key.toString().padLeft(2, '0')}.json';
        final file = File('${chaptersDir.path}/$fileName');
        final content =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        expect(content['name_en'], entry.value,
            reason: 'Chapter ${entry.key} name_en mismatch');
      }
    });

    test(
        'Ch 30 w_30_0 Thai spelling is corrected to ห้องนั่งเล่น with valid syllables',
        () async {
      final file = File('${chaptersDir.path}/chapter_30.json');
      final content =
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final words = content['words'] as List<dynamic>;
      final w0 =
          words.firstWhere((w) => w['id'] == 'w_30_0') as Map<String, dynamic>;

      expect(w0['th'], 'ห้องนั่งเล่น');
      expect(w0['cz'], 'obývací pokoj');
      expect(w0['sk'], 'obývačka');
      expect(w0['en'], 'living room');
      expect(w0['czph'], 'hóng nang len');
      expect(w0['skph'], 'hóng nang len');

      final syllables = w0['syllables'] as List<dynamic>;
      expect(syllables.length, 3);
      expect(syllables[0]['raw_syllable'], 'ห้อง');
      expect(syllables[1]['raw_syllable'], 'นั่ง');
      expect(syllables[2]['raw_syllable'], 'เล่น');
    });

    test(
        'Every chapter has at least 8 words and unique sentence sets across all 80 chapters',
        () {
      final seenSentenceSets = <String, int>{};
      for (int i = 1; i <= 80; i++) {
        final fileName = 'chapter_${i.toString().padLeft(2, '0')}.json';
        final file = File('${chaptersDir.path}/$fileName');
        final content =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        final words = content['words'] as List<dynamic>? ?? [];
        final sentences = content['sentences'] as List<dynamic>? ?? [];
        expect(words.length, greaterThanOrEqualTo(8),
            reason: '$fileName must have at least 8 vocabulary words');
        expect(sentences, isNotEmpty,
            reason: '$fileName must have at least 1 sentence');
        final key =
            sentences.map((s) => (s as Map<String, dynamic>)['th']).join('|');
        expect(seenSentenceSets.containsKey(key), isFalse,
            reason:
                '$fileName duplicates sentence set of chapter ${seenSentenceSets[key]}');
        seenSentenceSets[key] = i;
      }
    });

    test(
        'Zero PUA Unicode glyphs exist in bundled assets and PUA report records total 0',
        () async {
      final puaRegex = RegExp(r'[\uE000-\uF8FF]');
      for (int i = 1; i <= 80; i++) {
        final fileName = 'chapter_${i.toString().padLeft(2, '0')}.json';
        final raw = File('${chaptersDir.path}/$fileName').readAsStringSync();
        expect(puaRegex.hasMatch(raw), isFalse,
            reason: 'Found PUA character in $fileName');
      }
      final storyRaw = File('assets/story_curriculum.json').readAsStringSync();
      expect(puaRegex.hasMatch(storyRaw), isFalse,
          reason: 'Found PUA character in assets/story_curriculum.json');

      final reportFile = File('docs/PUA_GLYPH_REPORT.json');
      expect(reportFile.existsSync(), isTrue,
          reason: 'docs/PUA_GLYPH_REPORT.json must exist');

      final report =
          jsonDecode(reportFile.readAsStringSync()) as Map<String, dynamic>;
      expect(report['total'], 0);
      final glyphs = report['glyphs'] as List<dynamic>;
      expect(glyphs, isEmpty);
    });

    test('assets/curriculum.json is documented as legacy unbundled blueprint',
        () {
      final legacy = File('assets/curriculum.json');
      expect(legacy.existsSync(), isTrue);

      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec.contains('assets/curriculum.json'), isFalse,
          reason: 'pubspec must not bundle legacy curriculum.json');
    });
  });
}
