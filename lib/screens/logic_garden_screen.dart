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

class LogicGardenScreen extends StatefulWidget {
  final Function(int stars) onVictory;
  final VoidCallback onBack;

  const LogicGardenScreen({
    super.key,
    required this.onVictory,
    required this.onBack,
  });

  @override
  State<LogicGardenScreen> createState() => _LogicGardenScreenState();
}

class _LogicGardenScreenState extends State<LogicGardenScreen>
    with SingleTickerProviderStateMixin {
  final AudioService _audio = AudioService();

  int _currentLevel = 1;
  int _unlockedLevel = 1;
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isSolved = false;
  String? _wrongChoice;
  String? _correctChoice;
  List<String> _shuffledChoices = [];

  late AnimationController _shakeController;

  List<LogicQuestionData> get _currentQuestions =>
      GameRepository.getLogicQuestions(_currentLevel);

  LogicQuestionData get _currentQuestion =>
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
    final curLvl = await StorageService.getGameLevel('logic');
    final unlLvl = await StorageService.getUnlockedGameLevel('logic');
    final idx = await StorageService.getGameLevelIndex('logic', curLvl);
    if (!mounted) return;
    final list = GameRepository.getLogicQuestions(curLvl);
    setState(() {
      _currentLevel = curLvl;
      _unlockedLevel = unlLvl;
      _currentIndex = idx >= list.length ? 0 : idx;
      _isLoading = false;
    });
    _prepareChoices();
    _speakCurrentPrompt();
  }

  void _prepareChoices() {
    final q = _currentQuestion;
    if (q.type == 'pattern') {
      final list = List<String>.from(q.choices)..shuffle(math.Random(_currentIndex * 17 + 3));
      _shuffledChoices = list;
    } else {
      _shuffledChoices = List<String>.from(q.choices);
    }
  }

  void _selectLevel(int level) async {
    final idx = await StorageService.getGameLevelIndex('logic', level);
    await StorageService.saveGameLevel('logic', level);
    if (!mounted) return;
    final list = GameRepository.getLogicQuestions(level);
    setState(() {
      _currentLevel = level;
      _currentIndex = idx >= list.length ? 0 : idx;
      _isSolved = false;
      _wrongChoice = null;
      _correctChoice = null;
    });
    _prepareChoices();
    _audio.playSfx('pop');
    _speakCurrentPrompt();
  }

  void _speakCurrentPrompt() {
    Future.delayed(const Duration(milliseconds: 260), () {
      if (mounted) {
        _audio.speak(_currentQuestion.prompt);
      }
    });
  }

  void _onChoiceTapped(String choice) async {
    if (_isSolved) return;

    if (choice == _currentQuestion.answer) {
      HapticFeedback.heavyImpact();
      _audio.playSfx('star');
      setState(() {
        _isSolved = true;
        _correctChoice = choice;
        _wrongChoice = null;
      });

      _audio.speak(_buildSuccessSpeech(_currentQuestion));
      await StorageService.updateDailyMissionProgress('logic', 1);

      Future.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        _handleQuestionComplete();
      });
    } else {
      HapticFeedback.vibrate();
      _audio.playSfx('boing');
      setState(() {
        _wrongChoice = choice;
      });
      _shakeController.forward(from: 0);
      _audio.speak('Belum tepat, yuk perhatikan gambarnya baik-baik dan coba lagi!');
    }
  }

  String _buildSuccessSpeech(LogicQuestionData q) {
    if (q.type == 'pattern') {
      return 'Hebat sekali! Polanya lengkap dengan ${q.answer}!';
    } else if (q.type == 'sort') {
      final catName = _categoryLabel(q.answer);
      return 'Benar! ${q.itemLabel} masuk ke keranjang $catName!';
    } else {
      final compLabel = _compareLabel(q.answer);
      return 'Tepat sekali! Keranjang kiri $compLabel dari keranjang kanan!';
    }
  }

  void _handleQuestionComplete() async {
    final isLastInLevel = _currentIndex + 1 >= _currentQuestions.length;

    if (isLastInLevel) {
      if (_currentLevel == 1) {
        await StorageService.addTrophy('logic_l1');
        await StorageService.saveUnlockedGameLevel('logic', 2);
        await StorageService.saveGameLevelIndex('logic', 1, 0);
        if (!mounted) return;
        setState(() {
          if (_unlockedLevel < 2) _unlockedLevel = 2;
        });
        widget.onVictory(15);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => LevelMilestoneDialog(
            gameTitle: 'Kebun Pola & Logika',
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
        await StorageService.addTrophy('logic_l2');
        await StorageService.saveUnlockedGameLevel('logic', 3);
        await StorageService.saveGameLevelIndex('logic', 2, 0);
        if (!mounted) return;
        setState(() {
          if (_unlockedLevel < 3) _unlockedLevel = 3;
        });
        widget.onVictory(15);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => LevelMilestoneDialog(
            gameTitle: 'Kebun Pola & Logika',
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
        await StorageService.addTrophy('logic_l3');
        await StorageService.addTrophy('logic_master');
        await StorageService.saveGameLevelIndex('logic', 3, 0);
        if (!mounted) return;
        widget.onVictory(30);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => IslandMasteryDialog(
            islandTitle: 'Kebun Pola & Logika',
            islandRoute: 'logic',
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

    widget.onVictory(3);
    final nextIdx = _currentIndex + 1;
    await StorageService.saveGameLevelIndex('logic', _currentLevel, nextIdx);
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => VictoryDialog(
        title: 'Cerdas Sekali!',
        subtitle: 'Logikamu tajam sekali! Kamu dapat +3 Bintang!',
        rewardStars: 3,
        onNext: () {
          Navigator.of(context).pop();
          setState(() {
            _currentIndex = nextIdx;
            _isSolved = false;
            _wrongChoice = null;
            _correctChoice = null;
          });
          _prepareChoices();
          _speakCurrentPrompt();
        },
      ),
    );
  }

  void _restartCurrentLevel() async {
    await StorageService.saveGameLevelIndex('logic', _currentLevel, 0);
    if (!mounted) return;
    setState(() {
      _currentIndex = 0;
      _isSolved = false;
      _wrongChoice = null;
      _correctChoice = null;
    });
    _prepareChoices();
    _speakCurrentPrompt();
  }

  String get _levelTitle {
    switch (_currentLevel) {
      case 2:
        return '🧺 Kelompokkan Benda';
      case 3:
        return '⚖️ Bandingkan Jumlah';
      case 1:
      default:
        return '🧩 Lengkapi Pola';
    }
  }

  Color get _levelAccent {
    switch (_currentLevel) {
      case 2:
        return const Color(0xFF0D9488);
      case 3:
        return const Color(0xFF7C3AED);
      case 1:
      default:
        return const Color(0xFF16A34A);
    }
  }

  static String _categoryLabel(String key) {
    switch (key) {
      case 'buah':
        return 'Buah & Sayur';
      case 'hewan':
        return 'Hewan';
      case 'kendaraan':
      default:
        return 'Kendaraan';
    }
  }

  static String _categoryEmoji(String key) {
    switch (key) {
      case 'buah':
        return '🍎';
      case 'hewan':
        return '🐱';
      case 'kendaraan':
      default:
        return '🚗';
    }
  }

  static String _compareLabel(String key) {
    switch (key) {
      case 'more':
        return 'Lebih Banyak';
      case 'less':
        return 'Lebih Sedikit';
      case 'equal':
      default:
        return 'Sama Banyak';
    }
  }

  static String _compareSymbol(String key) {
    switch (key) {
      case 'more':
        return '>';
      case 'less':
        return '<';
      case 'equal':
      default:
        return '=';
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
            Color(0xFFF0FDF4),
            Color(0xFFDCFCE7),
            Color(0xFFFEF9C3),
          ],
        ),
      ),
      child: Column(
        children: [
          // 1. Top Bar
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
                        color: const Color(0xFF86EFAC),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: Color(0xFF15803D),
                        ),
                        if (!isCompact) ...[
                          const SizedBox(width: 4),
                          Text(
                            'Peta',
                            style: GoogleFonts.fredoka(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF15803D),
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
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _levelAccent,
                    borderRadius: BorderRadius.circular(16),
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

          // 2. Prompt Banner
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
                            _levelTitle,
                            style: GoogleFonts.fredoka(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _levelAccent,
                            ),
                          ),
                          Text(
                            q.prompt,
                            style: GoogleFonts.fredoka(
                              fontSize: isCompact ? 13.5 : 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. Visual Puzzle Stage
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 12 : 24,
                  vertical: 8,
                ),
                child: _buildPuzzleStage(q, isCompact),
              ),
            ),
          ),

          // 4. Answer Choices Dock
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              isCompact ? 12 : 24,
              10,
              isCompact ? 12 : 24,
              isCompact ? 14 : 18,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 12,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: Wrap(
              spacing: isCompact ? 10 : 16,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: _shuffledChoices
                  .map((choice) => _buildChoiceWidget(q, choice, isCompact))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPuzzleStage(LogicQuestionData q, bool isCompact) {
    if (q.type == 'sort') {
      return _buildSortStage(q, isCompact);
    } else if (q.type == 'compare') {
      return _buildCompareStage(q, isCompact);
    }
    return _buildPatternStage(q, isCompact);
  }

  Widget _buildPatternStage(LogicQuestionData q, bool isCompact) {
    final tileSize = isCompact ? 56.0 : 72.0;

    return Container(
      constraints: const BoxConstraints(maxWidth: 700),
      padding: EdgeInsets.all(isCompact ? 14 : 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFF86EFAC), width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Wrap(
        spacing: isCompact ? 8 : 12,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (int i = 0; i < q.sequenceKeys.length; i++)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
              ),
              child: ObjectIllustrationWidget(
                illustrationKey: q.sequenceKeys[i],
                size: tileSize,
              ),
            ),
          // Mystery Target Slot (?)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: tileSize + 18,
            height: tileSize + 18,
            decoration: BoxDecoration(
              gradient: _isSolved
                  ? const LinearGradient(
                      colors: [Color(0xFFDCFCE7), Color(0xFFBBF7D0)],
                    )
                  : const LinearGradient(
                      colors: [Color(0xFFFEF9C3), Color(0xFFFEF08A)],
                    ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _isSolved
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFEAB308),
                width: 3,
              ),
            ),
            child: Center(
              child: _isSolved
                  ? ObjectIllustrationWidget(
                      illustrationKey: q.answer,
                      size: tileSize * 0.9,
                    )
                  : Text(
                      '?',
                      style: GoogleFonts.fredoka(
                        fontSize: isCompact ? 34 : 42,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFB45309),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortStage(LogicQuestionData q, bool isCompact) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF5EEAD4), width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ObjectIllustrationWidget(
            illustrationKey: q.itemKey,
            size: isCompact ? 105 : 130,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFCCFBF1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF14B8A6), width: 1.5),
            ),
            child: Text(
              q.itemLabel,
              style: GoogleFonts.fredoka(
                fontSize: isCompact ? 20 : 24,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompareStage(LogicQuestionData q, bool isCompact) {
    final itemSize = isCompact ? 36.0 : 46.0;
    return Wrap(
      spacing: isCompact ? 10 : 18,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _buildCompareBasket(
          title: 'Keranjang Kiri (${q.leftCount})',
          itemKey: q.leftKey,
          count: q.leftCount,
          itemSize: itemSize,
          bgColor: const Color(0xFFF0F9FF),
          borderColor: const Color(0xFF38BDF8),
          badgeColor: const Color(0xFF0284C7),
        ),
        Container(
          width: isCompact ? 46 : 56,
          height: isCompact ? 46 : 56,
          decoration: BoxDecoration(
            color: _isSolved ? const Color(0xFF16A34A) : const Color(0xFF7C3AED),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x28000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Text(
              _isSolved ? _compareSymbol(q.answer) : '?',
              style: GoogleFonts.fredoka(
                fontSize: isCompact ? 26 : 30,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ),
        _buildCompareBasket(
          title: 'Keranjang Kanan (${q.rightCount})',
          itemKey: q.rightKey,
          count: q.rightCount,
          itemSize: itemSize,
          bgColor: const Color(0xFFFAF5FF),
          borderColor: const Color(0xFFC084FC),
          badgeColor: const Color(0xFF7E22CE),
        ),
      ],
    );
  }

  Widget _buildCompareBasket({
    required String title,
    required String itemKey,
    required int count,
    required double itemSize,
    required Color bgColor,
    required Color borderColor,
    required Color badgeColor,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260, minWidth: 135),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 2.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              title,
              style: GoogleFonts.fredoka(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: List.generate(
              count,
              (_) => ObjectIllustrationWidget(
                illustrationKey: itemKey,
                size: itemSize,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceWidget(LogicQuestionData q, String choice, bool isCompact) {
    final isWrong = _wrongChoice == choice;
    final isCorrect = _correctChoice == choice;

    Color bg = const Color(0xFFFEF9C3);
    Color border = const Color(0xFFEAB308);
    Color shadow = const Color(0xFFCA8A04);
    Color textColor = const Color(0xFF854D0E);

    if (isCorrect) {
      bg = const Color(0xFF22C55E);
      border = const Color(0xFF15803D);
      shadow = const Color(0xFF166534);
      textColor = Colors.white;
    } else if (isWrong) {
      bg = const Color(0xFFFEE2E2);
      border = const Color(0xFFEF4444);
      shadow = const Color(0xFFB91C1C);
      textColor = const Color(0xFF991B1B);
    }

    Widget content;
    if (q.type == 'pattern') {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ObjectIllustrationWidget(
            illustrationKey: choice,
            size: isCompact ? 50 : 62,
          ),
          const SizedBox(height: 4),
          Text(
            choice.toUpperCase(),
            style: GoogleFonts.fredoka(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
        ],
      );
    } else if (q.type == 'sort') {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_categoryEmoji(choice), style: TextStyle(fontSize: isCompact ? 26 : 30)),
          const SizedBox(height: 3),
          Text(
            _categoryLabel(choice),
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: isCompact ? 11.5 : 13,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
        ],
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _compareSymbol(choice),
            style: GoogleFonts.fredoka(
              fontSize: isCompact ? 24 : 28,
              fontWeight: FontWeight.w900,
              color: textColor,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _compareLabel(choice),
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: isCompact ? 11 : 12.5,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
        ],
      );
    }

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final dx = isWrong
            ? math.sin(_shakeController.value * math.pi * 6) * 6.0
            : 0.0;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: GestureDetector(
        onTap: () => _onChoiceTapped(choice),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: isCompact ? 102 : 138,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border, width: 2.5),
            boxShadow: [BoxShadow(color: shadow, offset: const Offset(0, 4))],
          ),
          child: content,
        ),
      ),
    );
  }
}
