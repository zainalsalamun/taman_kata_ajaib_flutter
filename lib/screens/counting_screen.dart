import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_models.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../widgets/vector_illustrations.dart';
import '../widgets/victory_dialog.dart';
import '../widgets/level_selector_ribbon.dart';
import '../widgets/level_milestone_dialog.dart';
import '../widgets/island_mastery_dialog.dart';

class CountingScreen extends StatefulWidget {
  final Function(int stars) onVictory;
  final VoidCallback onBack;

  const CountingScreen({
    super.key,
    required this.onVictory,
    required this.onBack,
  });

  @override
  State<CountingScreen> createState() => _CountingScreenState();
}

class _CountingScreenState extends State<CountingScreen>
    with SingleTickerProviderStateMixin {
  final AudioService _audio = AudioService();

  int _currentLevel = 1;
  int _unlockedLevel = 1;
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isSolved = false;
  int? _wrongChoice;
  int? _selectedCorrectChoice;

  // Map of item index -> assigned count order (1..N) when tapped by the child
  final Map<int, int> _tappedOrder = {};
  late AnimationController _shakeController;

  List<CountingQuestionData> get _currentQuestions =>
      GameRepository.getCountingQuestions(_currentLevel);

  CountingQuestionData get _currentQuestion =>
      _currentQuestions[_currentIndex.clamp(0, _currentQuestions.length - 1)];

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _loadProgress();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _loadProgress() async {
    final curLvl = await StorageService.getGameLevel('counting');
    final unlLvl = await StorageService.getUnlockedGameLevel('counting');
    final idx = await StorageService.getGameLevelIndex('counting', curLvl);
    if (!mounted) return;
    final list = GameRepository.getCountingQuestions(curLvl);
    setState(() {
      _currentLevel = curLvl;
      _unlockedLevel = unlLvl;
      _currentIndex = idx >= list.length ? 0 : idx;
      _isLoading = false;
    });
    _speakCurrentPrompt();
  }

  void _selectLevel(int level) async {
    final idx = await StorageService.getGameLevelIndex('counting', level);
    await StorageService.saveGameLevel('counting', level);
    if (!mounted) return;
    final list = GameRepository.getCountingQuestions(level);
    setState(() {
      _currentLevel = level;
      _currentIndex = idx >= list.length ? 0 : idx;
      _isSolved = false;
      _wrongChoice = null;
      _selectedCorrectChoice = null;
      _tappedOrder.clear();
    });
    _audio.playSfx('pop');
    _speakCurrentPrompt();
  }

  void _speakCurrentPrompt() {
    Future.delayed(const Duration(milliseconds: 280), () {
      if (mounted) {
        _audio.speak(_currentQuestion.prompt);
      }
    });
  }

  void _onTapVisualObject(int objectIndex, {bool isTakenAway = false}) {
    if (_isSolved) return;
    if (isTakenAway) {
      HapticFeedback.lightImpact();
      _audio.playSfx('boing');
      _audio.speak(
          'Yang bertanda silang sudah diambil. Ayo hitung yang masih tersisa!');
      return;
    }

    HapticFeedback.selectionClick();
    _audio.playSfx('pop');

    if (_tappedOrder.containsKey(objectIndex)) {
      final existingNum = _tappedOrder[objectIndex]!;
      _audio.speak(GameRepository.numberToIndonesianWord(existingNum));
      return;
    }

    final nextNum = _tappedOrder.length + 1;
    setState(() {
      _tappedOrder[objectIndex] = nextNum;
    });

    final word = GameRepository.numberToIndonesianWord(nextNum);
    if (nextNum == _currentQuestion.answer) {
      _audio.speak(
          '$word! Semuanya ada $word ${_currentQuestion.itemLabel}. Pilih angka $word di bawah!');
    } else {
      _audio.speak(word);
    }
  }

  void _resetTapCount() {
    HapticFeedback.selectionClick();
    _audio.playSfx('pop');
    setState(() {
      _tappedOrder.clear();
    });
  }

  void _onChoiceTapped(int value) async {
    if (_isSolved) return;

    if (value == _currentQuestion.answer) {
      HapticFeedback.heavyImpact();
      _audio.playSfx('star');
      setState(() {
        _isSolved = true;
        _selectedCorrectChoice = value;
        _wrongChoice = null;
      });

      final word = GameRepository.numberToIndonesianWord(value);
      _audio.speak('Benar sekali! Jawabannya $word ${_currentQuestion.itemLabel}!');

      await StorageService.updateDailyMissionProgress('counting', 1);

      Future.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        _handleQuestionComplete();
      });
    } else {
      HapticFeedback.vibrate();
      _audio.playSfx('boing');
      setState(() {
        _wrongChoice = value;
      });
      _shakeController.forward(from: 0);
      _audio.speak(
          'Belum tepat, ayo sentuh gambar satu per satu dan hitung lagi bersama Miko!');
    }
  }

  void _handleQuestionComplete() async {
    final isLastInLevel = _currentIndex + 1 >= _currentQuestions.length;

    if (isLastInLevel) {
      if (_currentLevel == 1) {
        await StorageService.addTrophy('counting_l1');
        await StorageService.saveUnlockedGameLevel('counting', 2);
        await StorageService.saveGameLevelIndex('counting', 1, 0);
        if (!mounted) return;
        setState(() {
          if (_unlockedLevel < 2) _unlockedLevel = 2;
        });
        widget.onVictory(15);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => LevelMilestoneDialog(
            gameTitle: 'Pulau Berhitung Ajaib',
            completedLevel: 1,
            onNextLevel: () {
              Navigator.of(context).pop();
              _selectLevel(2);
            },
            onReplay: () {
              Navigator.of(context).pop();
              _restartCurrentLevel();
            },
            onBackToMap: () {
              Navigator.of(context).pop();
              widget.onBack();
            },
          ),
        );
      } else if (_currentLevel == 2) {
        await StorageService.addTrophy('counting_l2');
        await StorageService.saveUnlockedGameLevel('counting', 3);
        await StorageService.saveGameLevelIndex('counting', 2, 0);
        if (!mounted) return;
        setState(() {
          if (_unlockedLevel < 3) _unlockedLevel = 3;
        });
        widget.onVictory(15);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => LevelMilestoneDialog(
            gameTitle: 'Pulau Berhitung Ajaib',
            completedLevel: 2,
            onNextLevel: () {
              Navigator.of(context).pop();
              _selectLevel(3);
            },
            onReplay: () {
              Navigator.of(context).pop();
              _restartCurrentLevel();
            },
            onBackToMap: () {
              Navigator.of(context).pop();
              widget.onBack();
            },
          ),
        );
      } else {
        // Level 3 Mastery!
        await StorageService.addTrophy('counting_l3');
        await StorageService.addTrophy('counting_master');
        await StorageService.saveGameLevelIndex('counting', 3, 0);
        if (!mounted) return;
        widget.onVictory(30);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => IslandMasteryDialog(
            islandTitle: 'Pulau Berhitung Ajaib',
            islandRoute: 'counting',
            bonusStars: 30,
            onBackToMap: () {
              Navigator.of(context).pop();
              widget.onBack();
            },
            onReplay: () {
              Navigator.of(context).pop();
              _restartCurrentLevel();
            },
          ),
        );
      }
      return;
    }

    // Standard single question victory
    const rewardStars = 3;
    widget.onVictory(rewardStars);
    final nextIdx = _currentIndex + 1;
    await StorageService.saveGameLevelIndex('counting', _currentLevel, nextIdx);
    if (!mounted) return;

    final q = _currentQuestion;
    String eqSummary;
    if (q.type == 'add') {
      eqSummary = '${q.firstCount} + ${q.secondCount} = ${q.answer}';
    } else if (q.type == 'subtract') {
      eqSummary = '${q.firstCount} − ${q.secondCount} = ${q.answer}';
    } else {
      eqSummary =
          '${q.answer} (${GameRepository.numberToIndonesianWord(q.answer)}) ${q.itemLabel}';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => VictoryDialog(
        rewardStars: rewardStars,
        title: 'Pintar Berhitung!',
        subtitle: '$eqSummary — Kamu dapat +$rewardStars Bintang!',
        onNext: () {
          Navigator.of(context).pop();
          setState(() {
            _currentIndex = nextIdx;
            _isSolved = false;
            _wrongChoice = null;
            _selectedCorrectChoice = null;
            _tappedOrder.clear();
          });
          _speakCurrentPrompt();
        },
      ),
    );
  }

  void _restartCurrentLevel() async {
    await StorageService.saveGameLevelIndex('counting', _currentLevel, 0);
    if (!mounted) return;
    setState(() {
      _currentIndex = 0;
      _isSolved = false;
      _wrongChoice = null;
      _selectedCorrectChoice = null;
      _tappedOrder.clear();
    });
    _speakCurrentPrompt();
  }

  String get _levelSubtitle {
    switch (_currentLevel) {
      case 2:
        return '➕ Penjumlahan Ceria';
      case 3:
        return '➖ Pengurangan Ceria';
      case 1:
      default:
        return '🔢 Hitung Objek 1–10';
    }
  }

  Color get _levelAccent {
    switch (_currentLevel) {
      case 2:
        return const Color(0xFF0284C7);
      case 3:
        return const Color(0xFFEA580C);
      case 1:
      default:
        return const Color(0xFF059669);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 600;
    final q = _currentQuestion;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFECFDF5),
            Color(0xFFD1FAE5),
            Color(0xFFFEF9C3),
          ],
        ),
      ),
      child: Column(
        children: [
          // 1. Top Control Bar
          Padding(
            padding: EdgeInsets.fromLTRB(
              isCompact ? 10 : 16,
              8,
              isCompact ? 10 : 16,
              4,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _audio.playSfx('pop');
                    widget.onBack();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 10 : 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFF6EE7B7),
                        width: 2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: Color(0xFF047857),
                        ),
                        if (!isCompact) ...[
                          const SizedBox(width: 4),
                          Text(
                            'Peta',
                            style: GoogleFonts.fredoka(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF047857),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Center(
                    child: LevelSelectorRibbon(
                      currentLevel: _currentLevel,
                      unlockedLevel: _unlockedLevel,
                      onSelectLevel: _selectLevel,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _levelAccent,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '${_currentIndex + 1}/${_currentQuestions.length}',
                    style: GoogleFonts.fredoka(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Prompt & Equation Banner
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 12 : 24,
              vertical: 4,
            ),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                _audio.speak(q.prompt);
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 12 : 18,
                  vertical: isCompact ? 9 : 11,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: _levelAccent.withValues(alpha: 0.45),
                    width: 2.2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _levelAccent.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.volume_up_rounded,
                        color: _levelAccent,
                        size: isCompact ? 20 : 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _levelSubtitle,
                            style: GoogleFonts.fredoka(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _levelAccent,
                            ),
                          ),
                          Text(
                            q.prompt,
                            style: GoogleFonts.fredoka(
                              fontSize: isCompact ? 14 : 16.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (q.type != 'count') ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF08A),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFEAB308),
                            width: 1.8,
                          ),
                        ),
                        child: Text(
                          q.type == 'add'
                              ? '${q.firstCount} + ${q.secondCount} = ?'
                              : '${q.firstCount} − ${q.secondCount} = ?',
                          style: GoogleFonts.fredoka(
                            fontSize: isCompact ? 14 : 17,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF854D0E),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // 3. Interactive Visual Counting Stage
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 12 : 24,
                  vertical: 8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildVisualStage(q, isCompact),
                    const SizedBox(height: 8),
                    // Interactive Tap-to-Count Helper Bar
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFCBD5E1),
                              ),
                            ),
                            child: Text(
                              _tappedOrder.isEmpty
                                  ? '👆 Sentuh gambar untuk menghitung bersuara!'
                                  : '✨ Terhitung: ${_tappedOrder.length} (${GameRepository.numberToIndonesianWord(_tappedOrder.length)})',
                              style: GoogleFonts.fredoka(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF334155),
                              ),
                            ),
                          ),
                          if (_tappedOrder.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: _resetTapCount,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFF59E0B),
                                  ),
                                ),
                                child: Text(
                                  '🔄 Ulang Hitung',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF92400E),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 4. Tactile Numeric Choice Buttons
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              isCompact ? 12 : 24,
              10,
              isCompact ? 12 : 24,
              isCompact ? 14 : 18,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 12,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pilih Angka Jawaban yang Benar:',
                  style: GoogleFonts.fredoka(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: isCompact ? 10 : 16,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: q.choices.map((choice) {
                    return _buildChoiceButton(choice, isCompact);
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualStage(CountingQuestionData q, bool isCompact) {
    if (q.type == 'add') {
      return _buildAdditionStage(q, isCompact);
    } else if (q.type == 'subtract') {
      return _buildSubtractionStage(q, isCompact);
    }
    return _buildCountingStage(q, isCompact);
  }

  Widget _buildCountingStage(CountingQuestionData q, bool isCompact) {
    final itemSize = q.firstCount > 7
        ? (isCompact ? 54.0 : 66.0)
        : (isCompact ? 64.0 : 78.0);

    return Container(
      constraints: const BoxConstraints(maxWidth: 680),
      padding: EdgeInsets.all(isCompact ? 14 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFF6EE7B7), width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Wrap(
        spacing: isCompact ? 10 : 14,
        runSpacing: isCompact ? 10 : 14,
        alignment: WrapAlignment.center,
        children: List.generate(q.firstCount, (idx) {
          return _buildTappableObjectCard(
            index: idx,
            illustrationKey: q.illustrationKey,
            size: itemSize,
          );
        }),
      ),
    );
  }

  Widget _buildAdditionStage(CountingQuestionData q, bool isCompact) {
    final total = q.firstCount + q.secondCount;
    final itemSize = total > 7
        ? (isCompact ? 42.0 : 54.0)
        : (isCompact ? 50.0 : 64.0);

    return Wrap(
      spacing: isCompact ? 8 : 14,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Basket 1
        _buildGroupBasket(
          label: '${q.firstCount}',
          borderColor: const Color(0xFF38BDF8),
          bgColor: const Color(0xFFF0F9FF),
          children: List.generate(q.firstCount, (idx) {
            return _buildTappableObjectCard(
              index: idx,
              illustrationKey: q.illustrationKey,
              size: itemSize,
            );
          }),
        ),

        // Plus Operator Badge
        Container(
          width: isCompact ? 42 : 52,
          height: isCompact ? 42 : 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
            ),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x300284C7),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '+',
              style: GoogleFonts.fredoka(
                fontSize: isCompact ? 26 : 32,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1.0,
              ),
            ),
          ),
        ),

        // Basket 2
        _buildGroupBasket(
          label: '${q.secondCount}',
          borderColor: const Color(0xFF34D399),
          bgColor: const Color(0xFFECFDF5),
          children: List.generate(q.secondCount, (idx) {
            return _buildTappableObjectCard(
              index: q.firstCount + idx,
              illustrationKey: q.illustrationKey,
              size: itemSize,
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSubtractionStage(CountingQuestionData q, bool isCompact) {
    final itemSize = q.firstCount > 7
        ? (isCompact ? 50.0 : 62.0)
        : (isCompact ? 58.0 : 72.0);
    final remainingCount = q.firstCount - q.secondCount;

    return Container(
      constraints: const BoxConstraints(maxWidth: 680),
      padding: EdgeInsets.all(isCompact ? 14 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFFDBA74), width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: isCompact ? 10 : 14,
            runSpacing: isCompact ? 10 : 14,
            alignment: WrapAlignment.center,
            children: List.generate(q.firstCount, (idx) {
              final isTakenAway = idx >= remainingCount;
              return _buildTappableObjectCard(
                index: idx,
                illustrationKey: q.illustrationKey,
                size: itemSize,
                isTakenAway: isTakenAway,
              );
            }),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFDBA74)),
            ),
            child: Text(
              'Mula-mula ${q.firstCount} • Diambil ${q.secondCount} (tanda ✖) • Hitung yang tersisa!',
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF9A3412),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupBasket({
    required String label,
    required Color borderColor,
    required Color bgColor,
    required List<Widget> children,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 300, minWidth: 120),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: borderColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style: GoogleFonts.fredoka(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: children,
          ),
        ],
      ),
    );
  }

  Widget _buildTappableObjectCard({
    required int index,
    required String illustrationKey,
    required double size,
    bool isTakenAway = false,
  }) {
    final countedNumber = _tappedOrder[index];
    final isCounted = countedNumber != null;

    return GestureDetector(
      onTap: () => _onTapVisualObject(index, isTakenAway: isTakenAway),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isTakenAway
              ? const Color(0xFFFEE2E2).withValues(alpha: 0.65)
              : (isCounted
                  ? const Color(0xFFFEF08A)
                  : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isTakenAway
                ? const Color(0xFFFCA5A5)
                : (isCounted
                    ? const Color(0xFFEAB308)
                    : const Color(0xFFE2E8F0)),
            width: isCounted ? 2.5 : 1.5,
          ),
          boxShadow: isCounted
              ? const [
                  BoxShadow(
                    color: Color(0x38EAB308),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: isTakenAway ? 0.35 : 1.0,
              child: ObjectIllustrationWidget(
                illustrationKey: illustrationKey,
                size: size,
              ),
            ),
            if (isCounted && !isTakenAway)
              Positioned(
                top: -6,
                right: -6,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      '$countedNumber',
                      style: GoogleFonts.fredoka(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            if (isTakenAway)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.8),
                  ),
                  child: const Center(
                    child: Text(
                      '✖',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChoiceButton(int value, bool isCompact) {
    final isWrong = _wrongChoice == value;
    final isCorrect = _selectedCorrectChoice == value;

    Color bgColor = const Color(0xFFFEF08A);
    Color borderColor = const Color(0xFFEAB308);
    Color shadowColor = const Color(0xFFCA8A04);
    Color textColor = const Color(0xFF854D0E);

    if (isCorrect) {
      bgColor = const Color(0xFF22C55E);
      borderColor = const Color(0xFF15803D);
      shadowColor = const Color(0xFF166534);
      textColor = Colors.white;
    } else if (isWrong) {
      bgColor = const Color(0xFFFEE2E2);
      borderColor = const Color(0xFFEF4444);
      shadowColor = const Color(0xFFB91C1C);
      textColor = const Color(0xFF991B1B);
    }

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final offsetX = isWrong
            ? math.sin(_shakeController.value * math.pi * 6) * 6.0
            : 0.0;
        return Transform.translate(
          offset: Offset(offsetX, 0),
          child: child,
        );
      },
      child: GestureDetector(
        onTap: () => _onChoiceTapped(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: isCompact ? 84 : 110,
          padding: EdgeInsets.symmetric(
            vertical: isCompact ? 8 : 10,
            horizontal: 8,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$value',
                style: GoogleFonts.fredoka(
                  fontSize: isCompact ? 28 : 34,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                GameRepository.numberToIndonesianWord(value).toUpperCase(),
                style: GoogleFonts.fredoka(
                  fontSize: isCompact ? 10 : 11.5,
                  fontWeight: FontWeight.w800,
                  color: textColor.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
