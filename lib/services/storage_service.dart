import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_models.dart';
import '../models/daily_mission_models.dart';

class StorageService {
  static const String _keyStars = 'taman_kata_stars';
  static const String _keyStickers = 'taman_kata_stickers';
  static const String _keyPlacedStickers = 'taman_kata_placed_stickers';
  static const String _keyScreenTimeLimit = 'taman_kata_screen_time_limit';
  static const String _keyPlayTimeSeconds = 'taman_kata_play_time_seconds';
  static const String _keyPlayTimeDate = 'taman_kata_play_time_date';
  static const String _keyTracingIndex = 'taman_kata_tracing_index';
  static const String _keyCompletedLetters = 'taman_kata_completed_letters';
  static const String _keyTrainIndex = 'taman_kata_train_index';
  static const String _keyBalloonIndex = 'taman_kata_balloon_index';
  static const String _keyQuizIndex = 'taman_kata_quiz_index';
  static const String _keyCompletedStories = 'taman_kata_completed_stories';
  static const String _keyPlaygroundTheme = 'taman_kata_playground_theme';
  static const String _keyLastVisitedIsland = 'taman_kata_last_visited_island';
  static const String _keyOpenedChests = 'taman_kata_opened_chests';
  static const String _keyChildName = 'taman_kata_child_name';
  static const String _keyChildAvatar = 'taman_kata_child_avatar';
  static const String _keyVoiceGender = 'taman_kata_voice_gender';
  static const String _keySpeechSpeed = 'taman_kata_speech_speed';
  static const String _keyMapTimeMode = 'taman_kata_map_time_mode';
  static const String _keyLastDailySpinDate = 'taman_kata_last_daily_spin_date';
  static const String _keyDailyStreak = 'taman_kata_daily_streak';
  static const String _keyLearnedWords = 'taman_kata_learned_words';
  static const String _keyVoiceRecordings = 'taman_kata_voice_recordings';
  static const String _keyDailyMissions = 'taman_kata_daily_missions';
  static const String _keyDailyMissionsDate = 'taman_kata_daily_missions_date';
  static const String _keyAllMissionsBonusClaimed = 'taman_kata_daily_all_claimed';
  static const String _keySpeedRushHighScore = 'taman_kata_speed_rush_high_score';
  static const String _keySpeedRushBestCombo = 'taman_kata_speed_rush_best_combo';
  static const String _keyNeedsPracticeWords = 'taman_kata_needs_practice_words';
  static const String _keyActiveProfileSlot = 'taman_kata_active_profile_slot';
  static const String _keyCustomWords = 'taman_kata_custom_words';
  static const String _keySyllableColorMode = 'taman_kata_syllable_color_mode';
  static const String _keyUnlockedAccessories = 'taman_kata_unlocked_accessories';
  static const String _keyEquippedAccessory = 'taman_kata_equipped_accessory';
  static const String _keyCompletedColorings = 'taman_kata_completed_colorings';
  static const String _keyBilingualMode = 'taman_kata_bilingual_mode';
  static const String _keyCalmMode = 'taman_kata_calm_mode';
  static const String _keyWeeklyActivity = 'taman_kata_weekly_activity';
  static const String _keyPetHomeState = 'taman_kata_pet_home_state';

  // --- RUMAH SAHABAT MIKO (VIRTUAL PET & POHON KATA AJAIB) ---
  static Future<Map<String, dynamic>> getPetHomeState() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final raw = prefs.getString(_pKey(_keyPetHomeState, slot));
    final defaults = <String, dynamic>{
      'happiness': 65,
      'treeGrowth': 1, // 0..5 (5 = ready to harvest +10 stars!)
      'mealsGiven': 0,
      'harvests': 0,
      'lastWateredDate': '',
    };
    if (raw == null || raw.isEmpty) return defaults;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return {...defaults, ...decoded};
      }
    } catch (_) {}
    return defaults;
  }

  static Future<void> savePetHomeState(Map<String, dynamic> state) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(_pKey(_keyPetHomeState, slot), jsonEncode(state));
  }

  // --- STUDIO MEWARNAI AJAIB (COLORING) ---
  static Future<List<String>> getCompletedColorings() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final raw = prefs.getString(_pKey(_keyCompletedColorings, slot));
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<String>> markColoringCompleted(String templateId) async {
    final list = await getCompletedColorings();
    if (!list.contains(templateId)) {
      list.add(templateId);
      final prefs = await SharedPreferences.getInstance();
      final slot = await getActiveProfileSlot();
      await prefs.setString(_pKey(_keyCompletedColorings, slot), jsonEncode(list));
    }
    return list;
  }

  // --- MODE BILINGUAL (ID <-> EN) & MODE TENANG (CALM MODE) ---
  static Future<bool> getBilingualMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyBilingualMode) ?? false;
  }

  static Future<void> saveBilingualMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBilingualMode, enabled);
  }

  static Future<bool> getCalmMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyCalmMode) ?? false;
  }

  static Future<void> saveCalmMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyCalmMode, enabled);
  }

  // --- GRAFIK AKTIVITAS BELAJAR 7 HARI (WEEKLY ANALYTICS) ---
  static String _formatDateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String _indonesianWeekdayShort(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Sen';
      case DateTime.tuesday:
        return 'Sel';
      case DateTime.wednesday:
        return 'Rab';
      case DateTime.thursday:
        return 'Kam';
      case DateTime.friday:
        return 'Jum';
      case DateTime.saturday:
        return 'Sab';
      case DateTime.sunday:
      default:
        return 'Min';
    }
  }

  static Future<void> recordDailyActivity({
    int addMinutes = 0,
    int addStars = 0,
    DateTime? date,
  }) async {
    if (addMinutes <= 0 && addStars <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final storageKey = _pKey(_keyWeeklyActivity, slot);
    final raw = prefs.getString(storageKey);

    Map<String, dynamic> history = {};
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          history = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    final targetDate = date ?? DateTime.now();
    final dateKey = _formatDateKey(targetDate);
    final existing = history[dateKey] is Map
        ? Map<String, dynamic>.from(history[dateKey] as Map)
        : <String, dynamic>{'minutes': 0, 'stars': 0};

    existing['minutes'] = ((existing['minutes'] as num?)?.toInt() ?? 0) + addMinutes;
    existing['stars'] = ((existing['stars'] as num?)?.toInt() ?? 0) + addStars;
    history[dateKey] = existing;

    // Keep only last 14 days to prevent unbounded growth
    final cutoff = targetDate.subtract(const Duration(days: 14));
    final cutoffKey = _formatDateKey(cutoff);
    history.removeWhere((k, _) => k.compareTo(cutoffKey) < 0);

    await prefs.setString(storageKey, jsonEncode(history));
  }

  static Future<List<Map<String, dynamic>>> getWeeklyActivityHistory({
    DateTime? referenceDate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final storageKey = _pKey(_keyWeeklyActivity, slot);
    final raw = prefs.getString(storageKey);

    Map<String, dynamic> history = {};
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          history = decoded;
        }
      } catch (_) {}
    }

    final today = referenceDate ?? DateTime.now();
    final List<Map<String, dynamic>> result = [];
    for (int i = 6; i >= 0; i--) {
      final dt = today.subtract(Duration(days: i));
      final key = _formatDateKey(dt);
      final entry = history[key] is Map ? history[key] as Map : null;
      result.add({
        'date': key,
        'dayLabel': _indonesianWeekdayShort(dt.weekday),
        'minutes': (entry?['minutes'] as num?)?.toInt() ?? 0,
        'stars': (entry?['stars'] as num?)?.toInt() ?? 0,
        'isToday': i == 0,
      });
    }
    return result;
  }

  // --- KOSTUM & AKSESORI SAHABAT (AVATAR DRESS-UP) ---
  static Future<List<String>> getUnlockedAccessories() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final raw = prefs.getString(_pKey(_keyUnlockedAccessories, slot));
    if (raw == null || raw.isEmpty) return ['none'];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final res = list.map((e) => e.toString()).toList();
      if (!res.contains('none')) res.insert(0, 'none');
      return res;
    } catch (_) {
      return ['none'];
    }
  }

  static Future<void> saveUnlockedAccessories(List<String> accIds) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(_pKey(_keyUnlockedAccessories, slot), jsonEncode(accIds));
  }

  static Future<String> getEquippedAccessory() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getString(_pKey(_keyEquippedAccessory, slot)) ?? 'none';
  }

  static Future<void> saveEquippedAccessory(String accId) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(_pKey(_keyEquippedAccessory, slot), accId);
  }

  // --- CADANGKAN & PULIHKAN DATA BELAJAR (BACKUP & RESTORE JSON) ---
  static Future<String> exportAllDataJson() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('taman_kata_')).toList()..sort();
    final Map<String, dynamic> entries = {};

    for (final k in keys) {
      final val = prefs.get(k);
      if (val is int) {
        entries[k] = {'t': 'int', 'v': val};
      } else if (val is bool) {
        entries[k] = {'t': 'bool', 'v': val};
      } else if (val is double) {
        entries[k] = {'t': 'double', 'v': val};
      } else if (val is String) {
        entries[k] = {'t': 'str', 'v': val};
      } else if (val is List<String>) {
        entries[k] = {'t': 'list', 'v': val};
      }
    }

    final payload = {
      'app': 'taman_kata_ajaib',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'entries': entries,
    };
    return jsonEncode(payload);
  }

  static Future<bool> importAllDataJson(String rawJson) async {
    try {
      final decoded = jsonDecode(rawJson.trim());
      if (decoded is! Map<String, dynamic>) return false;
      if (decoded['app'] != 'taman_kata_ajaib') return false;
      final entries = decoded['entries'];
      if (entries is! Map) return false;

      final prefs = await SharedPreferences.getInstance();
      for (final entry in entries.entries) {
        final key = entry.key.toString();
        if (!key.startsWith('taman_kata_')) continue;
        final spec = entry.value;
        if (spec is! Map) continue;
        final type = spec['t'];
        final val = spec['v'];

        if (type == 'int' && val is num) {
          await prefs.setInt(key, val.toInt());
        } else if (type == 'bool' && val is bool) {
          await prefs.setBool(key, val);
        } else if (type == 'double' && val is num) {
          await prefs.setDouble(key, val.toDouble());
        } else if (type == 'str' && val is String) {
          await prefs.setString(key, val);
        } else if (type == 'list' && val is List) {
          await prefs.setStringList(key, val.map((e) => e.toString()).toList());
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  // --- MODE WARNA SUKU KATA (RAMAH DISLEKSIA) ---
  static Future<bool> getSyllableColorMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keySyllableColorMode) ?? true;
  }

  static Future<void> saveSyllableColorMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySyllableColorMode, enabled);
  }

  // --- KATA KUSTOM ORANG TUA / GURU ---
  static Future<List<Map<String, dynamic>>> getCustomWords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCustomWords);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> addCustomWord({
    required String rawSyllables,
    required String illustrationKey,
  }) async {
    final parts = rawSyllables
        .trim()
        .toUpperCase()
        .split(RegExp(r'[-\s]+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return;

    final fullWord = parts.join('');
    final prefs = await SharedPreferences.getInstance();
    final list = await getCustomWords();
    list.removeWhere((m) => (m['word'] as String?)?.toUpperCase() == fullWord);

    list.insert(0, {
      'word': fullWord,
      'syllables': parts,
      'illustrationKey': illustrationKey,
      'createdAt': DateTime.now().toIso8601String(),
    });
    await prefs.setString(_keyCustomWords, jsonEncode(list));
  }

  static Future<void> deleteCustomWord(String word) async {
    final clean = word.trim().toUpperCase();
    final prefs = await SharedPreferences.getInstance();
    final list = await getCustomWords();
    list.removeWhere((m) => (m['word'] as String?)?.toUpperCase() == clean);
    await prefs.setString(_keyCustomWords, jsonEncode(list));
  }

  // --- SISTEM MULTI-PROFIL ANAK (3 SLOT: KAKAK & ADIK) ---
  static String _pKey(String baseKey, int slot) =>
      slot <= 1 ? baseKey : '${baseKey}_p$slot';

  static Future<int> getActiveProfileSlot() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(_keyActiveProfileSlot) ?? 1).clamp(1, 3);
  }

  static Future<void> setActiveProfileSlot(int slot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyActiveProfileSlot, slot.clamp(1, 3));
  }

  static String _defaultProfileName(int slot) {
    switch (slot) {
      case 2:
        return 'Adik Ceria';
      case 3:
        return 'Sahabat Kecil';
      case 1:
      default:
        return 'Juara Cilik';
    }
  }

  static String _defaultProfileAvatar(int slot) {
    switch (slot) {
      case 2:
        return 'cici';
      case 3:
        return 'kiki';
      case 1:
      default:
        return 'miko';
    }
  }

  static Future<List<Map<String, dynamic>>> getAllProfileSummaries() async {
    final prefs = await SharedPreferences.getInstance();
    final activeSlot = (prefs.getInt(_keyActiveProfileSlot) ?? 1).clamp(1, 3);
    final List<Map<String, dynamic>> summaries = [];

    for (int slot = 1; slot <= 3; slot++) {
      final name = prefs.getString(_pKey(_keyChildName, slot)) ?? _defaultProfileName(slot);
      final avatar = prefs.getString(_pKey(_keyChildAvatar, slot)) ?? _defaultProfileAvatar(slot);
      final stars = prefs.getInt(_pKey(_keyStars, slot)) ?? 20;
      final trophiesRaw = prefs.getString(_pKey(_keyTrophies, slot));
      int trophyCount = 0;
      if (trophiesRaw != null) {
        try {
          trophyCount = (jsonDecode(trophiesRaw) as List).length;
        } catch (_) {}
      }
      summaries.add({
        'slot': slot,
        'name': name,
        'avatarId': avatar,
        'stars': stars,
        'trophyCount': trophyCount,
        'isActive': slot == activeSlot,
      });
    }
    return summaries;
  }

  static Future<String> getChildAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getString(_pKey(_keyChildAvatar, slot)) ?? _defaultProfileAvatar(slot);
  }

  static Future<void> saveChildAvatar(String avatarId) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(_pKey(_keyChildAvatar, slot), avatarId);
  }

  static Future<String> getVoiceGender() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyVoiceGender) ?? 'female';
  }

  static Future<void> saveVoiceGender(String gender) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyVoiceGender, gender == 'male' ? 'male' : 'female');
  }

  static Future<String> getSpeechSpeed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySpeechSpeed) ?? 'normal';
  }

  static Future<void> saveSpeechSpeed(String speed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySpeechSpeed, speed == 'slow' ? 'slow' : 'normal');
  }

  static Future<String> getMapTimeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyMapTimeMode) ?? 'auto';
  }

  static Future<void> saveMapTimeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyMapTimeMode, mode);
  }

  static Future<String> getChildName() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getString(_pKey(_keyChildName, slot)) ?? _defaultProfileName(slot);
  }

  static Future<void> saveChildName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(
      _pKey(_keyChildName, slot),
      name.trim().isEmpty ? _defaultProfileName(slot) : name.trim(),
    );
  }

  static Future<String> getLastVisitedIsland() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getString(_pKey(_keyLastVisitedIsland, slot)) ?? 'tracing';
  }

  static Future<void> saveLastVisitedIsland(String route) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(_pKey(_keyLastVisitedIsland, slot), route);
  }

  // --- SUARAKU AJAIB / VOICE RECORDING METHODS ---
  static Future<List<Map<String, dynamic>>> getVoiceRecordingMetas() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final raw = prefs.getString(_pKey(_keyVoiceRecordings, slot));
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveVoiceRecordingMeta(Map<String, dynamic> item) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final list = await getVoiceRecordingMetas();
    final key = item['key'] as String;
    list.removeWhere((m) => m['key'] == key);
    list.insert(0, item);
    await prefs.setString(_pKey(_keyVoiceRecordings, slot), jsonEncode(list));
  }

  static Future<void> deleteVoiceRecordingMeta(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final list = await getVoiceRecordingMetas();
    list.removeWhere((m) => m['key'] == key);
    await prefs.setString(_pKey(_keyVoiceRecordings, slot), jsonEncode(list));
  }

  static Future<List<String>> getOpenedChests() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final jsonStr = prefs.getString(_pKey(_keyOpenedChests, slot));
    if (jsonStr == null) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> markChestOpened(String chestId) async {
    final opened = await getOpenedChests();
    if (!opened.contains(chestId)) {
      opened.add(chestId);
      final prefs = await SharedPreferences.getInstance();
      final slot = await getActiveProfileSlot();
      await prefs.setString(_pKey(_keyOpenedChests, slot), jsonEncode(opened));
    }
  }

  static Future<int> getStars() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey(_keyStars, slot)) ?? 20;
  }

  static Future<void> saveStars(int stars) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setInt(_pKey(_keyStars, slot), stars);
  }

  static Future<List<String>> getUnlockedStickers() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final jsonStr = prefs.getString(_pKey(_keyStickers, slot));
    if (jsonStr == null) return ['stk_apel'];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return ['stk_apel'];
    }
  }

  static Future<void> saveUnlockedStickers(List<String> stickers) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(_pKey(_keyStickers, slot), jsonEncode(stickers));
  }

  // --- HADIAH HARIAN & RODA KEBERUNTUNGAN ---
  static String _getTodayDateString() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  static Future<bool> canClaimDailyReward() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final lastDate = prefs.getString(_pKey(_keyLastDailySpinDate, slot));
    if (lastDate == null) return true;
    return lastDate != _getTodayDateString();
  }

  static Future<int> getDailyStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey(_keyDailyStreak, slot)) ?? 1;
  }

  static Future<String?> getLastDailySpinDate() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getString(_pKey(_keyLastDailySpinDate, slot));
  }

  static Future<Map<String, dynamic>> claimDailyReward({
    required int rewardStars,
    String? rewardSticker,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final todayStr = _getTodayDateString();
    final lastDate = prefs.getString(_pKey(_keyLastDailySpinDate, slot));

    int currentStreak = prefs.getInt(_pKey(_keyDailyStreak, slot)) ?? 1;
    if (lastDate != null) {
      try {
        final lastDt = DateTime.parse(lastDate);
        final todayDt = DateTime.parse(todayStr);
        final diffDays = todayDt.difference(lastDt).inDays;
        if (diffDays == 1) {
          // Consecutive streak (1 day difference)
          currentStreak = (currentStreak % 7) + 1;
        } else if (diffDays > 1) {
          // Streak broken (missed day)
          currentStreak = 1;
        }
      } catch (_) {
        currentStreak = 1;
      }
    }

    await prefs.setString(_pKey(_keyLastDailySpinDate, slot), todayStr);
    await prefs.setInt(_pKey(_keyDailyStreak, slot), currentStreak);

    // Add stars
    final currentStars = await getStars();
    final newStars = currentStars + rewardStars;
    await saveStars(newStars);

    // Unlock sticker if awarded and not yet owned
    final unlockedStickers = await getUnlockedStickers();
    if (rewardSticker != null && !unlockedStickers.contains(rewardSticker)) {
      unlockedStickers.add(rewardSticker);
      await saveUnlockedStickers(unlockedStickers);
    }

    return {
      'newStars': newStars,
      'streak': currentStreak,
      'unlockedStickers': unlockedStickers,
    };
  }

  static Future<List<PlacedSticker>> getPlacedStickers() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final jsonStr = prefs.getString(_pKey(_keyPlacedStickers, slot));
    if (jsonStr == null) {
      // Default initial sticker on the canvas
      return [
        PlacedSticker(
          uniqueId: 'init_1',
          stickerId: 'stk_apel',
          x: 0.35,
          y: 0.45,
          scale: 1.0,
        ),
      ];
    }
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((e) => PlacedSticker.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> savePlacedStickers(List<PlacedSticker> stickers) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final jsonList = stickers.map((e) => e.toJson()).toList();
    await prefs.setString(_pKey(_keyPlacedStickers, slot), jsonEncode(jsonList));
  }

  static Future<String> getPlaygroundTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getString(_pKey(_keyPlaygroundTheme, slot)) ?? 'garden';
  }

  static Future<void> savePlaygroundTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(_pKey(_keyPlaygroundTheme, slot), theme);
  }

  static Future<int> getScreenTimeLimit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyScreenTimeLimit) ?? 0; // 0 = off / unlimited
  }

  static Future<void> saveScreenTimeLimit(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyScreenTimeLimit, minutes);
  }

  static Future<int> getTodayPlayTimeSeconds() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_keyPlayTimeDate);
    if (savedDate != today) {
      await prefs.setString(_keyPlayTimeDate, today);
      await prefs.setInt(_keyPlayTimeSeconds, 0);
      return 0;
    }
    return prefs.getInt(_keyPlayTimeSeconds) ?? 0;
  }

  static Future<void> addPlayTimeSeconds(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_keyPlayTimeDate);
    int current = 0;
    if (savedDate == today) {
      current = prefs.getInt(_keyPlayTimeSeconds) ?? 0;
    }
    await prefs.setString(_keyPlayTimeDate, today);
    await prefs.setInt(_keyPlayTimeSeconds, current + seconds);
    if (seconds >= 60) {
      await recordDailyActivity(addMinutes: seconds ~/ 60);
    }
  }

  static Future<void> resetTodayPlayTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyPlayTimeSeconds, 0);
  }

  // --- JEJAK HURUF (TRACING) ---
  static Future<int> getTracingIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey(_keyTracingIndex, slot)) ?? 0;
  }

  static Future<void> saveTracingIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setInt(_pKey(_keyTracingIndex, slot), index);
  }

  static Future<List<String>> getCompletedLetters() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final jsonStr = prefs.getString(_pKey(_keyCompletedLetters, slot));
    if (jsonStr == null) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveCompletedLetters(List<String> letters) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(_pKey(_keyCompletedLetters, slot), jsonEncode(letters));
  }

  // --- KERETA SUKU KATA (TRAIN) ---
  static Future<int> getTrainIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey(_keyTrainIndex, slot)) ?? 0;
  }

  static Future<void> saveTrainIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setInt(_pKey(_keyTrainIndex, slot), index);
  }

  // --- BALON KATA AJAIB (BALLOON) ---
  static Future<int> getBalloonIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey(_keyBalloonIndex, slot)) ?? 0;
  }

  static Future<void> saveBalloonIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setInt(_pKey(_keyBalloonIndex, slot), index);
  }

  // --- KUIS SENTUH PINTAR (QUIZ) ---
  static Future<int> getQuizIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey(_keyQuizIndex, slot)) ?? 0;
  }

  static Future<void> saveQuizIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setInt(_pKey(_keyQuizIndex, slot), index);
  }

  // --- BUKU CERITA AJAIB (STORYBOOK) ---
  static Future<List<String>> getCompletedStories() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final jsonStr = prefs.getString(_pKey(_keyCompletedStories, slot));
    if (jsonStr == null) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveCompletedStories(List<String> stories) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(_pKey(_keyCompletedStories, slot), jsonEncode(stories));
  }

  // --- MULTI-LEVEL SYSTEM & TROPHIES ---
  static const String _keyTrophies = 'taman_kata_trophies';

  static Future<int> getGameLevel(String gameKey) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey('taman_kata_${gameKey}_current_level', slot)) ?? 1;
  }

  static Future<void> saveGameLevel(String gameKey, int level) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setInt(_pKey('taman_kata_${gameKey}_current_level', slot), level);
  }

  static Future<int> getUnlockedGameLevel(String gameKey) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey('taman_kata_${gameKey}_unlocked_level', slot)) ?? 1;
  }

  static Future<void> saveUnlockedGameLevel(String gameKey, int level) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final key = _pKey('taman_kata_${gameKey}_unlocked_level', slot);
    final currentUnlocked = prefs.getInt(key) ?? 1;
    if (level > currentUnlocked) {
      await prefs.setInt(key, level);
    }
  }

  static Future<int> getGameLevelIndex(String gameKey, int level) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey('taman_kata_${gameKey}_l${level}_index', slot)) ?? 0;
  }

  static Future<void> saveGameLevelIndex(String gameKey, int level, int index) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setInt(_pKey('taman_kata_${gameKey}_l${level}_index', slot), index);
  }

  static Future<List<String>> getTrophies() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final jsonStr = prefs.getString(_pKey(_keyTrophies, slot));
    if (jsonStr == null) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> addTrophy(String trophyId) async {
    final trophies = await getTrophies();
    if (!trophies.contains(trophyId)) {
      trophies.add(trophyId);
      final prefs = await SharedPreferences.getInstance();
      final slot = await getActiveProfileSlot();
      await prefs.setString(_pKey(_keyTrophies, slot), jsonEncode(trophies));
    }
  }

  static Future<void> unlockTrophy(String trophyId) => addTrophy(trophyId);

  // --- TANTANGAN KILAT KATA 60 DETIK (SPEED RUSH) ---
  static Future<int> getSpeedRushHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey(_keySpeedRushHighScore, slot)) ?? 0;
  }

  static Future<bool> saveSpeedRushHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final key = _pKey(_keySpeedRushHighScore, slot);
    final current = prefs.getInt(key) ?? 0;
    if (score > current) {
      await prefs.setInt(key, score);
      return true; // new high score
    }
    return false;
  }

  static Future<int> getSpeedRushBestCombo() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    return prefs.getInt(_pKey(_keySpeedRushBestCombo, slot)) ?? 0;
  }

  static Future<void> saveSpeedRushBestCombo(int combo) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final key = _pKey(_keySpeedRushBestCombo, slot);
    final current = prefs.getInt(key) ?? 0;
    if (combo > current) {
      await prefs.setInt(key, combo);
    }
  }

  // --- KAMUS BERGAMBAR & SUARA MIKO ---
  static Future<List<String>> getLearnedWords() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final jsonStr = prefs.getString(_pKey(_keyLearnedWords, slot));
    if (jsonStr == null) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((e) => e.toString().toLowerCase()).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<bool> markWordLearned(String word) async {
    final words = await getLearnedWords();
    final normalized = word.trim().toLowerCase();
    if (!words.contains(normalized)) {
      words.add(normalized);
      final prefs = await SharedPreferences.getInstance();
      final slot = await getActiveProfileSlot();
      await prefs.setString(_pKey(_keyLearnedWords, slot), jsonEncode(words));
      return true; // newly learned
    }
    return false; // already learned
  }

  // --- DIAGNOSTIK & ADAPTIVE REVIEW (KATA YANG PERLU DILATIH) ---
  static Future<List<Map<String, dynamic>>> getNeedsPracticeWords() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final raw = prefs.getString(_pKey(_keyNeedsPracticeWords, slot));
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
      parsed.sort((a, b) => ((b['missCount'] as num?)?.toInt() ?? 1)
          .compareTo((a['missCount'] as num?)?.toInt() ?? 1));
      return parsed;
    } catch (_) {
      return [];
    }
  }

  static Future<void> recordMistake({
    required String word,
    required String illustrationKey,
    required String source,
  }) async {
    final cleanWord = word.trim().toUpperCase();
    if (cleanWord.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final list = await getNeedsPracticeWords();
    final idx = list.indexWhere((m) => (m['word'] as String?)?.toUpperCase() == cleanWord);

    if (idx >= 0) {
      final currentMiss = (list[idx]['missCount'] as num?)?.toInt() ?? 1;
      list[idx]['missCount'] = currentMiss + 1;
      list[idx]['source'] = source;
      list[idx]['lastMissedAt'] = DateTime.now().toIso8601String();
    } else {
      list.add({
        'word': cleanWord,
        'illustrationKey': illustrationKey.trim().toLowerCase(),
        'source': source,
        'missCount': 1,
        'lastMissedAt': DateTime.now().toIso8601String(),
      });
    }
    await prefs.setString(_pKey(_keyNeedsPracticeWords, slot), jsonEncode(list));
  }

  static Future<void> markNeedsPracticeWordResolved(String word) async {
    final cleanWord = word.trim().toUpperCase();
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final list = await getNeedsPracticeWords();
    list.removeWhere((m) => (m['word'] as String?)?.toUpperCase() == cleanWord);
    await prefs.setString(_pKey(_keyNeedsPracticeWords, slot), jsonEncode(list));
  }

  static Future<void> clearAllNeedsPracticeWords() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setString(_pKey(_keyNeedsPracticeWords, slot), jsonEncode([]));
  }

  // --- RESET OPSI 1: ULANGI DARI TINGKAT 1 (TROFI & BINTANG AMAN) ---
  static Future<void> resetToLevelOneKeepTrophies() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setInt(_pKey(_keyTracingIndex, slot), 0);
    await prefs.setInt(_pKey(_keyTrainIndex, slot), 0);
    await prefs.setInt(_pKey(_keyBalloonIndex, slot), 0);
    await prefs.setInt(_pKey(_keyQuizIndex, slot), 0);

    for (final game in ['train', 'balloon', 'quiz', 'tracing', 'maze', 'counting', 'logic']) {
      await prefs.setInt(_pKey('taman_kata_${game}_current_level', slot), 1);
      await prefs.setInt(_pKey('taman_kata_${game}_l1_index', slot), 0);
      await prefs.setInt(_pKey('taman_kata_${game}_l2_index', slot), 0);
      await prefs.setInt(_pKey('taman_kata_${game}_l3_index', slot), 0);
    }
  }

  // --- RESET OPSI 2: RESET TOTAL DATA BELAJAR ---
  static Future<void> resetAllDataFactory() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await resetAllLearningProgress();
    await prefs.setString(_pKey(_keyTrophies, slot), jsonEncode([]));
    await prefs.setInt(_pKey(_keyStars, slot), 20);
    await prefs.setString(_pKey(_keyStickers, slot), jsonEncode(['stk_apel']));
    await prefs.setString(_pKey(_keyLearnedWords, slot), jsonEncode([]));
  }

  // --- RESET SEMUA PROGRES BELAJAR ---
  static Future<void> resetAllLearningProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    await prefs.setInt(_pKey(_keyTracingIndex, slot), 0);
    await prefs.setString(_pKey(_keyCompletedLetters, slot), jsonEncode([]));
    await prefs.setInt(_pKey(_keyTrainIndex, slot), 0);
    await prefs.setInt(_pKey(_keyBalloonIndex, slot), 0);
    await prefs.setInt(_pKey(_keyQuizIndex, slot), 0);
    await prefs.setString(_pKey(_keyCompletedStories, slot), jsonEncode([]));
    await prefs.setString(_pKey(_keyOpenedChests, slot), jsonEncode([]));
    await prefs.setString(_pKey(_keyLastVisitedIsland, slot), 'tracing');
    await prefs.setString(_pKey(_keyLearnedWords, slot), jsonEncode([]));
    await prefs.setString(_pKey(_keyNeedsPracticeWords, slot), jsonEncode([]));
    await prefs.setString(_pKey(_keyCompletedColorings, slot), jsonEncode([]));
    await prefs.setString(_pKey(_keyWeeklyActivity, slot), jsonEncode({}));

    for (final game in ['train', 'balloon', 'quiz', 'tracing', 'maze', 'counting', 'logic']) {
      await prefs.setInt(_pKey('taman_kata_${game}_current_level', slot), 1);
      await prefs.setInt(_pKey('taman_kata_${game}_unlocked_level', slot), 1);
      await prefs.setInt(_pKey('taman_kata_${game}_l1_index', slot), 0);
      await prefs.setInt(_pKey('taman_kata_${game}_l2_index', slot), 0);
      await prefs.setInt(_pKey('taman_kata_${game}_l3_index', slot), 0);
    }
  }

  // --- MISI HARIAN & RUNTUTAN BELAJAR (DAILY MISSIONS & 7-DAY STREAK) ---
  static DateTime _parseDateOnly(String str) {
    final parts = str.split('-');
    if (parts.length >= 3) {
      return DateTime(
        int.tryParse(parts[0]) ?? 2026,
        int.tryParse(parts[1]) ?? 1,
        int.tryParse(parts[2]) ?? 1,
      );
    }
    return DateTime.now();
  }

  static Future<DailyMissionsState> getDailyMissionsState() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final todayStr = _getTodayDateString();
    final storedDate = prefs.getString(_pKey(_keyDailyMissionsDate, slot));
    final rawJson = prefs.getString(_pKey(_keyDailyMissions, slot));
    final allClaimedDate = prefs.getString(_pKey(_keyAllMissionsBonusClaimed, slot));
    int currentStreak = prefs.getInt(_pKey(_keyDailyStreak, slot)) ?? 1;

    if (storedDate == todayStr && rawJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(rawJson);
        final missions = decoded
            .map((m) => DailyMissionItem.fromJson(m as Map<String, dynamic>))
            .toList();
        return DailyMissionsState(
          date: todayStr,
          missions: missions,
          allClaimed: allClaimedDate == todayStr,
          streakDays: currentStreak.clamp(1, 7),
        );
      } catch (_) {}
    }

    // New day or first time initialization:
    if (storedDate != null) {
      try {
        final lastDt = _parseDateOnly(storedDate);
        final todayDt = _parseDateOnly(todayStr);
        final diffDays = todayDt.difference(lastDt).inDays;
        if (diffDays == 1) {
          currentStreak = (currentStreak % 7) + 1;
        } else if (diffDays > 1) {
          currentStreak = 1;
        }
      } catch (_) {
        currentStreak = 1;
      }
    }

    await prefs.setInt(_pKey(_keyDailyStreak, slot), currentStreak);
    final newMissions = DailyMissionPool.generateMissionsForDate(DateTime.now());
    final encoded = jsonEncode(newMissions.map((m) => m.toJson()).toList());
    await prefs.setString(_pKey(_keyDailyMissions, slot), encoded);
    await prefs.setString(_pKey(_keyDailyMissionsDate, slot), todayStr);

    return DailyMissionsState(
      date: todayStr,
      missions: newMissions,
      allClaimed: false,
      streakDays: currentStreak.clamp(1, 7),
    );
  }

  static Future<bool> updateDailyMissionProgress(String actionType, [int amount = 1]) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final state = await getDailyMissionsState();
    bool anyChanged = false;
    bool justCompleted = false;

    for (final mission in state.missions) {
      if (mission.actionType == actionType && !mission.isCompleted) {
        mission.currentCount = (mission.currentCount + amount).clamp(0, mission.targetCount);
        anyChanged = true;
        if (mission.isCompleted) {
          justCompleted = true;
        }
      }
    }

    if (anyChanged) {
      final encoded = jsonEncode(state.missions.map((m) => m.toJson()).toList());
      await prefs.setString(_pKey(_keyDailyMissions, slot), encoded);
    }

    return justCompleted;
  }

  static Future<int> claimDailyMission(String missionId) async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final state = await getDailyMissionsState();

    for (final mission in state.missions) {
      if (mission.id == missionId && mission.isCompleted && !mission.isClaimed) {
        mission.isClaimed = true;
        final encoded = jsonEncode(state.missions.map((m) => m.toJson()).toList());
        await prefs.setString(_pKey(_keyDailyMissions, slot), encoded);

        // Award stars
        final currentStars = await getStars();
        await saveStars(currentStars + mission.starReward);
        return mission.starReward;
      }
    }
    return 0;
  }

  static Future<int> claimAllDailyMissionsBonus() async {
    final prefs = await SharedPreferences.getInstance();
    final slot = await getActiveProfileSlot();
    final todayStr = _getTodayDateString();
    final allClaimedDate = prefs.getString(_pKey(_keyAllMissionsBonusClaimed, slot));
    if (allClaimedDate == todayStr) return 0;

    final state = await getDailyMissionsState();
    if (!state.allCompleted) return 0;

    await prefs.setString(_pKey(_keyAllMissionsBonusClaimed, slot), todayStr);

    int bonusStars = 5;
    final trophies = await getTrophies();

    if (!trophies.contains('daily_mission_master')) {
      await addTrophy('daily_mission_master');
    }

    if (state.streakDays >= 3 && !trophies.contains('streak_3_star')) {
      await addTrophy('streak_3_star');
    }

    if (state.streakDays >= 7) {
      bonusStars += 15; // +15 extra stars for golden chest day 7!
      if (!trophies.contains('streak_7_champion')) {
        await addTrophy('streak_7_champion');
      }
    }

    final currentStars = await getStars();
    await saveStars(currentStars + bonusStars);
    return bonusStars;
  }
}

