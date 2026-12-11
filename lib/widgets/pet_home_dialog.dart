import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import 'child_avatar_widget.dart';
import 'vector_illustrations.dart';

class _PetTreat {
  final String id;
  final String name;
  final String illustrationKey;
  final int cost;
  final int happinessBoost;
  final String reaction;

  const _PetTreat({
    required this.id,
    required this.name,
    required this.illustrationKey,
    required this.cost,
    required this.happinessBoost,
    required this.reaction,
  });
}

class PetHomeDialog extends StatefulWidget {
  final String avatarId;
  final String childName;
  final Function(int starDelta)? onStarsChanged;

  const PetHomeDialog({
    super.key,
    required this.avatarId,
    required this.childName,
    this.onStarsChanged,
  });

  @override
  State<PetHomeDialog> createState() => _PetHomeDialogState();
}

class _PetHomeDialogState extends State<PetHomeDialog>
    with SingleTickerProviderStateMixin {
  final AudioService _audio = AudioService();
  late AnimationController _bounceController;

  static const List<_PetTreat> _treats = [
    _PetTreat(
      id: 'apel',
      name: 'Apel Segar',
      illustrationKey: 'apel',
      cost: 2,
      happinessBoost: 20,
      reaction: 'Kriuk kriuk! Apel merahnya manis dan segar sekali! Terima kasih!',
    ),
    _PetTreat(
      id: 'roti',
      name: 'Roti Hangat',
      illustrationKey: 'roti',
      cost: 3,
      happinessBoost: 25,
      reaction: 'Nyam nyam! Roti panggang hangat membuat perut kenyang dan semangat!',
    ),
    _PetTreat(
      id: 'pisang',
      name: 'Pisang Manis',
      illustrationKey: 'pisang',
      cost: 2,
      happinessBoost: 20,
      reaction: 'Mmm lezat! Pisang kuning ini memberi banyak tenaga untuk belajar!',
    ),
    _PetTreat(
      id: 'wortel',
      name: 'Wortel Renyah',
      illustrationKey: 'wortel',
      cost: 2,
      happinessBoost: 20,
      reaction: 'Kres kres! Wortel sehat bagus sekali untuk mata yang jernih!',
    ),
  ];

  bool _isLoading = true;
  int _stars = 20;
  int _happiness = 65;
  int _treeGrowth = 1; // 0..5
  int _mealsGiven = 0;
  int _harvests = 0;
  String _lastWateredDate = '';
  String _speechBubble = 'Hai! Elus aku, beri camilan sehat, atau siram Pohon Kata Ajaib ya!';
  bool _showHearts = false;

  String get _todayKey => DateTime.now().toIso8601String().substring(0, 10);
  bool get _hasFreeWaterToday => _lastWateredDate != _todayKey;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _loadState();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _loadState() async {
    final stars = await StorageService.getStars();
    final pet = await StorageService.getPetHomeState();
    if (!mounted) return;
    setState(() {
      _stars = stars;
      _happiness = ((pet['happiness'] as num?)?.toInt() ?? 65).clamp(0, 100);
      _treeGrowth = ((pet['treeGrowth'] as num?)?.toInt() ?? 1).clamp(0, 5);
      _mealsGiven = (pet['mealsGiven'] as num?)?.toInt() ?? 0;
      _harvests = (pet['harvests'] as num?)?.toInt() ?? 0;
      _lastWateredDate = pet['lastWateredDate'] as String? ?? '';
      _isLoading = false;
    });
    final petName = ChildAvatarData.getAvatar(widget.avatarId).name;
    _audio.speak(
      'Selamat datang di Rumah Sahabat $petName! Ayo bermain, memberi makan, dan menyiram Pohon Kata Ajaib!',
    );
  }

  Future<void> _persistState() async {
    await StorageService.savePetHomeState({
      'happiness': _happiness,
      'treeGrowth': _treeGrowth,
      'mealsGiven': _mealsGiven,
      'harvests': _harvests,
      'lastWateredDate': _lastWateredDate,
    });
  }

  void _petAvatar() async {
    HapticFeedback.lightImpact();
    _audio.playSfx('ding');
    _bounceController.forward(from: 0);

    const praises = [
      'Hehe geli! Terima kasih sudah menyayangiku, sahabat hebat!',
      'Hore! Aku senang sekali belajar bersamamu setiap hari!',
      'Wah lembut sekali! Ayo kita kumpulkan banyak bintang lagi ya!',
    ];
    final msg = praises[math.Random().nextInt(praises.length)];

    setState(() {
      _happiness = (_happiness + 5).clamp(0, 100);
      _speechBubble = msg;
      _showHearts = true;
    });
    await _persistState();
    _audio.speak(msg);

    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _showHearts = false);
    });
  }

  void _feedTreat(_PetTreat treat) async {
    if (_stars < treat.cost) {
      HapticFeedback.vibrate();
      _audio.playSfx('boing');
      final msg =
          'Bintangmu belum cukup untuk ${treat.name}. Ayo main pulau belajar untuk kumpulkan bintang dulu!';
      setState(() => _speechBubble = msg);
      _audio.speak(msg);
      return;
    }

    HapticFeedback.mediumImpact();
    _audio.playSfx('star');
    _bounceController.forward(from: 0);

    setState(() {
      _stars -= treat.cost;
      _happiness = (_happiness + treat.happinessBoost).clamp(0, 100);
      _mealsGiven++;
      _speechBubble = treat.reaction;
      _showHearts = true;
    });

    widget.onStarsChanged?.call(-treat.cost);
    await _persistState();
    await StorageService.addTrophy('pet_caretaker');
    _audio.speak(treat.reaction);

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _showHearts = false);
    });
  }

  void _waterMagicTree() async {
    if (_treeGrowth >= 5) {
      _harvestMagicTree();
      return;
    }

    final isFree = _hasFreeWaterToday;
    const extraWaterCost = 2;
    if (!isFree && _stars < extraWaterCost) {
      HapticFeedback.vibrate();
      _audio.playSfx('boing');
      const msg =
          'Siraman gratis hari ini sudah dipakai, butuh 2 bintang untuk tetes air ajaib tambahan!';
      setState(() => _speechBubble = msg);
      _audio.speak(msg);
      return;
    }

    HapticFeedback.mediumImpact();
    _audio.playSfx('sparkle');

    setState(() {
      if (!isFree) {
        _stars -= extraWaterCost;
      }
      _lastWateredDate = _todayKey;
      _treeGrowth = (_treeGrowth + 1).clamp(0, 5);
      _speechBubble = _treeGrowth >= 5
          ? 'Waaah! Pohon Kata Ajaib sudah berbuah bintang! Sentuh tombol Panen!'
          : 'Segarnya! Pohon Kata Ajaib tumbuh semakin tinggi!';
    });

    if (!isFree) {
      widget.onStarsChanged?.call(-extraWaterCost);
    }
    await _persistState();
    await StorageService.addTrophy('pet_caretaker');
    _audio.speak(_speechBubble);
  }

  void _harvestMagicTree() async {
    if (_treeGrowth < 5) return;
    HapticFeedback.heavyImpact();
    _audio.playSfx('fanfare');

    setState(() {
      _stars += 10;
      _treeGrowth = 1;
      _harvests++;
      _happiness = (_happiness + 15).clamp(0, 100);
      _speechBubble =
          'Horeee! Panen berhasil! Kamu dapat +10 Bintang Ajaib! Bibit baru siap tumbuh!';
    });

    widget.onStarsChanged?.call(10);
    await _persistState();
    await StorageService.addTrophy('magic_tree_harvester');
    _audio.speak(_speechBubble);
  }

  String get _treeStageEmoji {
    switch (_treeGrowth) {
      case 0:
        return '🌰';
      case 1:
        return '🌱';
      case 2:
        return '🌿';
      case 3:
        return '🪴';
      case 4:
        return '🌸';
      case 5:
      default:
        return '🌳✨';
    }
  }

  String get _treeStageTitle {
    switch (_treeGrowth) {
      case 0:
        return 'Biji Ajaib';
      case 1:
        return 'Bibit Cilik';
      case 2:
        return 'Tunas Segar';
      case 3:
        return 'Pohon Muda';
      case 4:
        return 'Pohon Berbunga';
      case 5:
      default:
        return 'Siap Panen Bintang!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = math.min(540.0, screenSize.width * 0.94);
    final dialogHeight = math.min(650.0, screenSize.height * 0.90);
    final petName = ChildAvatarData.getAvatar(widget.avatarId).name;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: dialogWidth, maxHeight: dialogHeight),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFECFDF5),
                Color(0xFFFEF9C3),
                Color(0xFFFFFFFF),
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFF34D399), width: 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x30059669),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF059669), Color(0xFF10B981)],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: Row(
                  children: [
                    const Text('🏡', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rumah Sahabat $petName',
                            style: GoogleFonts.fredoka(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Rawat sahabatmu & tumbuhkan Pohon Bintang!',
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFD1FAE5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF08A),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '⭐ $_stars',
                        style: GoogleFonts.fredoka(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF854D0E),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(36),
                  child: CircularProgressIndicator(),
                )
              else
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        // Speech Bubble
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFF6EE7B7),
                              width: 1.8,
                            ),
                          ),
                          child: Text(
                            '💬 "$_speechBubble"',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fredoka(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF065F46),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Pet & Magic Tree Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Left: Interactive Pet Avatar Card
                            Expanded(
                              child: GestureDetector(
                                onTap: _petAvatar,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFFFDE047),
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      AnimatedBuilder(
                                        animation: _bounceController,
                                        builder: (context, child) {
                                          final dy = -math.sin(
                                                  _bounceController.value * math.pi) *
                                              12.0;
                                          return Transform.translate(
                                            offset: Offset(0, dy),
                                            child: child,
                                          );
                                        },
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          alignment: Alignment.center,
                                          children: [
                                            ChildAvatarWidget(
                                              avatarId: widget.avatarId,
                                              size: 80,
                                              showGlow: true,
                                            ),
                                            if (_showHearts)
                                              const Positioned(
                                                top: -10,
                                                right: -8,
                                                child: Text('💖',
                                                    style: TextStyle(fontSize: 22)),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Sentuh untuk Elus 🐾',
                                        style: GoogleFonts.fredoka(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFFB45309),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      // Happiness Meter
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '😊 Senang',
                                            style: GoogleFonts.nunito(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF475569),
                                            ),
                                          ),
                                          Text(
                                            '$_happiness%',
                                            style: GoogleFonts.fredoka(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w900,
                                              color: const Color(0xFF16A34A),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: LinearProgressIndicator(
                                          value: _happiness / 100.0,
                                          minHeight: 8,
                                          backgroundColor: const Color(0xFFE2E8F0),
                                          color: const Color(0xFF22C55E),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '🍽️ $_mealsGiven camilan diberi',
                                        style: GoogleFonts.nunito(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Right: Magic Word Tree Card
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF86EFAC),
                                    width: 2,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Pohon Kata Ajaib',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                        color: const Color(0xFF15803D),
                                      ),
                                    ),
                                    Text(
                                      _treeStageEmoji,
                                      style: const TextStyle(fontSize: 44),
                                    ),
                                    Text(
                                      '$_treeStageTitle ($_treeGrowth/5)',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.fredoka(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF166534),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: _treeGrowth >= 5
                                            ? _harvestMagicTree
                                            : _waterMagicTree,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: _treeGrowth >= 5
                                              ? const Color(0xFFF59E0B)
                                              : const Color(0xFF0284C7),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 7,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                        child: Text(
                                          _treeGrowth >= 5
                                              ? '🌟 Panen +10⭐'
                                              : (_hasFreeWaterToday
                                                  ? '💧 Siram (Gratis)'
                                                  : '💧 Siram (2⭐)'),
                                          style: GoogleFonts.fredoka(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (_harvests > 0)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 3),
                                        child: Text(
                                          '🏆 $_harvests kali panen',
                                          style: GoogleFonts.nunito(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: const Color(0xFFB45309),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Healthy Treats Kitchen
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '🍽️ Dapur Camilan Sehat (Tukar Bintang)',
                            style: GoogleFonts.fredoka(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: _treats.map((treat) {
                            final canAfford = _stars >= treat.cost;
                            return GestureDetector(
                              onTap: () => _feedTreat(treat),
                              child: Container(
                                width: 112,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: canAfford
                                      ? Colors.white
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: canAfford
                                        ? const Color(0xFFFDBA74)
                                        : const Color(0xFFCBD5E1),
                                    width: 1.8,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ObjectIllustrationWidget(
                                      illustrationKey: treat.illustrationKey,
                                      size: 38,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      treat.name,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.fredoka(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF1E293B),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: canAfford
                                            ? const Color(0xFFFEF08A)
                                            : const Color(0xFFE2E8F0),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '⭐ ${treat.cost}',
                                        style: GoogleFonts.fredoka(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w900,
                                          color: const Color(0xFF854D0E),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
