import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../widgets/victory_dialog.dart';

class _CrayonColor {
  final String nameId;
  final String nameEn;
  final Color color;

  const _CrayonColor({
    required this.nameId,
    required this.nameEn,
    required this.color,
  });
}

class _ColoringRegion {
  final String id;
  final String label;
  final Path path;

  const _ColoringRegion({
    required this.id,
    required this.label,
    required this.path,
  });
}

class _ColoringTemplate {
  final String id;
  final String title;
  final String emoji;
  final List<_ColoringRegion> Function() buildRegions;
  final void Function(Canvas canvas)? drawDetails;

  const _ColoringTemplate({
    required this.id,
    required this.title,
    required this.emoji,
    required this.buildRegions,
    this.drawDetails,
  });
}

class _BrushStroke {
  final Color color;
  final double width;
  final List<Offset> points;

  _BrushStroke({
    required this.color,
    required this.width,
    required this.points,
  });
}

class ColoringScreen extends StatefulWidget {
  final Function(int stars) onVictory;
  final VoidCallback onBack;

  const ColoringScreen({
    super.key,
    required this.onVictory,
    required this.onBack,
  });

  @override
  State<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends State<ColoringScreen> {
  static const double _logicalWidth = 360.0;
  static const double _logicalHeight = 290.0;

  final AudioService _audio = AudioService();
  final GlobalKey _canvasRepaintKey = GlobalKey();

  static const List<_CrayonColor> _palette = [
    _CrayonColor(nameId: 'Merah', nameEn: 'Red', color: Color(0xFFEF4444)),
    _CrayonColor(nameId: 'Oranye', nameEn: 'Orange', color: Color(0xFFF97316)),
    _CrayonColor(nameId: 'Kuning Cerah', nameEn: 'Yellow', color: Color(0xFFFACC15)),
    _CrayonColor(nameId: 'Hijau Daun', nameEn: 'Green', color: Color(0xFF22C55E)),
    _CrayonColor(nameId: 'Toska', nameEn: 'Teal', color: Color(0xFF14B8A6)),
    _CrayonColor(nameId: 'Biru Langit', nameEn: 'Sky Blue', color: Color(0xFF38BDF8)),
    _CrayonColor(nameId: 'Biru Tua', nameEn: 'Blue', color: Color(0xFF2563EB)),
    _CrayonColor(nameId: 'Ungu Ajaib', nameEn: 'Purple', color: Color(0xFFA855F7)),
    _CrayonColor(nameId: 'Merah Muda', nameEn: 'Pink', color: Color(0xFFEC4899)),
    _CrayonColor(nameId: 'Cokelat', nameEn: 'Brown', color: Color(0xFFB45309)),
    _CrayonColor(nameId: 'Abu-abu', nameEn: 'Gray', color: Color(0xFF94A3B8)),
    _CrayonColor(nameId: 'Putih', nameEn: 'White', color: Color(0xFFFFFFFF)),
  ];

  late final List<_ColoringTemplate> _templates = _buildAllTemplates();
  int _selectedTemplateIndex = 0;
  int _selectedColorIndex = 0;
  bool _isBrushMode = false;
  bool _isBilingualMode = false;
  List<String> _completedTemplates = [];

  final Map<String, Color> _regionColors = {};
  final List<_BrushStroke> _strokes = [];
  bool _hasCelebratedCurrent = false;

  _ColoringTemplate get _currentTemplate => _templates[_selectedTemplateIndex];
  List<_ColoringRegion> get _currentRegions => _currentTemplate.buildRegions();
  _CrayonColor get _selectedCrayon => _palette[_selectedColorIndex];

  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }

  void _loadInitialState() async {
    final completed = await StorageService.getCompletedColorings();
    final bilingual = await StorageService.getBilingualMode();
    if (!mounted) return;
    setState(() {
      _completedTemplates = completed;
      _isBilingualMode = bilingual;
    });
    _audio.speak(
      'Selamat datang di Studio Mewarnai Ajaib! Pilih warna kesukaanmu lalu sentuh bagian gambar untuk mewarnainya!',
    );
  }

  void _selectTemplate(int index) {
    if (index == _selectedTemplateIndex) return;
    HapticFeedback.selectionClick();
    _audio.playSfx('pop');
    setState(() {
      _selectedTemplateIndex = index;
      _regionColors.clear();
      _strokes.clear();
      _hasCelebratedCurrent = false;
    });
    _audio.speak('Ayo kita mewarnai ${_currentTemplate.title}!');
  }

  void _selectColor(int index) {
    HapticFeedback.selectionClick();
    _audio.playSfx('pop');
    setState(() {
      _selectedColorIndex = index;
    });
    final crayon = _palette[index];
    if (_isBilingualMode) {
      _audio.speak('Warna ${crayon.nameId}. ${crayon.nameEn}!');
    } else {
      _audio.speak('Warna ${crayon.nameId}!');
    }
  }

  void _clearCanvas() {
    HapticFeedback.mediumImpact();
    _audio.playSfx('whoosh');
    setState(() {
      _regionColors.clear();
      _strokes.clear();
      _hasCelebratedCurrent = false;
    });
    _audio.speak('Kanvas bersih lagi! Ayo mulai mewarnai dari awal.');
  }

  void _undoBrushStroke() {
    if (_strokes.isEmpty) return;
    HapticFeedback.selectionClick();
    _audio.playSfx('pop');
    setState(() {
      _strokes.removeLast();
    });
  }

  Offset _toLogical(Offset localPos, Size canvasSize) {
    final scaleX = _logicalWidth / canvasSize.width;
    final scaleY = _logicalHeight / canvasSize.height;
    return Offset(localPos.dx * scaleX, localPos.dy * scaleY);
  }

  void _handleCanvasTap(Offset localPos, Size canvasSize) {
    if (_isBrushMode) return;
    final pt = _toLogical(localPos, canvasSize);
    final regions = _currentRegions;

    // Reverse iterate so topmost (smallest/foreground) regions are hit first!
    for (int i = regions.length - 1; i >= 0; i--) {
      final region = regions[i];
      if (region.path.contains(pt)) {
        HapticFeedback.selectionClick();
        _audio.playSfx('pop');
        setState(() {
          _regionColors[region.id] = _selectedCrayon.color;
        });

        final crayon = _selectedCrayon;
        if (_isBilingualMode) {
          _audio.speak('${region.label} warna ${crayon.nameId}, ${crayon.nameEn}!');
        } else {
          _audio.speak('${region.label} warna ${crayon.nameId}!');
        }

        // Check if every region is now colored!
        if (!_hasCelebratedCurrent && _regionColors.length >= regions.length) {
          _finishArtwork();
        }
        return;
      }
    }
  }

  void _handlePanStart(DragStartDetails details, Size canvasSize) {
    if (!_isBrushMode) return;
    final pt = _toLogical(details.localPosition, canvasSize);
    setState(() {
      _strokes.add(
        _BrushStroke(
          color: _selectedCrayon.color,
          width: 11.0,
          points: [pt],
        ),
      );
    });
  }

  void _handlePanUpdate(DragUpdateDetails details, Size canvasSize) {
    if (!_isBrushMode || _strokes.isEmpty) return;
    final pt = _toLogical(details.localPosition, canvasSize);
    setState(() {
      _strokes.last.points.add(pt);
    });
  }

  void _finishArtwork() async {
    if (_regionColors.isEmpty && _strokes.isEmpty) {
      _audio.speak('Ayo warnai gambarnya dulu sebelum disimpan ya!');
      return;
    }

    _hasCelebratedCurrent = true;
    HapticFeedback.heavyImpact();
    _audio.playSfx('star');

    final updated = await StorageService.markColoringCompleted(_currentTemplate.id);
    await StorageService.updateDailyMissionProgress('coloring', 1);
    await StorageService.addTrophy('coloring_artist');
    if (updated.length >= 3) {
      await StorageService.addTrophy('coloring_master');
    }

    if (!mounted) return;
    setState(() {
      _completedTemplates = updated;
    });

    widget.onVictory(5);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => VictoryDialog(
        title: 'Karya Pelukis Hebat!',
        subtitle:
            '${_currentTemplate.title} terlihat indah sekali! Kamu dapat +5 Bintang! (${updated.length}/${_templates.length} karya selesai)',
        rewardStars: 5,
        onNext: () {
          Navigator.of(context).pop();
          final nextIdx = (_selectedTemplateIndex + 1) % _templates.length;
          _selectTemplate(nextIdx);
        },
      ),
    );
  }

  Future<void> _captureArtworkSnapshot() async {
    HapticFeedback.mediumImpact();
    _audio.playSfx('sparkle');
    try {
      final boundary = _canvasRepaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final pngBytes = byteData.buffer.asUint8List();
      if (!mounted) return;

      _audio.speak('Cekrek! Lukisan ${_currentTemplate.title} berhasil dipotret dengan indah!');

      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 460),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFF472B6), width: 3),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '🖼️ Potret Karya: ${_currentTemplate.title}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF9D174D),
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
                    ),
                    child: Image.memory(pngBytes, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Karya siap di-screenshot untuk dibagikan ke Ayah & Bunda!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEC4899),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                  ),
                  child: Text(
                    'Lanjut Mewarnai 🎨',
                    style: GoogleFonts.fredoka(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      _audio.speak('Wah, coba potret lagi ya!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 600;
    final regions = _currentRegions;
    final coloredCount = _regionColors.length;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFDF2F8),
            Color(0xFFFEF3C7),
            Color(0xFFE0F2FE),
          ],
        ),
      ),
      child: Column(
        children: [
          // 1. Top Toolbar
          Padding(
            padding: EdgeInsets.fromLTRB(
              isCompact ? 10 : 16,
              6,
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
                        color: const Color(0xFFF9A8D4),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color: Color(0xFFBE185D),
                        ),
                        if (!isCompact) ...[
                          const SizedBox(width: 4),
                          Text(
                            'Peta',
                            style: GoogleFonts.fredoka(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFBE185D),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Mode Switcher (Fill vs Brush)
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFFBCFE8),
                            width: 1.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildToolTab(
                              label: '🪣 Isi Warna',
                              isActive: !_isBrushMode,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _audio.playSfx('pop');
                                setState(() => _isBrushMode = false);
                              },
                            ),
                            _buildToolTab(
                              label: '🖌️ Kuas Bebas',
                              isActive: _isBrushMode,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _audio.playSfx('pop');
                                setState(() => _isBrushMode = true);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Action Buttons (Undo, Clear, Capture, Finish)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isBrushMode && _strokes.isNotEmpty) ...[
                        _buildMiniActionBtn(
                          icon: '↩️',
                          bg: const Color(0xFFFEF3C7),
                          border: const Color(0xFFF59E0B),
                          onTap: _undoBrushStroke,
                        ),
                        const SizedBox(width: 4),
                      ],
                      _buildMiniActionBtn(
                        icon: '🧹',
                        bg: const Color(0xFFFEE2E2),
                        border: const Color(0xFFF87171),
                        onTap: _clearCanvas,
                      ),
                      const SizedBox(width: 4),
                      _buildMiniActionBtn(
                        icon: '📸',
                        bg: const Color(0xFFE0F2FE),
                        border: const Color(0xFF38BDF8),
                        onTap: _captureArtworkSnapshot,
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: _finishArtwork,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF10B981), Color(0xFF059669)],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '✨ Selesai',
                            style: GoogleFonts.fredoka(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. Template Selector Strip
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              itemCount: _templates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final tpl = _templates[idx];
                final isSelected = idx == _selectedTemplateIndex;
                final isDone = _completedTemplates.contains(tpl.id);
                return GestureDetector(
                  onTap: () => _selectTemplate(idx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFEC4899)
                          : Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFFBE185D)
                            : (isDone
                                ? const Color(0xFF34D399)
                                : const Color(0xFFE2E8F0)),
                        width: isSelected ? 2 : 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(tpl.emoji, style: const TextStyle(fontSize: 15)),
                        const SizedBox(width: 5),
                        Text(
                          tpl.title,
                          style: GoogleFonts.fredoka(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF334155),
                          ),
                        ),
                        if (isDone) ...[
                          const SizedBox(width: 4),
                          const Text('⭐', style: TextStyle(fontSize: 11)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 3. Interactive Coloring Canvas
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 12 : 24,
                vertical: 6,
              ),
              child: Center(
                child: AspectRatio(
                  aspectRatio: _logicalWidth / _logicalHeight,
                  child: RepaintBoundary(
                    key: _canvasRepaintKey,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: const Color(0xFFF472B6),
                          width: 3,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1E000000),
                            blurRadius: 14,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(23),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final canvasSize = Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            );
                            return Stack(
                              children: [
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTapUp: (details) => _handleCanvasTap(
                                    details.localPosition,
                                    canvasSize,
                                  ),
                                  onPanStart: (details) =>
                                      _handlePanStart(details, canvasSize),
                                  onPanUpdate: (details) =>
                                      _handlePanUpdate(details, canvasSize),
                                  child: CustomPaint(
                                    size: canvasSize,
                                    painter: _ColoringCanvasPainter(
                                      logicalSize: const Size(
                                        _logicalWidth,
                                        _logicalHeight,
                                      ),
                                      regions: regions,
                                      regionColors: _regionColors,
                                      strokes: _strokes,
                                      drawDetails: _currentTemplate.drawDetails,
                                    ),
                                  ),
                                ),
                                // Subtle progress pill
                                Positioned(
                                  top: 8,
                                  left: 10,
                                  child: IgnorePointer(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFDF2F8)
                                            .withValues(alpha: 0.92),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(0xFFFBCFE8),
                                        ),
                                      ),
                                      child: Text(
                                        '🎨 $coloredCount / ${regions.length} Bagian',
                                        style: GoogleFonts.fredoka(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFFBE185D),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 4. Bottom Crayon Palette Bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 10,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _selectedCrayon.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF334155),
                          width: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _isBilingualMode
                          ? 'Krayon: ${_selectedCrayon.nameId} (${_selectedCrayon.nameEn})'
                          : 'Krayon: ${_selectedCrayon.nameId}',
                      style: GoogleFonts.fredoka(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_palette.length, (i) {
                      final item = _palette[i];
                      final isSelected = i == _selectedColorIndex;
                      return GestureDetector(
                        onTap: () => _selectColor(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isSelected ? 42 : 34,
                          height: isSelected ? 42 : 34,
                          decoration: BoxDecoration(
                            color: item.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF0F172A)
                                  : const Color(0xFFCBD5E1),
                              width: isSelected ? 3.2 : 1.8,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: item.color.withValues(alpha: 0.5),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : null,
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: item.color == Colors.white ||
                                          item.color == const Color(0xFFFACC15)
                                      ? const Color(0xFF0F172A)
                                      : Colors.white,
                                )
                              : null,
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolTab({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFEC4899) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: GoogleFonts.fredoka(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniActionBtn({
    required String icon,
    required Color bg,
    required Color border,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Text(icon, style: const TextStyle(fontSize: 15)),
      ),
    );
  }

  // ==============================================================
  // 6 ORIGINAL MULTI-REGION VECTOR TEMPLATES (360 x 290 LOGICAL)
  // ==============================================================
  static List<_ColoringTemplate> _buildAllTemplates() {
    return [
      // 1. RUMAH AJAIB
      _ColoringTemplate(
        id: 'rumah',
        title: 'Rumah Ajaib',
        emoji: '🏠',
        buildRegions: () => [
          _ColoringRegion(
            id: 'grass',
            label: 'Rumput Taman',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(20, 228, 320, 44),
                const Radius.circular(16),
              )),
          ),
          _ColoringRegion(
            id: 'sun',
            label: 'Matahari',
            path: Path()..addOval(const Rect.fromLTWH(272, 26, 54, 54)),
          ),
          _ColoringRegion(
            id: 'chimney',
            label: 'Cerobong Asap',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(224, 54, 28, 52),
                const Radius.circular(6),
              )),
          ),
          _ColoringRegion(
            id: 'wall',
            label: 'Dinding Rumah',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(96, 134, 168, 102),
                const Radius.circular(8),
              )),
          ),
          _ColoringRegion(
            id: 'roof',
            label: 'Atap Rumah',
            path: Path()
              ..moveTo(180, 46)
              ..lineTo(74, 138)
              ..lineTo(286, 138)
              ..close(),
          ),
          _ColoringRegion(
            id: 'door',
            label: 'Pintu Rumah',
            path: Path()
              ..addRRect(RRect.fromRectAndCorners(
                const Rect.fromLTWH(156, 174, 48, 62),
                topLeft: const Radius.circular(24),
                topRight: const Radius.circular(24),
              )),
          ),
          _ColoringRegion(
            id: 'window_l',
            label: 'Jendela Kiri',
            path: Path()..addOval(const Rect.fromLTWH(112, 160, 32, 32)),
          ),
          _ColoringRegion(
            id: 'window_r',
            label: 'Jendela Kanan',
            path: Path()..addOval(const Rect.fromLTWH(216, 160, 32, 32)),
          ),
        ],
        drawDetails: (canvas) {
          final p = Paint()
            ..color = const Color(0xFF1E293B)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5;
          // Door knob
          canvas.drawCircle(
            const Offset(194, 206),
            3.5,
            Paint()..color = const Color(0xFF1E293B),
          );
          // Window crossbars
          canvas.drawLine(const Offset(128, 160), const Offset(128, 192), p);
          canvas.drawLine(const Offset(112, 176), const Offset(144, 176), p);
          canvas.drawLine(const Offset(232, 160), const Offset(232, 192), p);
          canvas.drawLine(const Offset(216, 176), const Offset(248, 176), p);
        },
      ),

      // 2. BUNGA PELANGI
      _ColoringTemplate(
        id: 'bunga',
        title: 'Bunga Pelangi',
        emoji: '🌸',
        buildRegions: () {
          final List<_ColoringRegion> list = [
            _ColoringRegion(
              id: 'stem',
              label: 'Batang Bunga',
              path: Path()
                ..addRRect(RRect.fromRectAndRadius(
                  const Rect.fromLTWH(172, 148, 16, 76),
                  const Radius.circular(6),
                )),
            ),
            _ColoringRegion(
              id: 'leaf_l',
              label: 'Daun Kiri',
              path: Path()
                ..moveTo(172, 188)
                ..quadraticBezierTo(122, 164, 118, 192)
                ..quadraticBezierTo(136, 214, 172, 198)
                ..close(),
            ),
            _ColoringRegion(
              id: 'leaf_r',
              label: 'Daun Kanan',
              path: Path()
                ..moveTo(188, 182)
                ..quadraticBezierTo(238, 158, 242, 186)
                ..quadraticBezierTo(224, 208, 188, 192)
                ..close(),
            ),
            _ColoringRegion(
              id: 'pot',
              label: 'Pot Bunga',
              path: Path()
                ..moveTo(132, 218)
                ..lineTo(228, 218)
                ..lineTo(214, 268)
                ..lineTo(146, 268)
                ..close(),
            ),
          ];

          // 6 distinct flower petals around center (180, 108)
          const cx = 180.0;
          const cy = 108.0;
          for (int i = 0; i < 6; i++) {
            final angle = (i * math.pi / 3) - math.pi / 2;
            final px = cx + math.cos(angle) * 44;
            final py = cy + math.sin(angle) * 44;
            list.add(
              _ColoringRegion(
                id: 'petal_$i',
                label: 'Kelopak ${i + 1}',
                path: Path()
                  ..addOval(Rect.fromCircle(center: Offset(px, py), radius: 26)),
              ),
            );
          }

          list.add(
            _ColoringRegion(
              id: 'center',
              label: 'Inti Bunga',
              path: Path()
                ..addOval(Rect.fromCircle(center: const Offset(cx, cy), radius: 28)),
            ),
          );
          return list;
        },
        drawDetails: (canvas) {
          final eyePaint = Paint()..color = const Color(0xFF1E293B);
          canvas.drawCircle(const Offset(171, 103), 3.2, eyePaint);
          canvas.drawCircle(const Offset(189, 103), 3.2, eyePaint);
          final smile = Paint()
            ..color = const Color(0xFF1E293B)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round;
          canvas.drawArc(
            const Rect.fromLTWH(168, 106, 24, 16),
            0.2,
            math.pi - 0.4,
            false,
            smile,
          );
        },
      ),

      // 3. IKAN TROPIS
      _ColoringTemplate(
        id: 'ikan',
        title: 'Ikan Tropis',
        emoji: '🐟',
        buildRegions: () => [
          _ColoringRegion(
            id: 'tail',
            label: 'Ekor Ikan',
            path: Path()
              ..moveTo(234, 148)
              ..lineTo(316, 94)
              ..quadraticBezierTo(298, 148, 316, 202)
              ..close(),
          ),
          _ColoringRegion(
            id: 'fin_top',
            label: 'Sirip Atas',
            path: Path()
              ..moveTo(132, 98)
              ..quadraticBezierTo(182, 42, 224, 104)
              ..close(),
          ),
          _ColoringRegion(
            id: 'fin_bottom',
            label: 'Sirip Bawah',
            path: Path()
              ..moveTo(148, 198)
              ..quadraticBezierTo(186, 248, 220, 194)
              ..close(),
          ),
          _ColoringRegion(
            id: 'body',
            label: 'Tubuh Ikan',
            path: Path()..addOval(const Rect.fromLTWH(78, 86, 174, 124)),
          ),
          _ColoringRegion(
            id: 'stripe1',
            label: 'Garis Pertama',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(146, 98, 22, 100),
                const Radius.circular(11),
              )),
          ),
          _ColoringRegion(
            id: 'stripe2',
            label: 'Garis Kedua',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(184, 102, 22, 92),
                const Radius.circular(11),
              )),
          ),
          _ColoringRegion(
            id: 'bubble1',
            label: 'Gelembung Besar',
            path: Path()..addOval(const Rect.fromLTWH(34, 62, 30, 30)),
          ),
          _ColoringRegion(
            id: 'bubble2',
            label: 'Gelembung Kecil',
            path: Path()..addOval(const Rect.fromLTWH(46, 104, 20, 20)),
          ),
        ],
        drawDetails: (canvas) {
          canvas.drawCircle(
            const Offset(112, 134),
            8,
            Paint()..color = Colors.white,
          );
          canvas.drawCircle(
            const Offset(110, 134),
            4.5,
            Paint()..color = const Color(0xFF0F172A),
          );
          final smile = Paint()
            ..color = const Color(0xFF0F172A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round;
          canvas.drawArc(
            const Rect.fromLTWH(82, 150, 26, 18),
            0.2,
            2.2,
            false,
            smile,
          );
        },
      ),

      // 4. PESAWAT TERBANG
      _ColoringTemplate(
        id: 'pesawat',
        title: 'Pesawat Ajaib',
        emoji: '✈️',
        buildRegions: () => [
          _ColoringRegion(
            id: 'cloud',
            label: 'Awan Putih',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(24, 214, 114, 42),
                const Radius.circular(21),
              )),
          ),
          _ColoringRegion(
            id: 'tail_fin',
            label: 'Ekor Pesawat',
            path: Path()
              ..moveTo(82, 134)
              ..lineTo(54, 72)
              ..lineTo(96, 72)
              ..lineTo(126, 134)
              ..close(),
          ),
          _ColoringRegion(
            id: 'wing_top',
            label: 'Sayap Atas',
            path: Path()
              ..moveTo(164, 126)
              ..lineTo(192, 54)
              ..lineTo(234, 54)
              ..lineTo(212, 126)
              ..close(),
          ),
          _ColoringRegion(
            id: 'wing_bottom',
            label: 'Sayap Bawah',
            path: Path()
              ..moveTo(164, 174)
              ..lineTo(192, 246)
              ..lineTo(234, 246)
              ..lineTo(212, 174)
              ..close(),
          ),
          _ColoringRegion(
            id: 'fuselage',
            label: 'Badan Pesawat',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(76, 120, 224, 60),
                const Radius.circular(30),
              )),
          ),
          _ColoringRegion(
            id: 'cockpit',
            label: 'Kaca Kokpit',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(234, 130, 48, 28),
                const Radius.circular(14),
              )),
          ),
          _ColoringRegion(
            id: 'window1',
            label: 'Jendela Satu',
            path: Path()..addOval(const Rect.fromLTWH(134, 138, 24, 24)),
          ),
          _ColoringRegion(
            id: 'window2',
            label: 'Jendela Dua',
            path: Path()..addOval(const Rect.fromLTWH(174, 138, 24, 24)),
          ),
        ],
      ),

      // 5. KUCING MIKO
      _ColoringTemplate(
        id: 'kucing',
        title: 'Kucing Miko',
        emoji: '🐱',
        buildRegions: () => [
          _ColoringRegion(
            id: 'tail',
            label: 'Ekor Miko',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(232, 178, 72, 24),
                const Radius.circular(12),
              )),
          ),
          _ColoringRegion(
            id: 'body',
            label: 'Badan Miko',
            path: Path()..addOval(const Rect.fromLTWH(112, 152, 136, 114)),
          ),
          _ColoringRegion(
            id: 'belly',
            label: 'Perut Miko',
            path: Path()..addOval(const Rect.fromLTWH(142, 180, 76, 72)),
          ),
          _ColoringRegion(
            id: 'ear_l',
            label: 'Telinga Kiri',
            path: Path()
              ..moveTo(116, 98)
              ..lineTo(104, 40)
              ..lineTo(156, 72)
              ..close(),
          ),
          _ColoringRegion(
            id: 'ear_r',
            label: 'Telinga Kanan',
            path: Path()
              ..moveTo(244, 98)
              ..lineTo(256, 40)
              ..lineTo(204, 72)
              ..close(),
          ),
          _ColoringRegion(
            id: 'head',
            label: 'Kepala Miko',
            path: Path()..addOval(const Rect.fromLTWH(110, 64, 140, 108)),
          ),
          _ColoringRegion(
            id: 'collar',
            label: 'Syal Miko',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(132, 158, 96, 22),
                const Radius.circular(11),
              )),
          ),
        ],
        drawDetails: (canvas) {
          final dark = Paint()..color = const Color(0xFF0F172A);
          canvas.drawCircle(const Offset(154, 112), 6, dark);
          canvas.drawCircle(const Offset(206, 112), 6, dark);
          canvas.drawCircle(const Offset(180, 128), 5, Paint()..color = const Color(0xFFF43F5E));
          final line = Paint()
            ..color = const Color(0xFF0F172A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round;
          // Whiskers
          canvas.drawLine(const Offset(118, 122), const Offset(92, 118), line);
          canvas.drawLine(const Offset(118, 134), const Offset(92, 138), line);
          canvas.drawLine(const Offset(242, 122), const Offset(268, 118), line);
          canvas.drawLine(const Offset(242, 134), const Offset(268, 138), line);
        },
      ),

      // 6. ROKET ANGKASA
      _ColoringTemplate(
        id: 'roket',
        title: 'Roket Angkasa',
        emoji: '🚀',
        buildRegions: () => [
          _ColoringRegion(
            id: 'star_l',
            label: 'Bintang Kiri',
            path: _createStarPath(const Offset(66, 74), 24),
          ),
          _ColoringRegion(
            id: 'star_r',
            label: 'Bintang Kanan',
            path: _createStarPath(const Offset(294, 88), 22),
          ),
          _ColoringRegion(
            id: 'flame',
            label: 'Api Roket',
            path: Path()
              ..moveTo(154, 214)
              ..lineTo(180, 274)
              ..lineTo(206, 214)
              ..close(),
          ),
          _ColoringRegion(
            id: 'fin_l',
            label: 'Sayap Kiri',
            path: Path()
              ..moveTo(138, 156)
              ..lineTo(94, 222)
              ..lineTo(140, 212)
              ..close(),
          ),
          _ColoringRegion(
            id: 'fin_r',
            label: 'Sayap Kanan',
            path: Path()
              ..moveTo(222, 156)
              ..lineTo(266, 222)
              ..lineTo(220, 212)
              ..close(),
          ),
          _ColoringRegion(
            id: 'body',
            label: 'Badan Roket',
            path: Path()
              ..addRRect(RRect.fromRectAndRadius(
                const Rect.fromLTWH(136, 88, 88, 130),
                const Radius.circular(20),
              )),
          ),
          _ColoringRegion(
            id: 'nose',
            label: 'Ujung Roket',
            path: Path()
              ..moveTo(180, 24)
              ..lineTo(136, 94)
              ..lineTo(224, 94)
              ..close(),
          ),
          _ColoringRegion(
            id: 'window',
            label: 'Jendela Roket',
            path: Path()..addOval(const Rect.fromLTWH(156, 116, 48, 48)),
          ),
        ],
      ),
    ];
  }

  static Path _createStarPath(Offset center, double radius) {
    final path = Path();
    final innerRadius = radius * 0.48;
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? radius : innerRadius;
      final angle = (i * math.pi / 5) - math.pi / 2;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }
}

class _ColoringCanvasPainter extends CustomPainter {
  final Size logicalSize;
  final List<_ColoringRegion> regions;
  final Map<String, Color> regionColors;
  final List<_BrushStroke> strokes;
  final void Function(Canvas canvas)? drawDetails;

  _ColoringCanvasPainter({
    required this.logicalSize,
    required this.regions,
    required this.regionColors,
    required this.strokes,
    this.drawDetails,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / logicalSize.width;
    final sy = size.height / logicalSize.height;

    canvas.save();
    canvas.scale(sx, sy);

    // 1. Draw fillable vector regions
    for (final region in regions) {
      final fillColor = regionColors[region.id] ?? const Color(0xFFF8FAFC);
      final fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill;
      canvas.drawPath(region.path, fillPaint);

      final outlinePaint = Paint()
        ..color = const Color(0xFF1E293B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(region.path, outlinePaint);
    }

    // 2. Draw decorative character details (eyes, smile, crossbars)
    drawDetails?.call(canvas);

    // 3. Draw freehand brush strokes
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final p = Paint()
        ..color = stroke.color.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (stroke.points.length == 1) {
        canvas.drawCircle(
          stroke.points.first,
          stroke.width / 2,
          Paint()..color = stroke.color.withValues(alpha: 0.85),
        );
      } else {
        final path = Path()
          ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
        for (int i = 1; i < stroke.points.length; i++) {
          path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
        }
        canvas.drawPath(path, p);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ColoringCanvasPainter oldDelegate) => true;
}
