import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taman_kata_ajaib_flutter/models/dictionary_models.dart';
import 'package:taman_kata_ajaib_flutter/models/game_models.dart';
import 'package:taman_kata_ajaib_flutter/models/trophy_models.dart';
import 'package:taman_kata_ajaib_flutter/services/storage_service.dart';
import 'package:taman_kata_ajaib_flutter/widgets/child_avatar_widget.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('GameRepository Content Tests', () {
    test('Uppercase and lowercase tracing letters have 26 A-Z items', () {
      final upper = GameRepository.getTracingItems(1, isLowercase: false);
      final lower = GameRepository.getTracingItems(1, isLowercase: true);
      expect(upper.length, 26);
      expect(lower.length, 26);
      expect(upper.first.letter, 'A');
      expect(lower.first.letter, 'a');
      expect(upper.last.letter, 'Z');
      expect(lower.last.letter, 'z');
    });

    test('Train levels and S-P-O sentence builder have valid data', () {
      final l1 = GameRepository.getTrainWords(1);
      final l2 = GameRepository.getTrainWords(2);
      final l3 = GameRepository.getTrainWords(3);
      final sentences = GameRepository.getTrainWords(1, isSentenceMode: true);

      expect(l1.isNotEmpty, true);
      expect(l2.isNotEmpty, true);
      expect(l3.isNotEmpty, true);
      expect(sentences.length, 10);
      for (final s in sentences) {
        expect(s.syllables.length, 3);
        expect(s.syllables.join(' '), s.word);
      }
    });

    test('Quiz levels and rhyme mode questions have valid answers in choices', () {
      final rhymes = GameRepository.getQuizQuestions(1, isRhymeMode: true);
      expect(rhymes.length, 10);
      for (final q in rhymes) {
        expect(q.choices.contains(q.answerKey), true);
      }
    });

    test('Counting Island 3 levels have valid math answers inside choices', () {
      final l1 = GameRepository.getCountingQuestions(1);
      final l2 = GameRepository.getCountingQuestions(2);
      final l3 = GameRepository.getCountingQuestions(3);

      expect(l1.length, 10);
      expect(l2.length, 10);
      expect(l3.length, 10);

      for (final q in l1) {
        expect(q.type, 'count');
        expect(q.answer, q.firstCount);
        expect(q.choices.contains(q.answer), true);
      }
      for (final q in l2) {
        expect(q.type, 'add');
        expect(q.answer, q.firstCount + q.secondCount);
        expect(q.choices.contains(q.answer), true);
      }
      for (final q in l3) {
        expect(q.type, 'subtract');
        expect(q.answer, q.firstCount - q.secondCount);
        expect(q.choices.contains(q.answer), true);
      }
      expect(GameRepository.numberToIndonesianWord(7), 'Tujuh');
    });

    test('TrophyRepository includes all new milestone trophies', () {
      final ids = TrophyRepository.allTrophies.map((t) => t.id).toSet();
      expect(ids.contains('tracing_lowercase_master'), true);
      expect(ids.contains('letter_match_master'), true);
      expect(ids.contains('adaptive_review_champion'), true);
      expect(ids.contains('train_sentence_master'), true);
      expect(ids.contains('memory_match_master'), true);
      expect(ids.contains('rhyme_master'), true);
      expect(ids.contains('xylophone_maestro'), true);
      expect(ids.contains('counting_l1'), true);
      expect(ids.contains('counting_l2'), true);
      expect(ids.contains('counting_l3'), true);
      expect(ids.contains('counting_master'), true);
      expect(ids.contains('coloring_artist'), true);
      expect(ids.contains('coloring_master'), true);
      expect(ids.contains('bilingual_explorer'), true);
      expect(ids.contains('logic_l1'), true);
      expect(ids.contains('logic_l2'), true);
      expect(ids.contains('logic_l3'), true);
      expect(ids.contains('logic_master'), true);
      expect(ids.contains('my_name_writer'), true);
      expect(ids.contains('independent_reader'), true);
      expect(ids.contains('pet_caretaker'), true);
      expect(ids.contains('magic_tree_harvester'), true);
    });

    test('Logic Garden 3 levels have valid pattern, sort, and compare answers', () {
      final l1 = GameRepository.getLogicQuestions(1);
      final l2 = GameRepository.getLogicQuestions(2);
      final l3 = GameRepository.getLogicQuestions(3);

      expect(l1.length, 8);
      expect(l2.length, 8);
      expect(l3.length, 8);

      for (final q in l1) {
        expect(q.type, 'pattern');
        expect(q.sequenceKeys.isNotEmpty, true);
        expect(q.choices.contains(q.answer), true);
      }
      for (final q in l2) {
        expect(q.type, 'sort');
        expect(q.choices.contains(q.answer), true);
      }
      for (final q in l3) {
        expect(q.type, 'compare');
        final expected = q.leftCount > q.rightCount
            ? 'more'
            : (q.leftCount < q.rightCount ? 'less' : 'equal');
        expect(q.answer, expected);
        expect(q.choices.contains(q.answer), true);
      }
    });

    test('DictionaryRepository provides English translations for every word', () {
      expect(DictionaryRepository.allWords.isNotEmpty, true);
      for (final word in DictionaryRepository.allWords) {
        expect(DictionaryRepository.englishTranslations.containsKey(word.id), true);
        expect(word.englishWord.isNotEmpty, true);
      }
      expect(DictionaryRepository.searchWords('apple').any((w) => w.id == 'dict_apel'), true);
    });
  });

  group('StorageService Multi-Profile & Adaptive Review Tests', () {
    test('Multi-profile slots isolate stars, name, avatar, and accessories', () async {
      // Slot 1 default
      expect(await StorageService.getActiveProfileSlot(), 1);
      await StorageService.saveChildName('Kakak Budi');
      await StorageService.saveStars(75);
      await StorageService.saveEquippedAccessory('crown');

      // Switch to Slot 2
      await StorageService.setActiveProfileSlot(2);
      expect(await StorageService.getActiveProfileSlot(), 2);
      expect(await StorageService.getChildName(), 'Adik Ceria');
      expect(await StorageService.getStars(), 20);
      expect(await StorageService.getEquippedAccessory(), 'none');

      await StorageService.saveChildName('Adik Sari');
      await StorageService.saveStars(45);

      // Switch back to Slot 1 and verify isolation
      await StorageService.setActiveProfileSlot(1);
      expect(await StorageService.getChildName(), 'Kakak Budi');
      expect(await StorageService.getStars(), 75);
      expect(await StorageService.getEquippedAccessory(), 'crown');

      final summaries = await StorageService.getAllProfileSummaries();
      expect(summaries.length, 3);
      expect(summaries[0]['name'], 'Kakak Budi');
      expect(summaries[1]['name'], 'Adik Sari');
    });

    test('Adaptive Review records mistakes and resolves them per profile', () async {
      await StorageService.recordMistake(
        word: 'SEPEDA',
        illustrationKey: 'sepeda',
        source: 'Kereta Suku Kata',
      );
      await StorageService.recordMistake(
        word: 'SEPEDA',
        illustrationKey: 'sepeda',
        source: 'Kuis Sentuh Pintar',
      );

      var list = await StorageService.getNeedsPracticeWords();
      expect(list.length, 1);
      expect(list.first['word'], 'SEPEDA');
      expect(list.first['missCount'], 2);

      await StorageService.markNeedsPracticeWordResolved('SEPEDA');
      list = await StorageService.getNeedsPracticeWords();
      expect(list.isEmpty, true);
    });

    test('Custom words creator parses hyphenated syllables accurately', () async {
      await StorageService.addCustomWord(
        rawSyllables: 'se-ko-lah',
        illustrationKey: 'buku',
      );
      final custom = await StorageService.getCustomWords();
      expect(custom.length, 1);
      expect(custom.first['word'], 'SEKOLAH');
      expect(custom.first['syllables'], ['SE', 'KO', 'LAH']);

      await StorageService.deleteCustomWord('SEKOLAH');
      expect((await StorageService.getCustomWords()).isEmpty, true);
    });

    test('Avatar accessories catalog contains valid items', () {
      expect(ChildAvatarData.allAccessories.length, greaterThanOrEqualTo(6));
      expect(ChildAvatarData.getAccessory('crown').emoji, '👑');
    });

    test('Backup & Restore JSON preserves all profiles and data accurately', () async {
      await StorageService.saveChildName('Bintang Kecil');
      await StorageService.saveStars(123);
      await StorageService.addTrophy('xylophone_maestro');

      final exported = await StorageService.exportAllDataJson();
      expect(exported.contains('taman_kata_ajaib'), true);

      // Wipe preferences to simulate a brand new device
      SharedPreferences.setMockInitialValues({});
      expect(await StorageService.getStars(), 20);

      // Restore backup
      final restored = await StorageService.importAllDataJson(exported);
      expect(restored, true);
      expect(await StorageService.getChildName(), 'Bintang Kecil');
      expect(await StorageService.getStars(), 123);
      expect((await StorageService.getTrophies()).contains('xylophone_maestro'), true);

      // Invalid JSON fails safely
      expect(await StorageService.importAllDataJson('invalid_json'), false);
    });

    test('Coloring progress, Bilingual mode, Calm mode & 7-Day Activity history persist cleanly', () async {
      await StorageService.saveBilingualMode(true);
      await StorageService.saveCalmMode(true);
      expect(await StorageService.getBilingualMode(), true);
      expect(await StorageService.getCalmMode(), true);

      final done1 = await StorageService.markColoringCompleted('rumah');
      final done2 = await StorageService.markColoringCompleted('bunga');
      expect(done1, ['rumah']);
      expect(done2.length, 2);

      final refDate = DateTime(2026, 12, 7);
      await StorageService.recordDailyActivity(addMinutes: 10, addStars: 15, date: refDate);
      await StorageService.recordDailyActivity(
        addMinutes: 5,
        addStars: 8,
        date: refDate.subtract(const Duration(days: 2)),
      );

      final weekly = await StorageService.getWeeklyActivityHistory(referenceDate: refDate);
      expect(weekly.length, 7);
      expect(weekly.last['isToday'], true);
      expect(weekly.last['minutes'], 10);
      expect(weekly.last['stars'], 15);
      expect(weekly[4]['minutes'], 5);
      expect(weekly[4]['stars'], 8);
    });

    test('Virtual Pet & Magic Tree state persists per profile slot', () async {
      final initial = await StorageService.getPetHomeState();
      expect(initial['happiness'], 65);
      expect(initial['treeGrowth'], 1);

      await StorageService.savePetHomeState({
        'happiness': 90,
        'treeGrowth': 5,
        'mealsGiven': 3,
        'harvests': 1,
        'lastWateredDate': '2026-12-08',
      });

      final updated = await StorageService.getPetHomeState();
      expect(updated['happiness'], 90);
      expect(updated['treeGrowth'], 5);
      expect(updated['harvests'], 1);

      // Profile slot 2 stays completely isolated
      await StorageService.setActiveProfileSlot(2);
      final slot2Pet = await StorageService.getPetHomeState();
      expect(slot2Pet['happiness'], 65);
      expect(slot2Pet['mealsGiven'], 0);
    });
  });
}
