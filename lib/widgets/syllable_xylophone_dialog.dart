import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import 'vector_illustrations.dart';

class _XylophoneBarDef {
  final String noteSfx;
  final String solfege;
  final Color topColor;
  final Color bottomColor;
  final Color borderColor;
  final double heightRatio;

  const _XylophoneBarDef({
    required this.noteSfx,
    required this.solfege,
    required this.topColor,
    required this.bottomColor,
    required this.borderColor,
    required this.heightRatio,
  });
}

class _RhythmWordDef {
  final String word;
  final List<String> syllables;
  final String illustrationKey;
  final List<int> noteIndices;

  const _RhythmWordDef({
    required this.word,
    required this.syllables,
    required this.illustrationKey,
    required this.noteIndices,
  });
}

const List<_XylophoneBarDef> _kXylophoneBars = [
  _XylophoneBarDef(
    noteSfx: 'note_do',
    solfege: 'Do',
    topColor: Color(0xFFF87171),
    bottomColor: Color(0xFFDC2626),
    borderColor: Color(0xFFB91C1C),
    heightRatio: 1.00,
  ),
  _XylophoneBarDef(
    noteSfx: 'note_re',
    solfege: 'Re',
    topColor: Color(0xFFFB923C),
    bottomColor: Color(0xFFEA580C),
    borderColor: Color(0xFFC2410C),
    heightRatio: 0.94,
  ),
  _XylophoneBarDef(
    noteSfx: 'note_mi',
    solfege: 'Mi',
    topColor: Color(0xFFFACC15),
    bottomColor: Color(0xFFEAB308),
    borderColor: Color(0xFFCA8A04),
    heightRatio: 0.88,
  ),
  _XylophoneBarDef(
    noteSfx: 'note_fa',
    solfege: 'Fa',
    topColor: Color(0xFF4ADE80),
    bottomColor: Color(0xFF16A34A),
    borderColor: Color(0xFF15803D),
    heightRatio: 0.82,
  ),
  _XylophoneBarDef(
    noteSfx: 'note_sol',
    solfege: 'Sol',
    topColor: Color(0xFF38BDF8),
    bottomColor: Color(0xFF0284C7),
    borderColor: Color(0xFF0369A1),
    heightRatio: 0.76,
  ),
  _XylophoneBarDef(
    noteSfx: 'note_la',
    solfege: 'La',
    topColor: Color(0xFF818CF8),
    bottomColor: Color(0xFF4F46E5),
    borderColor: Color(0xFF4338CA),
    heightRatio: 0.70,
  ),
  _XylophoneBarDef(
    noteSfx: 'note_si',
    solfege: 'Si',
    topColor: Color(0xFFC084FC),
    bottomColor: Color(0xFF9333EA),
    borderColor: Color(0xFF7E22CE),
    heightRatio: 0.65,
  ),
  _XylophoneBarDef(
    noteSfx: 'note_do2',
    solfege: "Do'",
    topColor: Color(0xFFF472B6),
    bottomColor: Color(0xFFDB2777),
    borderColor: Color(0xFFBE185D),
    heightRatio: 0.60,
  ),
];

const List<_RhythmWordDef> _kRhythmWords = [
  _RhythmWordDef(
    word: 'BOLA',
    syllables: ['BO', 'LA'],
    illustrationKey: 'bola',
    noteIndices: [0, 2],
  ),
  _RhythmWordDef(
    word: 'BUKU',
    syllables: ['BU', 'KU'],
    illustrationKey: 'buku',
    noteIndices: [1, 4],
  ),
  _RhythmWordDef(
    word: 'SEPEDA',
    syllables: ['SE', 'PE', 'DA'],
    illustrationKey: 'sepeda',
    noteIndices: [0, 2, 4],
  ),
  _RhythmWordDef(
    word: 'KERETA',
    syllables: ['KE', 'RE', 'TA'],
    illustrationKey: 'kereta',
    noteIndices: [2, 4, 5],
  ),
  _RhythmWordDef(
    word: 'PELANGI',
    syllables: ['PE', 'LA', 'NGI'],
    illustrationKey: 'pelangi',
    noteIndices: [0, 3, 7],
  ),
  _RhythmWordDef(
    word: 'MATAHARI',
    syllables: ['MA', 'TA', 'HA', 'RI'],
    illustrationKey: 'matahari',
    noteIndices: [0, 2, 4, 7],
  ),
  _RhythmWordDef(
    word: 'PESAWAT',
    syllables: ['PE', 'SA', 'WAT'],
    illustrationKey: 'pesawat',
    noteIndices: [1, 3, 6],
  ),
  _RhythmWordDef(
    word: 'BONEKA',
    syllables: ['BO', 'NE', 'KA'],
    illustrationKey: 'boneka',
    noteIndices: [4, 2, 0],
  ),
];

/// Interactive Rainbow Xylophone & Syllable Rhythm Dialog
class SyllableXylophoneDialog extends StatefulWidget {
  final Function(int stars)? onBonusStars;

  const SyllableXylophoneDialog({
    super.key,
    this.onBonusStars,
  });

  @override
  State<SyllableXylophoneDialog> createState() => _SyllableXylophoneDialogState();
}

class _SyllableXylophoneDialogState extends State<SyllableXylophoneDialog> {
  final AudioService _audio = AudioService();

  bool _isFreePlayMode = false;
  int _wordIndex = 0;
  int _currentSyllableStep = 0;
  int _completedWordsCount = 0;
  int? _activePressedBar;
  bool _isDemoPlaying = false;
  bool _isWordCelebrating = false;
  Timer? _pressResetTimer;

  _RhythmWordDef get _currentWord => _kRhythmWords[_wordIndex % _kRhythmWords.length];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _audio.speak(
        'Selamat datang di Xilofon Pelangi! Ketuk bilah nada yang berkilau untuk mengeja kata ${_currentWord.word}!',
      );
    });
  }

  @override
  void dispose() {
    _pressResetTimer?.cancel();
    super.dispose();
  }

  void _triggerBarVisual(int barIdx) {
    _pressResetTimer?.cancel();
    setState(() {
      _activePressedBar = barIdx;
    });
    _pressResetTimer = Timer(const Duration(milliseconds: 220), () {
      if (mounted && _activePressedBar == barIdx) {
        setState(() {
          _activePressedBar = null;
        });
      }
    });
  }

  void _onBarTapped(int barIdx) async {
    if (_isDemoPlaying || _isWordCelebrating) return;
    final bar = _kXylophoneBars[barIdx];
    HapticFeedback.mediumImpact();
    _triggerBarVisual(barIdx);
    _audio.playSfx(bar.noteSfx);

    if (_isFreePlayMode) {
      return;
    }

    // Rhythm Syllable Mode
    final targetBarIdx = _currentWord.noteIndices[_currentSyllableStep];
    if (barIdx == targetBarIdx) {
      final syl = _currentWord.syllables[_currentSyllableStep];
      _audio.speak(syl);

      if (_currentSyllableStep + 1 >= _currentWord.syllables.length) {
        // Word completed!
        setState(() {
          _currentSyllableStep++;
          _isWordCelebrating = true;
          _completedWordsCount++;
        });
        widget.onBonusStars?.call(3);
        await StorageService.addTrophy('xylophone_maestro');

        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          _audio.playSfx('star');
          _audio.speak('Hore! ${_currentWord.word}! Irama suku katamu merdu sekali!');
        });

        Future.delayed(const Duration(milliseconds: 2000), () {
          if (!mounted) return;
          setState(() {
            _wordIndex = (_wordIndex + 1) % _kRhythmWords.length;
            _currentSyllableStep = 0;
            _isWordCelebrating = false;
          });
          _audio.speak('Sekarang ketuk irama kata ${_currentWord.word}!');
        });
      } else {
        setState(() {
          _currentSyllableStep++;
        });
      }
    } else {
      // Gentle guide to the glowing bar
      final targetSyl = _currentWord.syllables[_currentSyllableStep];
      final targetNote = _kXylophoneBars[targetBarIdx].solfege;
      _audio.speak('Ketuk bilah $targetNote yang menyala untuk suku kata $targetSyl ya!');
    }
  }

  Future<void> _playRhythmDemo() async {
    if (_isDemoPlaying) return;
    HapticFeedback.selectionClick();
    setState(() {
      _isDemoPlaying = true;
    });

    if (_isFreePlayMode) {
      // Play "Bintang Kecil / Twinkle" mini melody: Do Do Sol Sol La La Sol
      const melody = [0, 0, 4, 4, 5, 5, 4, 3, 3, 2, 2, 1, 1, 0];
      for (final idx in melody) {
        if (!mounted) return;
        _triggerBarVisual(idx);
        _audio.playSfx(_kXylophoneBars[idx].noteSfx);
        await Future.delayed(const Duration(milliseconds: 340));
      }
    } else {
      for (int i = 0; i < _currentWord.noteIndices.length; i++) {
        if (!mounted) return;
        final barIdx = _currentWord.noteIndices[i];
        _triggerBarVisual(barIdx);
        _audio.playSfx(_kXylophoneBars[barIdx].noteSfx);
        _audio.speak(_currentWord.syllables[i]);
        await Future.delayed(const Duration(milliseconds: 650));
      }
      if (mounted) {
        _audio.speak(_currentWord.word);
      }
    }

    if (mounted) {
      setState(() {
        _isDemoPlaying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = math.min(640.0, screenSize.width * 0.95);
    final dialogMaxHeight = math.min(520.0, screenSize.height * 0.92);
    final isNarrow = screenSize.width < 500;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: dialogWidth,
          maxHeight: dialogMaxHeight,
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7), Color(0xFFE0F2FE)],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFF59E0B), width: 3.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x35000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFEC4899), Color(0xFFF59E0B)],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Row(
                  children: [
                    const Text('🎹', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Xilofon Suku Kata Pelangi',
                            style: GoogleFonts.fredoka(
                              fontSize: isNarrow ? 15 : 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _isFreePlayMode
                                ? 'Mode Musik Bebas • Ketuk nada Do-Re-Mi sesukamu!'
                                : 'Ketuk bilah berkilau sesuai suku kata ($_completedWordsCount kata selesai ⭐)',
                            style: GoogleFonts.nunito(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFFEF3C7),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(55),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Mode Switcher & Demo Button
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFFCD34D), width: 1.5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildModePill(
                                label: '🎵 Irama Kata',
                                isActive: !_isFreePlayMode,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _isFreePlayMode = false;
                                    _currentSyllableStep = 0;
                                  });
                                },
                              ),
                              const SizedBox(width: 4),
                              _buildModePill(
                                label: '🎹 Musik Bebas',
                                isActive: _isFreePlayMode,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _isFreePlayMode = true;
                                  });
                                  _audio.speak('Mode Musik Bebas! Ayo mainkan melodi indah di xilofon pelangi!');
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _isDemoPlaying ? null : _playRhythmDemo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0284C7),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 2,
                      ),
                      icon: Icon(
                        _isDemoPlaying ? Icons.music_note_rounded : Icons.play_arrow_rounded,
                        size: 16,
                      ),
                      label: Text(
                        _isFreePlayMode ? 'Lagu Demo' : 'Dengar Irama',
                        style: GoogleFonts.fredoka(fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Target Word Banner (in Rhythm Mode)
              if (!_isFreePlayMode)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isWordCelebrating
                            ? const Color(0xFF22C55E)
                            : const Color(0xFFBAE6FD),
                        width: 2.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        ObjectIllustrationWidget(
                          illustrationKey: _currentWord.illustrationKey,
                          size: 42,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            alignment: WrapAlignment.center,
                            children: List.generate(_currentWord.syllables.length, (idx) {
                              final isDone = idx < _currentSyllableStep;
                              final isCurrent = idx == _currentSyllableStep && !_isWordCelebrating;
                              final barColor = _kXylophoneBars[_currentWord.noteIndices[idx]].bottomColor;

                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? const Color(0xFFDCFCE7)
                                      : isCurrent
                                          ? barColor
                                          : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDone
                                        ? const Color(0xFF22C55E)
                                        : isCurrent
                                            ? barColor
                                            : const Color(0xFFCBD5E1),
                                    width: 2,
                                  ),
                                ),
                                child: Text(
                                  _currentWord.syllables[idx],
                                  style: GoogleFonts.fredoka(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: isDone
                                        ? const Color(0xFF15803D)
                                        : isCurrent
                                            ? Colors.white
                                            : const Color(0xFF64748B),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _wordIndex = (_wordIndex + 1) % _kRhythmWords.length;
                              _currentSyllableStep = 0;
                              _isWordCelebrating = false;
                            });
                            _audio.speak('Kata ${_currentWord.word}!');
                          },
                          icon: const Icon(Icons.skip_next_rounded, color: Color(0xFF0284C7)),
                          tooltip: 'Ganti Kata',
                        ),
                      ],
                    ),
                  ),
                ),

              // 4. Rainbow Wooden Xylophone Bars (8 Notes: Do - Do')
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF78350F),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFF451A03), width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x28000000),
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final maxBarHeight = constraints.maxHeight;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: List.generate(_kXylophoneBars.length, (idx) {
                            final bar = _kXylophoneBars[idx];
                            final isTarget = !_isFreePlayMode &&
                                !_isWordCelebrating &&
                                _currentSyllableStep < _currentWord.noteIndices.length &&
                                _currentWord.noteIndices[_currentSyllableStep] == idx;
                            final isPressed = _activePressedBar == idx;

                            // Find syllable label if this bar is the current target
                            final targetLabel = isTarget
                                ? _currentWord.syllables[_currentSyllableStep]
                                : null;

                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 2.5),
                                child: GestureDetector(
                                  onTap: () => _onBarTapped(idx),
                                  child: AnimatedScale(
                                    scale: isPressed ? 0.92 : (isTarget ? 1.05 : 1.0),
                                    duration: const Duration(milliseconds: 140),
                                    child: Container(
                                      height: (maxBarHeight * bar.heightRatio).clamp(90.0, 260.0),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [bar.topColor, bar.bottomColor],
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: isTarget ? Colors.white : bar.borderColor,
                                          width: isTarget ? 3.5 : 2,
                                        ),
                                        boxShadow: [
                                          if (isTarget)
                                            const BoxShadow(
                                              color: Color(0xCCFEF08A),
                                              blurRadius: 12,
                                              spreadRadius: 2,
                                            )
                                          else
                                            const BoxShadow(
                                              color: Color(0x35000000),
                                              offset: Offset(0, 4),
                                              blurRadius: 4,
                                            ),
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Top wooden screw pin
                                          Padding(
                                            padding: const EdgeInsets.only(top: 7),
                                            child: Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color: Colors.white.withAlpha(200),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),

                                          // Center Target Syllable or Solfege Label
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 3),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (targetLabel != null) ...[
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 5,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      child: Text(
                                                        targetLabel,
                                                        style: GoogleFonts.fredoka(
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w900,
                                                          color: bar.bottomColor,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 3),
                                                  ],
                                                  Text(
                                                    bar.solfege,
                                                    style: GoogleFonts.fredoka(
                                                      fontSize: isNarrow ? 12 : 15,
                                                      fontWeight: FontWeight.w900,
                                                      color: Colors.white,
                                                      shadows: const [
                                                        Shadow(
                                                          color: Color(0x50000000),
                                                          offset: Offset(0, 1),
                                                          blurRadius: 2,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                          // Bottom wooden screw pin
                                          Padding(
                                            padding: const EdgeInsets.only(bottom: 7),
                                            child: Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color: Colors.white.withAlpha(200),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModePill({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFF59E0B) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: GoogleFonts.fredoka(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
