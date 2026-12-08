import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_models.dart';
import '../widgets/vector_illustrations.dart';
import '../widgets/victory_dialog.dart';
import '../widgets/level_milestone_dialog.dart';
import '../widgets/island_mastery_dialog.dart';
import '../widgets/level_selector_ribbon.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../widgets/voice_record_dialog.dart';

class TrainScreen extends StatefulWidget {
  final Function(int starsAdded) onVictory;
  final VoidCallback onBack;

  const TrainScreen({
    super.key,
    required this.onVictory,
    required this.onBack,
  });

  @override
  State<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends State<TrainScreen>
    with SingleTickerProviderStateMixin {
  int _currentLevel = 1;
  int _unlockedLevel = 1;
  int _currentIndex = 0;
  bool _isSentenceMode = false; // Mode Suku Kata vs Mode Susun Kalimat S-P-O
  List<TrainWordData> _trainWords = GameRepository.getTrainWords(1);
  bool _showWordHint = false;
  final List<String> _filledSlots = [];
  final List<String> _hiddenChoices = [];
  final AudioService _audio = AudioService();

  late AnimationController _trainAnimController;
  late Animation<double> _trainSlideAnimation;

  TrainWordData get _current =>
      _currentIndex < _trainWords.length ? _trainWords[_currentIndex] : _trainWords[0];

  @override
  void initState() {
    super.initState();
    _trainAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _trainSlideAnimation = Tween<double>(begin: 0, end: 800).animate(
      CurvedAnimation(parent: _trainAnimController, curve: Curves.easeInOut),
    );

    _loadLevelData();
  }

  List<TrainWordData> _mergeWithCustomWords(List<TrainWordData> base, List<Map<String, dynamic>> customRaw) {
    if (customRaw.isEmpty) return base;
    const fillerPool = ['MA', 'KU', 'BO', 'LA', 'SA', 'PI', 'RO', 'TI'];
    final customTrain = customRaw.map((m) {
      final word = (m['word'] as String? ?? 'KATA').toUpperCase();
      final syls = (m['syllables'] as List<dynamic>?)
              ?.map((e) => e.toString().toUpperCase())
              .toList() ??
          [word];
      final ill = (m['illustrationKey'] as String? ?? 'bintang').toLowerCase();
      final choices = List<String>.from(syls);
      for (final f in fillerPool) {
        if (choices.length >= 4) break;
        if (!choices.contains(f)) choices.add(f);
      }
      return TrainWordData(
        word: word,
        syllables: syls,
        illustrationKey: ill,
        choices: choices,
      );
    }).toList();
    return [...customTrain, ...base];
  }

  void _loadLevelData() async {
    final lvl = await StorageService.getGameLevel('train');
    final unl = await StorageService.getUnlockedGameLevel('train');
    final idx = await StorageService.getGameLevelIndex('train', lvl);
    final customRaw = await StorageService.getCustomWords();
    final words = _mergeWithCustomWords(GameRepository.getTrainWords(lvl), customRaw);

    if (mounted) {
      setState(() {
        _currentLevel = lvl;
        _unlockedLevel = unl;
        _trainWords = words;
        _currentIndex = (idx < words.length) ? idx : 0;
      });
      _startWord();
    }
  }

  void _switchLevel(int newLevel) async {
    final customRaw = await StorageService.getCustomWords();
    final words = _mergeWithCustomWords(
      GameRepository.getTrainWords(newLevel, isSentenceMode: false),
      customRaw,
    );
    final idx = await StorageService.getGameLevelIndex('train', newLevel);
    await StorageService.saveGameLevel('train', newLevel);

    setState(() {
      _isSentenceMode = false;
      _currentLevel = newLevel;
      _trainWords = words;
      _currentIndex = (idx < words.length) ? idx : 0;
    });

    _startWord();
    final titles = {1: 'Tunas Ajaib', 2: 'Petualang Kata', 3: 'Master Literasi'};
    _audio.speak('Tingkat $_currentLevel: ${titles[_currentLevel]}! Ayo susun kata ${_current.word}!');
  }

  void _toggleSentenceMode(bool enableSentence) async {
    if (_isSentenceMode == enableSentence) return;
    HapticFeedback.mediumImpact();
    _audio.playSfx('pop');
    final customRaw = enableSentence ? <Map<String, dynamic>>[] : await StorageService.getCustomWords();
    if (!mounted) return;
    setState(() {
      _isSentenceMode = enableSentence;
      _trainWords = _mergeWithCustomWords(
        GameRepository.getTrainWords(_currentLevel, isSentenceMode: enableSentence),
        customRaw,
      );
      _currentIndex = 0;
    });
    _startWord();
  }

  @override
  void dispose() {
    _trainAnimController.dispose();
    super.dispose();
  }

  void _startWord() {
    setState(() {
      _showWordHint = false;
      _filledSlots.clear();
      _hiddenChoices.clear();
      _trainAnimController.reset();
    });
    if (_isSentenceMode) {
      _audio.speak('Susun kalimat: ${_current.word}!');
    } else {
      _audio.speak('Susun kata ${_current.word}!');
    }
  }

  void _onSyllableTapped(String syl) {
    if (_filledSlots.length >= _current.syllables.length) return;

    HapticFeedback.lightImpact();
    final expected = _current.syllables[_filledSlots.length];
    if (_isSentenceMode && syl != expected) {
      setState(() => _showWordHint = true);
      _audio.speak('Coba pilih $expected.');
      StorageService.recordMistake(
        word: _current.word,
        illustrationKey: _current.illustrationKey,
        source: 'Kereta Kalimat',
      );
      return;
    }
    _audio.speak(syl);

    setState(() {
      _showWordHint = false;
      _filledSlots.add(syl);
      _hiddenChoices.add(syl);
    });

    if (_filledSlots.length == _current.syllables.length) {
      final formed = _isSentenceMode ? _filledSlots.join(' ') : _filledSlots.join('');
      if (formed == _current.word) {
        // Success
        HapticFeedback.mediumImpact();
        _audio.playSfx('tuut');
        StorageService.updateDailyMissionProgress('train', 1);
        Future.delayed(const Duration(milliseconds: 300), () {
          final syllablesSpelled = _current.syllables.join('... ');
          _audio.speak(
              '$syllablesSpelled... ${_current.word}! Tuut tuut, kereta meluncur!');
          _trainAnimController.forward();

          Future.delayed(const Duration(milliseconds: 1400), () async {
            if (!mounted) return;

            final hasMoreInLevel = _currentIndex + 1 < _trainWords.length;

            if (hasMoreInLevel) {
              // Regular word/sentence victory
              final rewardStars = _isSentenceMode ? 4 : 3;
              widget.onVictory(rewardStars);
              final solvedWord = _current.word;
              if (_isSentenceMode) {
                await StorageService.addTrophy('train_sentence_master');
              }

              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => VictoryDialog(
                  rewardStars: rewardStars,
                  title: _isSentenceMode
                      ? '🌉 Kalimat "$solvedWord"!'
                      : 'Hebat! Kata "$solvedWord"!',
                  subtitle: _isSentenceMode
                      ? 'Kereta kalimat meluncur membawa cerita: "$solvedWord"!\nKamu dapat +$rewardStars Bintang Juara!'
                      : 'Kereta meluncur membawa kata $solvedWord!',
                  onNext: () {
                    setState(() {
                      _currentIndex++;
                    });
                    if (!_isSentenceMode) {
                      StorageService.saveGameLevelIndex(
                          'train', _currentLevel, _currentIndex);
                    }
                    _startWord();
                  },
                ),
              );
            } else if (_isSentenceMode) {
              // Completed all 10 sentences!
              const rewardStars = 20;
              widget.onVictory(rewardStars);
              await StorageService.addTrophy('train_sentence_master');
              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => VictoryDialog(
                  rewardStars: rewardStars,
                  title: '👑 Master Jembatan Kalimat!',
                  subtitle:
                      'Luar biasa! Kamu berhasil menyusun seluruh 10 gerbong kalimat cerita (Subjek + Predikat + Objek)!\nBonus +$rewardStars Bintang Juara!',
                  onNext: () {
                    setState(() {
                      _currentIndex = 0;
                    });
                    _startWord();
                  },
                ),
              );
            } else if (_currentLevel >= 3) {
              // ISLAND CONQUERED! FULL MASTERY CELEBRATION!
              widget.onVictory(30);
              await StorageService.addTrophy('train_l3');
              await StorageService.addTrophy('train_master');
              await StorageService.saveGameLevelIndex('train', _currentLevel, 0);

              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => IslandMasteryDialog(
                  islandTitle: 'Pelabuhan Kereta Kata',
                  islandRoute: 'train',
                  bonusStars: 30,
                  onReplay: () {
                    setState(() {
                      _currentIndex = 0;
                    });
                    _startWord();
                  },
                  onBackToMap: widget.onBack,
                ),
              );
            } else {
              // LEVEL GRADUATION / MILESTONE CEREMONY!
              widget.onVictory(15);
              final nextLvl = _currentLevel + 1;
              if (nextLvl <= 3) {
                await StorageService.saveUnlockedGameLevel('train', nextLvl);
                if (nextLvl > _unlockedLevel) {
                  setState(() {
                    _unlockedLevel = nextLvl;
                  });
                }
              }
              await StorageService.addTrophy('train_l$_currentLevel');
              await StorageService.saveGameLevelIndex(
                  'train', _currentLevel, 0);

              if (!mounted) return;
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => LevelMilestoneDialog(
                  gameTitle: 'Kereta Suku Kata',
                  completedLevel: _currentLevel,
                  onNextLevel: () {
                    _switchLevel(_currentLevel + 1);
                  },
                  onReplay: () {
                    setState(() {
                      _currentIndex = 0;
                    });
                    _startWord();
                  },
                  onBackToMap: widget.onBack,
                ),
              );
            }
          });
        });
      } else {
        // Wrong
        StorageService.recordMistake(
          word: _current.word,
          illustrationKey: _current.illustrationKey,
          source: 'Kereta Suku Kata',
        );
        Future.delayed(const Duration(milliseconds: 800), () {
          _audio.speak('Ayo coba susun lagi ya!');
          _startWord();
        });
      }
    }
  }

  Widget _buildTargetBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF86EFAC), width: 3),
        boxShadow: const [
          BoxShadow(color: Color(0xFF4ADE80), offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ObjectIllustrationWidget(
            illustrationKey: _current.illustrationKey,
            size: 42,
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              _current.word,
              style: GoogleFonts.nunito(
                fontSize: _isSentenceMode ? 18 : 22,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF166534),
                letterSpacing: _isSentenceMode ? 0.5 : 2,
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _audio.speak('Susun kata ${_current.word}!');
            },
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(
                color: Color(0xFFFDE047),
                shape: BoxShape.circle,
              ),
              child: const VectorIconWidget(
                  icon: 'speaker',
                  size: 16,
                  color: Color(0xFF854D0E)),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => VoiceRecordDialog(
                  recordingKey: 'train_${_current.word}',
                  wordOrLetter: _current.word,
                  displayLabel: 'Kata ${_current.word}',
                  category: 'Suku Kata',
                  illustrationKey: _current.illustrationKey,
                  phoneticTip: 'Susun kata ${_current.word}!',
                  onBonusStars: (b) => widget.onVictory(b),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFD8B4FE), width: 1.5),
              ),
              child: const Text('🎙️', style: TextStyle(fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrainAssembly() {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // Railroad Track Line
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Container(
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFF78350F),
              border: Border(top: BorderSide(color: Color(0xFF451A03), width: 3)),
            ),
          ),
        ),

        // Animated Train
        AnimatedBuilder(
          animation: _trainSlideAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_trainSlideAnimation.value, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Locomotive
                  Container(
                    width: 100,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(28),
                        bottomLeft: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                      border: Border.all(color: const Color(0xFFB91C1C), width: 3),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Smokestack
                        Positioned(
                          top: -12,
                          left: 18,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        // Animated Smoke Puffs
                        if (_trainAnimController.value > 0.02) ...[
                          Positioned(
                            top: -24 - (20 * _trainAnimController.value),
                            left: 20 - (8 * _trainAnimController.value),
                            child: Opacity(
                              opacity: (1.0 - _trainAnimController.value).clamp(0.0, 1.0),
                              child: Container(
                                width: 14 + (10 * _trainAnimController.value),
                                height: 14 + (10 * _trainAnimController.value),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(220),
                                  shape: BoxShape.circle,
                                  boxShadow: const [
                                    BoxShadow(color: Color(0x20000000), blurRadius: 4),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: -38 - (32 * _trainAnimController.value),
                            left: 14 - (16 * _trainAnimController.value),
                            child: Opacity(
                              opacity: (0.85 - _trainAnimController.value).clamp(0.0, 1.0),
                              child: Container(
                                width: 20 + (16 * _trainAnimController.value),
                                height: 20 + (16 * _trainAnimController.value),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(190),
                                  shape: BoxShape.circle,
                                  boxShadow: const [
                                    BoxShadow(color: Color(0x20000000), blurRadius: 4),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                        Center(
                          child: Container(
                            width: 22,
                            height: 16,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF08A),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFFB91C1C), width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Wagon Slots
                  Row(
                    children: List.generate(_current.syllables.length, (idx) {
                      final isFilled = idx < _filledSlots.length;
                      final showHint = _showWordHint && idx == _filledSlots.length;
                      final sylText = isFilled ? _filledSlots[idx] : (showHint ? 'Pilih ${_current.syllables[idx]}' : '?');
                      final roleLabels = ['Subjek', 'Predikat', 'Objek'];
                      final roleLabel = (_isSentenceMode && idx < roleLabels.length)
                          ? roleLabels[idx]
                          : null;

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _isSentenceMode ? 128 : 80,
                        height: _isSentenceMode ? 92 : 74,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          gradient: isFilled
                              ? const LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF0284C7)])
                              : null,
                          color: isFilled ? null : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isFilled ? const Color(0xFF0369A1) : const Color(0xFF94A3B8),
                            width: 3,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x15000000), offset: Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (roleLabel != null)
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  roleLabel,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                    color: isFilled
                                        ? const Color(0xFF082F49)
                                        : const Color(0xFF334155),
                                  ),
                                ),
                              ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                sylText,
                                style: GoogleFonts.nunito(
                                  fontSize: _isSentenceMode ? 24 : 22,
                                  fontWeight: FontWeight.w900,
                                  color: isFilled ? Colors.white : const Color(0xFF0284C7),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSyllableChoiceButton(String syl) {
    final isHidden = _hiddenChoices.contains(syl);

    return Visibility(
      visible: !isHidden,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
        child: GestureDetector(
          onTap: () => _onSyllableTapped(syl),
          child: Container(
            width: _isSentenceMode ? 115 : 82,
            height: 62,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFDE047), Color(0xFFFACC15)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFEAB308), width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0xFFCA8A04), offset: Offset(0, 5)),
              ],
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  syl,
                  style: GoogleFonts.nunito(
                    fontSize: _isSentenceMode ? 24 : 22,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF713F12),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrainModePill() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(240),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBAE6FD), width: 1.8),
        boxShadow: const [
          BoxShadow(color: Color(0x10000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _toggleSentenceMode(false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: !_isSentenceMode ? const Color(0xFF0284C7) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🚂', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 4),
                  Text(
                    'Suku Kata',
                    style: GoogleFonts.fredoka(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: !_isSentenceMode ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => _toggleSentenceMode(true),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _isSentenceMode ? const Color(0xFFEA580C) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🌉', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 4),
                  Text(
                    'Kalimat S-P-O',
                    style: GoogleFonts.fredoka(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: _isSentenceMode ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    if (isPortrait) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_isSentenceMode) ...[
                    LevelSelectorRibbon(
                      currentLevel: _currentLevel,
                      unlockedLevel: _unlockedLevel,
                      onSelectLevel: _switchLevel,
                    ),
                    const SizedBox(width: 6),
                  ],
                  _buildTrainModePill(),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _buildTargetBanner(),
            const SizedBox(height: 12),

            // Train on track (scaled to phone width)
            SizedBox(
              height: 140,
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: _isSentenceMode ? 516 : 500,
                  height: 135,
                  child: _buildTrainAssembly(),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Instruction prompt
            Text(
              _isSentenceMode
                  ? 'Pilih kartu kata untuk merangkai kalimat (Subjek + Predikat + Objek):'
                  : 'Pilih gerbong suku kata untuk melengkapi kereta:',
              style: GoogleFonts.fredoka(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            // Syllable choices in Wrap (comfortable touch targets for mobile)
            Expanded(
              child: Align(
                alignment: _isSentenceMode && MediaQuery.sizeOf(context).shortestSide >= 600
                    ? Alignment.topCenter
                    : Alignment.center,
                child: SingleChildScrollView(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: _current.choices
                        .map((syl) => _buildSyllableChoiceButton(syl))
                        .toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // Top Control Bar: Level Selector Ribbon + Mode Switcher + Target Object Banner
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 5,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!_isSentenceMode) ...[
                        LevelSelectorRibbon(
                          currentLevel: _currentLevel,
                          unlockedLevel: _unlockedLevel,
                          onSelectLevel: _switchLevel,
                        ),
                        const SizedBox(width: 8),
                      ],
                      _buildTrainModePill(),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 5,
                child: _buildTargetBanner(),
              ),
            ],
          ),

          // Main Responsive Game Area (Track + Choices) for Landscape
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 700,
                  height: 230,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Train Track & Train Assembly
                      SizedBox(
                        height: 135,
                        child: _buildTrainAssembly(),
                      ),

                      // Syllable Choices Palette
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: _current.choices
                              .map((syl) => _buildSyllableChoiceButton(syl))
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
