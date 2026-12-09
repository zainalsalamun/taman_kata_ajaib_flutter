import 'dart:math';
import 'package:flutter/material.dart';

class LetterTracingData {
  final String letter;
  final String word;
  final String illustrationKey;
  final String hint;
  final List<Offset> guidePoints;

  LetterTracingData({
    required this.letter,
    required this.word,
    required this.illustrationKey,
    required this.hint,
    required this.guidePoints,
  });
}

class TrainWordData {
  final String word;
  final List<String> syllables;
  final String illustrationKey;
  final List<String> choices;

  TrainWordData({
    required this.word,
    required this.syllables,
    required this.illustrationKey,
    required this.choices,
  });
}

class BalloonWordData {
  final String target;
  final String illustrationKey;
  final List<String> choices;

  BalloonWordData({
    required this.target,
    required this.illustrationKey,
    required this.choices,
  });
}

class QuizQuestionData {
  final String question;
  final String answerKey;
  final String answerName;
  final List<String> choices;

  QuizQuestionData({
    required this.question,
    required this.answerKey,
    required this.answerName,
    required this.choices,
  });
}

class MazeWordData {
  final String word;
  final String illustrationKey;
  final List<String> sequence;
  final int rows;
  final int cols;
  final List<List<int>> grid;
  final Point<int> startPos;
  final Point<int> goalPos;
  final List<Point<int>> itemPositions;
  final List<Point<int>> bonusStars;

  const MazeWordData({
    required this.word,
    required this.illustrationKey,
    required this.sequence,
    required this.rows,
    required this.cols,
    required this.grid,
    required this.startPos,
    required this.goalPos,
    required this.itemPositions,
    this.bonusStars = const [],
  });
}

class CountingQuestionData {
  final String type; // 'count', 'add', 'subtract'
  final String prompt;
  final String itemLabel;
  final String illustrationKey;
  final int firstCount;
  final int secondCount;
  final int answer;
  final List<int> choices;

  const CountingQuestionData({
    required this.type,
    required this.prompt,
    required this.itemLabel,
    required this.illustrationKey,
    required this.firstCount,
    this.secondCount = 0,
    required this.answer,
    required this.choices,
  });
}

class LogicQuestionData {
  final String type; // 'pattern', 'sort', 'compare'
  final String prompt;
  final List<String> sequenceKeys;
  final String itemKey;
  final String itemLabel;
  final String leftKey;
  final int leftCount;
  final String rightKey;
  final int rightCount;
  final String answer;
  final List<String> choices;

  const LogicQuestionData({
    required this.type,
    required this.prompt,
    this.sequenceKeys = const [],
    this.itemKey = '',
    this.itemLabel = '',
    this.leftKey = '',
    this.leftCount = 0,
    this.rightKey = '',
    this.rightCount = 0,
    required this.answer,
    required this.choices,
  });
}

class StickerItemData {
  final String id;
  final String name;
  final String illustrationKey;
  final int cost;
  final String description;
  final String soundQuote;
  final String sfx;

  StickerItemData({
    required this.id,
    required this.name,
    required this.illustrationKey,
    required this.cost,
    required this.description,
    this.soundQuote = '',
    this.sfx = 'ding',
  });
}

class PlacedSticker {
  final String uniqueId;
  final String stickerId;
  double x; // 0.0 to 1.0 (relative canvas coordinates)
  double y; // 0.0 to 1.0 (relative canvas coordinates)
  double scale;

  PlacedSticker({
    required this.uniqueId,
    required this.stickerId,
    required this.x,
    required this.y,
    this.scale = 1.0,
  });

  Map<String, dynamic> toJson() => {
    'uniqueId': uniqueId,
    'stickerId': stickerId,
    'x': x,
    'y': y,
    'scale': scale,
  };

  factory PlacedSticker.fromJson(Map<String, dynamic> json) => PlacedSticker(
    uniqueId: json['uniqueId'] as String,
    stickerId: json['stickerId'] as String,
    x: (json['x'] as num).toDouble(),
    y: (json['y'] as num).toDouble(),
    scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
  );
}

class GameRepository {
  static final List<LetterTracingData> letters = [
    LetterTracingData(
      letter: 'A',
      word: 'APEL',
      illustrationKey: 'apel',
      hint: 'Tarik garis miring ke kiri, ke kanan, lalu garis tengah!',
      guidePoints: [
        const Offset(160, 60),
        const Offset(95, 285),
        const Offset(160, 60),
        const Offset(225, 285),
        const Offset(125, 195),
        const Offset(195, 195),
      ],
    ),
    LetterTracingData(
      letter: 'B',
      word: 'BALON',
      illustrationKey: 'balon',
      hint: 'Tarik garis tegak lurus, lalu buat 2 lengkungan perut!',
      guidePoints: [
        const Offset(110, 60),
        const Offset(110, 175),
        const Offset(110, 285),
        const Offset(175, 75),
        const Offset(215, 115),
        const Offset(120, 175),
        const Offset(180, 185),
        const Offset(225, 230),
        const Offset(120, 285),
      ],
    ),
    LetterTracingData(
      letter: 'C',
      word: 'CERI',
      illustrationKey: 'ceri',
      hint: 'Putar setengah lingkaran besar terbuka ke arah kanan!',
      guidePoints: [
        const Offset(235, 95),
        const Offset(160, 55),
        const Offset(100, 170),
        const Offset(160, 285),
        const Offset(235, 250),
      ],
    ),
    LetterTracingData(
      letter: 'D',
      word: 'DOMBA',
      illustrationKey: 'domba',
      hint: 'Garis tegak lurus, lalu satu perut melengkung besar!',
      guidePoints: [
        const Offset(110, 60),
        const Offset(110, 175),
        const Offset(110, 285),
        const Offset(180, 75),
        const Offset(230, 170),
        const Offset(180, 275),
        const Offset(110, 285),
      ],
    ),
    LetterTracingData(
      letter: 'E',
      word: 'ELANG',
      illustrationKey: 'elang',
      hint: 'Garis tegak, lalu tiga garis mendatar: atas, tengah, bawah!',
      guidePoints: [
        const Offset(110, 60),
        const Offset(110, 175),
        const Offset(110, 285),
        const Offset(220, 60),
        const Offset(190, 175),
        const Offset(220, 285),
      ],
    ),
    LetterTracingData(
      letter: 'F',
      word: 'FOTO',
      illustrationKey: 'foto',
      hint: 'Garis tegak lurus, lalu dua garis mendatar di atas dan tengah!',
      guidePoints: [
        const Offset(110, 60),
        const Offset(110, 175),
        const Offset(110, 285),
        const Offset(220, 60),
        const Offset(190, 175),
      ],
    ),
    LetterTracingData(
      letter: 'G',
      word: 'GAJAH',
      illustrationKey: 'gajah',
      hint: 'Putar melengkung seperti huruf C, lalu beri garis masuk!',
      guidePoints: [
        const Offset(235, 95),
        const Offset(160, 55),
        const Offset(100, 170),
        const Offset(160, 285),
        const Offset(230, 250),
        const Offset(230, 180),
        const Offset(180, 180),
      ],
    ),
    LetterTracingData(
      letter: 'H',
      word: 'HARIMAU',
      illustrationKey: 'harimau',
      hint: 'Dua tiang tegak lurus, lalu hubungkan jembatan di tengah!',
      guidePoints: [
        const Offset(105, 60),
        const Offset(105, 285),
        const Offset(215, 60),
        const Offset(215, 285),
        const Offset(105, 170),
        const Offset(215, 170),
      ],
    ),
    LetterTracingData(
      letter: 'I',
      word: 'IKAN',
      illustrationKey: 'ikan',
      hint: 'Tarik satu garis lurus dari atas ke bawah!',
      guidePoints: [
        const Offset(160, 60),
        const Offset(160, 135),
        const Offset(160, 210),
        const Offset(160, 285),
      ],
    ),
    LetterTracingData(
      letter: 'J',
      word: 'JERUK',
      illustrationKey: 'jeruk',
      hint: 'Tarik garis ke bawah lalu lengkungkan ke kiri seperti pancing!',
      guidePoints: [
        const Offset(200, 60),
        const Offset(200, 200),
        const Offset(175, 275),
        const Offset(115, 250),
      ],
    ),
    LetterTracingData(
      letter: 'K',
      word: 'KUDA',
      illustrationKey: 'kuda',
      hint: 'Garis tegak lurus, satu tangan ke atas, satu kaki ke bawah!',
      guidePoints: [
        const Offset(110, 60),
        const Offset(110, 170),
        const Offset(110, 285),
        const Offset(220, 60),
        const Offset(120, 170),
        const Offset(220, 285),
      ],
    ),
    LetterTracingData(
      letter: 'L',
      word: 'LEMON',
      illustrationKey: 'lemon',
      hint: 'Garis tegak dari atas ke bawah, lalu belok ke kanan!',
      guidePoints: [
        const Offset(110, 60),
        const Offset(110, 170),
        const Offset(110, 285),
        const Offset(170, 285),
        const Offset(225, 285),
      ],
    ),
    LetterTracingData(
      letter: 'M',
      word: 'MOBIL',
      illustrationKey: 'mobil',
      hint: 'Dua gunung kembar! Naik, turun ke lembah, naik, lalu turun!',
      guidePoints: [
        const Offset(95, 285),
        const Offset(95, 60),
        const Offset(160, 200),
        const Offset(225, 60),
        const Offset(225, 285),
      ],
    ),
    LetterTracingData(
      letter: 'N',
      word: 'NANAS',
      illustrationKey: 'nanas',
      hint: 'Tiang kiri ke atas, miring ke kanan, lalu tiang tegak!',
      guidePoints: [
        const Offset(105, 285),
        const Offset(105, 60),
        const Offset(215, 285),
        const Offset(215, 60),
      ],
    ),
    LetterTracingData(
      letter: 'O',
      word: 'OBAT',
      illustrationKey: 'obat',
      hint: 'Putar lingkaran bulat utuh seperti roda atau donat!',
      guidePoints: [
        const Offset(160, 55),
        const Offset(95, 170),
        const Offset(160, 285),
        const Offset(225, 170),
      ],
    ),
    LetterTracingData(
      letter: 'P',
      word: 'PISANG',
      illustrationKey: 'pisang',
      hint: 'Garis tegak lurus, lalu satu kepala melengkung di atas!',
      guidePoints: [
        const Offset(110, 60),
        const Offset(110, 170),
        const Offset(110, 285),
        const Offset(175, 60),
        const Offset(220, 115),
        const Offset(120, 170),
      ],
    ),
    LetterTracingData(
      letter: 'Q',
      word: 'QURAN',
      illustrationKey: 'buku',
      hint: 'Buat lingkaran bulat O, lalu beri ekor miring di kanan bawah!',
      guidePoints: [
        const Offset(160, 55),
        const Offset(95, 170),
        const Offset(160, 285),
        const Offset(225, 170),
        const Offset(190, 240),
        const Offset(245, 285),
      ],
    ),
    LetterTracingData(
      letter: 'R',
      word: 'ROTI',
      illustrationKey: 'roti',
      hint: 'Garis tegak lurus, kepala melengkung, lalu kaki miring ke bawah!',
      guidePoints: [
        const Offset(110, 60),
        const Offset(110, 170),
        const Offset(110, 285),
        const Offset(175, 60),
        const Offset(220, 115),
        const Offset(120, 170),
        const Offset(220, 285),
      ],
    ),
    LetterTracingData(
      letter: 'S',
      word: 'SAPI',
      illustrationKey: 'sapi',
      hint: 'Liuk-liuk melengkung indah seperti ombak laut!',
      guidePoints: [
        const Offset(225, 95),
        const Offset(160, 55),
        const Offset(105, 115),
        const Offset(160, 170),
        const Offset(215, 225),
        const Offset(160, 285),
        const Offset(105, 255),
      ],
    ),
    LetterTracingData(
      letter: 'T',
      word: 'TOPI',
      illustrationKey: 'topi',
      hint: 'Buat atap mendatar di atas, lalu tiang tegak di tengahnya!',
      guidePoints: [
        const Offset(95, 60),
        const Offset(160, 60),
        const Offset(225, 60),
        const Offset(160, 170),
        const Offset(160, 285),
      ],
    ),
    LetterTracingData(
      letter: 'U',
      word: 'UDANG',
      illustrationKey: 'udang',
      hint: 'Meluncur ke bawah, lengkungkan di dasar, lalu naik ke atas!',
      guidePoints: [
        const Offset(105, 60),
        const Offset(105, 210),
        const Offset(160, 285),
        const Offset(215, 210),
        const Offset(215, 60),
      ],
    ),
    LetterTracingData(
      letter: 'V',
      word: 'VAS',
      illustrationKey: 'vas',
      hint: 'Garis miring turun bertemu di satu titik, lalu miring naik!',
      guidePoints: [
        const Offset(95, 60),
        const Offset(160, 285),
        const Offset(225, 60),
      ],
    ),
    LetterTracingData(
      letter: 'W',
      word: 'WORTEL',
      illustrationKey: 'wortel',
      hint: 'Dua lembah berdampingan! Turun, naik ke puncak, turun, lalu naik!',
      guidePoints: [
        const Offset(85, 60),
        const Offset(115, 285),
        const Offset(160, 130),
        const Offset(205, 285),
        const Offset(235, 60),
      ],
    ),
    LetterTracingData(
      letter: 'X',
      word: 'XILOFON',
      illustrationKey: 'xilofon',
      hint: 'Dua garis miring menyilang tepat di tengah-tengah!',
      guidePoints: [
        const Offset(95, 60),
        const Offset(160, 170),
        const Offset(225, 285),
        const Offset(225, 60),
        const Offset(95, 285),
      ],
    ),
    LetterTracingData(
      letter: 'Y',
      word: 'YOYO',
      illustrationKey: 'yoyo',
      hint: 'Dua cabang pendek bertemu di tengah, lalu tiang ke bawah!',
      guidePoints: [
        const Offset(95, 60),
        const Offset(160, 160),
        const Offset(225, 60),
        const Offset(160, 160),
        const Offset(160, 285),
      ],
    ),
    LetterTracingData(
      letter: 'Z',
      word: 'ZEBRA',
      illustrationKey: 'zebra',
      hint: 'Garis mendatar ke kanan, seluncur miring ke kiri, lalu ke kanan!',
      guidePoints: [
        const Offset(95, 60),
        const Offset(225, 60),
        const Offset(95, 285),
        const Offset(225, 285),
      ],
    ),
  ];

  // ==========================================
  // DERMAGA JEJAK HURUF (TRACING) MULTI-LEVEL
  // ==========================================
  static final List<LetterTracingData> lowercaseLetters = [
    LetterTracingData(
      letter: 'a',
      word: 'apel',
      illustrationKey: 'apel',
      hint: 'Buat perut bulat di kiri, lalu tarik garis tegak di kanan!',
      guidePoints: [
        const Offset(190, 140),
        const Offset(130, 130),
        const Offset(105, 195),
        const Offset(140, 260),
        const Offset(195, 240),
        const Offset(195, 130),
        const Offset(195, 265),
      ],
    ),
    LetterTracingData(
      letter: 'b',
      word: 'balon',
      illustrationKey: 'balon',
      hint: 'Tarik tiang tinggi dari atas ke bawah, lalu beri perut bulat di kanan bawah!',
      guidePoints: [
        const Offset(115, 65),
        const Offset(115, 175),
        const Offset(115, 265),
        const Offset(175, 145),
        const Offset(215, 200),
        const Offset(175, 265),
        const Offset(115, 250),
      ],
    ),
    LetterTracingData(
      letter: 'c',
      word: 'ceri',
      illustrationKey: 'ceri',
      hint: 'Putar setengah lingkaran mungil menghadap ke kanan!',
      guidePoints: [
        const Offset(210, 145),
        const Offset(155, 125),
        const Offset(110, 195),
        const Offset(155, 265),
        const Offset(210, 245),
      ],
    ),
    LetterTracingData(
      letter: 'd',
      word: 'domba',
      illustrationKey: 'domba',
      hint: 'Buat perut bulat di kiri bawah, lalu tarik tiang tinggi di kanan!',
      guidePoints: [
        const Offset(195, 145),
        const Offset(140, 140),
        const Offset(105, 200),
        const Offset(145, 265),
        const Offset(195, 245),
        const Offset(195, 65),
        const Offset(195, 265),
      ],
    ),
    LetterTracingData(
      letter: 'e',
      word: 'elang',
      illustrationKey: 'elang',
      hint: 'Garis mendatar di tengah, lalu putar melengkung ke atas dan bawah!',
      guidePoints: [
        const Offset(115, 190),
        const Offset(210, 190),
        const Offset(195, 135),
        const Offset(135, 135),
        const Offset(110, 200),
        const Offset(155, 265),
        const Offset(205, 245),
      ],
    ),
    LetterTracingData(
      letter: 'f',
      word: 'foto',
      illustrationKey: 'foto',
      hint: 'Lengkung tongkat dari atas turun lurus, lalu garis kecil di tengah!',
      guidePoints: [
        const Offset(205, 75),
        const Offset(160, 65),
        const Offset(150, 165),
        const Offset(150, 270),
        const Offset(115, 155),
        const Offset(190, 155),
      ],
    ),
    LetterTracingData(
      letter: 'g',
      word: 'gajah',
      illustrationKey: 'gajah',
      hint: 'Buat kepala bulat, lalu tarik ekor melengkung seperti kail di bawah!',
      guidePoints: [
        const Offset(195, 135),
        const Offset(135, 135),
        const Offset(110, 185),
        const Offset(150, 230),
        const Offset(195, 205),
        const Offset(195, 135),
        const Offset(195, 255),
        const Offset(155, 290),
        const Offset(120, 270),
      ],
    ),
    LetterTracingData(
      letter: 'h',
      word: 'harimau',
      illustrationKey: 'harimau',
      hint: 'Tiang tinggi dari atas ke bawah, lalu buat lengkung kursi di kanan!',
      guidePoints: [
        const Offset(115, 65),
        const Offset(115, 175),
        const Offset(115, 265),
        const Offset(130, 160),
        const Offset(185, 145),
        const Offset(205, 205),
        const Offset(205, 265),
      ],
    ),
    LetterTracingData(
      letter: 'i',
      word: 'ikan',
      illustrationKey: 'ikan',
      hint: 'Tarik tiang pendek lurus ke bawah, lalu beri titik di atasnya!',
      guidePoints: [
        const Offset(160, 135),
        const Offset(160, 200),
        const Offset(160, 265),
        const Offset(160, 90),
      ],
    ),
    LetterTracingData(
      letter: 'j',
      word: 'jeruk',
      illustrationKey: 'jeruk',
      hint: 'Tarik garis turun melengkung ke kiri bawah, lalu beri titik di atas!',
      guidePoints: [
        const Offset(175, 135),
        const Offset(175, 230),
        const Offset(150, 285),
        const Offset(120, 265),
        const Offset(175, 90),
      ],
    ),
    LetterTracingData(
      letter: 'k',
      word: 'kuda',
      illustrationKey: 'kuda',
      hint: 'Tiang tinggi tegak, lalu cabang pendek miring ke atas dan ke bawah!',
      guidePoints: [
        const Offset(120, 65),
        const Offset(120, 175),
        const Offset(120, 265),
        const Offset(200, 140),
        const Offset(130, 195),
        const Offset(205, 265),
      ],
    ),
    LetterTracingData(
      letter: 'l',
      word: 'lemon',
      illustrationKey: 'lemon',
      hint: 'Tarik satu tiang tinggi lurus dari atas sampai ke bawah!',
      guidePoints: [
        const Offset(160, 65),
        const Offset(160, 135),
        const Offset(160, 200),
        const Offset(160, 265),
      ],
    ),
    LetterTracingData(
      letter: 'm',
      word: 'mobil',
      illustrationKey: 'mobil',
      hint: 'Tiang pendek di kiri, lalu buat dua bukit kembar ke kanan!',
      guidePoints: [
        const Offset(95, 140),
        const Offset(95, 265),
        const Offset(130, 145),
        const Offset(160, 200),
        const Offset(160, 265),
        const Offset(195, 145),
        const Offset(225, 200),
        const Offset(225, 265),
      ],
    ),
    LetterTracingData(
      letter: 'n',
      word: 'nanas',
      illustrationKey: 'nanas',
      hint: 'Tiang pendek di kiri, lalu buat satu lengkung terowongan ke kanan!',
      guidePoints: [
        const Offset(115, 140),
        const Offset(115, 265),
        const Offset(145, 150),
        const Offset(190, 145),
        const Offset(205, 205),
        const Offset(205, 265),
      ],
    ),
    LetterTracingData(
      letter: 'o',
      word: 'obat',
      illustrationKey: 'obat',
      hint: 'Putar satu lingkaran bundar mungil yang rapi!',
      guidePoints: [
        const Offset(160, 125),
        const Offset(105, 195),
        const Offset(160, 265),
        const Offset(215, 195),
        const Offset(160, 125),
      ],
    ),
    LetterTracingData(
      letter: 'p',
      word: 'pisang',
      illustrationKey: 'pisang',
      hint: 'Tarik tiang turun ke bawah garis, lalu buat kepala bulat di kanan!',
      guidePoints: [
        const Offset(120, 135),
        const Offset(120, 215),
        const Offset(120, 290),
        const Offset(175, 135),
        const Offset(215, 185),
        const Offset(175, 235),
        const Offset(120, 225),
      ],
    ),
    LetterTracingData(
      letter: 'q',
      word: 'quran',
      illustrationKey: 'buku',
      hint: 'Buat kepala bulat di kiri, lalu tarik tiang lurus turun di kanan!',
      guidePoints: [
        const Offset(195, 145),
        const Offset(140, 135),
        const Offset(105, 185),
        const Offset(145, 235),
        const Offset(195, 220),
        const Offset(195, 135),
        const Offset(195, 290),
      ],
    ),
    LetterTracingData(
      letter: 'r',
      word: 'roti',
      illustrationKey: 'roti',
      hint: 'Tarik tiang pendek turun, lalu beri pucuk daun melengkung di atas kanan!',
      guidePoints: [
        const Offset(130, 135),
        const Offset(130, 205),
        const Offset(130, 265),
        const Offset(150, 155),
        const Offset(195, 135),
      ],
    ),
    LetterTracingData(
      letter: 's',
      word: 'sapi',
      illustrationKey: 'sapi',
      hint: 'Liuk-liuk mungil melengkung seperti ular kecil!',
      guidePoints: [
        const Offset(200, 145),
        const Offset(155, 125),
        const Offset(120, 165),
        const Offset(160, 195),
        const Offset(200, 230),
        const Offset(155, 265),
        const Offset(115, 245),
      ],
    ),
    LetterTracingData(
      letter: 't',
      word: 'topi',
      illustrationKey: 'topi',
      hint: 'Tarik tiang dari atas turun sedikit melengkung, lalu garis sabuk di tengah!',
      guidePoints: [
        const Offset(155, 80),
        const Offset(155, 185),
        const Offset(165, 265),
        const Offset(190, 260),
        const Offset(120, 140),
        const Offset(195, 140),
      ],
    ),
    LetterTracingData(
      letter: 'u',
      word: 'udang',
      illustrationKey: 'udang',
      hint: 'Turun melengkung seperti mangkuk mungil, lalu naik dan turun di kanan!',
      guidePoints: [
        const Offset(115, 135),
        const Offset(115, 225),
        const Offset(155, 265),
        const Offset(200, 225),
        const Offset(200, 135),
        const Offset(200, 265),
      ],
    ),
    LetterTracingData(
      letter: 'v',
      word: 'vas',
      illustrationKey: 'vas',
      hint: 'Garis miring pendek turun ke tengah bawah, lalu miring naik ke kanan!',
      guidePoints: [
        const Offset(110, 135),
        const Offset(160, 265),
        const Offset(210, 135),
      ],
    ),
    LetterTracingData(
      letter: 'w',
      word: 'wortel',
      illustrationKey: 'wortel',
      hint: 'Dua lembah mungil berdampingan: turun, naik, turun, naik!',
      guidePoints: [
        const Offset(95, 135),
        const Offset(125, 265),
        const Offset(160, 175),
        const Offset(195, 265),
        const Offset(225, 135),
      ],
    ),
    LetterTracingData(
      letter: 'x',
      word: 'xilofon',
      illustrationKey: 'xilofon',
      hint: 'Dua garis miring pendek menyilang di tengah!',
      guidePoints: [
        const Offset(115, 135),
        const Offset(160, 200),
        const Offset(205, 265),
        const Offset(205, 135),
        const Offset(115, 265),
      ],
    ),
    LetterTracingData(
      letter: 'y',
      word: 'yoyo',
      illustrationKey: 'yoyo',
      hint: 'Cabang miring pendek di kiri, lalu garis miring panjang turun di kanan!',
      guidePoints: [
        const Offset(115, 135),
        const Offset(160, 215),
        const Offset(205, 135),
        const Offset(160, 215),
        const Offset(130, 290),
      ],
    ),
    LetterTracingData(
      letter: 'z',
      word: 'zebra',
      illustrationKey: 'zebra',
      hint: 'Garis mendatar ke kanan, miring ke kiri bawah, lalu mendatar ke kanan!',
      guidePoints: [
        const Offset(115, 135),
        const Offset(205, 135),
        const Offset(115, 265),
        const Offset(205, 265),
      ],
    ),
  ];

  static final List<LetterTracingData> numbersTracing = [
    LetterTracingData(
      letter: '1',
      word: 'SATU',
      illustrationKey: 'apel',
      hint: 'Tarik garis miring kecil ke atas, lalu tiang lurus ke bawah!',
      guidePoints: [
        const Offset(130, 95),
        const Offset(160, 65),
        const Offset(160, 175),
        const Offset(160, 285),
        const Offset(120, 285),
        const Offset(200, 285),
      ],
    ),
    LetterTracingData(
      letter: '2',
      word: 'DUA',
      illustrationKey: 'balon',
      hint: 'Lengkung kepala di atas, garis miring ke kiri bawah, lalu garis lurus ke kanan!',
      guidePoints: [
        const Offset(120, 100),
        const Offset(160, 65),
        const Offset(205, 105),
        const Offset(125, 280),
        const Offset(215, 280),
      ],
    ),
    LetterTracingData(
      letter: '3',
      word: 'TIGA',
      illustrationKey: 'ceri',
      hint: 'Lengkung atas ke tengah, lalu buat lengkung bawah yang bulat!',
      guidePoints: [
        const Offset(125, 85),
        const Offset(170, 65),
        const Offset(205, 110),
        const Offset(160, 170),
        const Offset(210, 225),
        const Offset(165, 280),
        const Offset(120, 260),
      ],
    ),
    LetterTracingData(
      letter: '4',
      word: 'EMPAT',
      illustrationKey: 'domba',
      hint: 'Garis miring turun, garis mendatar ke kanan, lalu tiang tegak lurus!',
      guidePoints: [
        const Offset(180, 65),
        const Offset(120, 210),
        const Offset(220, 210),
        const Offset(180, 120),
        const Offset(180, 285),
      ],
    ),
    LetterTracingData(
      letter: '5',
      word: 'LIMA',
      illustrationKey: 'elang',
      hint: 'Garis tegak pendek turun, perut melengkung besar, lalu beri topi di atas!',
      guidePoints: [
        const Offset(195, 65),
        const Offset(135, 65),
        const Offset(135, 160),
        const Offset(205, 195),
        const Offset(185, 280),
        const Offset(125, 265),
      ],
    ),
    LetterTracingData(
      letter: '6',
      word: 'ENAM',
      illustrationKey: 'foto',
      hint: 'Luncur melengkung dari atas kiri ke bawah, lalu putar lingkaran penuh!',
      guidePoints: [
        const Offset(190, 75),
        const Offset(135, 150),
        const Offset(135, 235),
        const Offset(175, 285),
        const Offset(205, 235),
        const Offset(175, 180),
        const Offset(135, 210),
      ],
    ),
    LetterTracingData(
      letter: '7',
      word: 'TUJUH',
      illustrationKey: 'gajah',
      hint: 'Garis mendatar di atas dari kiri ke kanan, lalu tarik garis miring turun!',
      guidePoints: [
        const Offset(115, 75),
        const Offset(215, 75),
        const Offset(170, 175),
        const Offset(135, 285),
      ],
    ),
    LetterTracingData(
      letter: '8',
      word: 'DELAPAN',
      illustrationKey: 'harimau',
      hint: 'Putar angka delapan meliuk ke kiri dan kanan seperti kacamata ajaib!',
      guidePoints: [
        const Offset(160, 65),
        const Offset(125, 115),
        const Offset(195, 225),
        const Offset(160, 285),
        const Offset(125, 225),
        const Offset(195, 115),
        const Offset(160, 65),
      ],
    ),
    LetterTracingData(
      letter: '9',
      word: 'SEMBILAN',
      illustrationKey: 'ikan',
      hint: 'Putar lingkaran bundar di atas, lalu tarik ekor melengkung ke kiri bawah!',
      guidePoints: [
        const Offset(160, 65),
        const Offset(120, 110),
        const Offset(160, 155),
        const Offset(200, 110),
        const Offset(160, 65),
        const Offset(200, 185),
        const Offset(150, 280),
      ],
    ),
    LetterTracingData(
      letter: '10',
      word: 'SEPULUH',
      illustrationKey: 'jeruk',
      hint: 'Tulis angka satu tegak, lalu buat lingkaran angka nol di sampingnya!',
      guidePoints: [
        const Offset(105, 75),
        const Offset(105, 280),
        const Offset(185, 75),
        const Offset(150, 175),
        const Offset(185, 280),
        const Offset(220, 175),
        const Offset(185, 75),
      ],
    ),
  ];

  static final List<LetterTracingData> shapesTracing = [
    LetterTracingData(
      letter: '○',
      word: 'LINGKARAN',
      illustrationKey: 'bola',
      hint: 'Putar satu lingkaran penuh yang bundar dan mulus!',
      guidePoints: [
        const Offset(160, 60),
        const Offset(95, 125),
        const Offset(85, 175),
        const Offset(95, 225),
        const Offset(160, 290),
        const Offset(225, 225),
        const Offset(235, 175),
        const Offset(225, 125),
        const Offset(160, 60),
      ],
    ),
    LetterTracingData(
      letter: '△',
      word: 'SEGITIGA',
      illustrationKey: 'gunung',
      hint: 'Tarik garis miring dari puncak ke kiri bawah, garis datar, lalu naik ke puncak!',
      guidePoints: [
        const Offset(160, 60),
        const Offset(90, 280),
        const Offset(230, 280),
        const Offset(160, 60),
      ],
    ),
    LetterTracingData(
      letter: '□',
      word: 'PERSEGI',
      illustrationKey: 'buku',
      hint: 'Tarik 4 sisi sama panjang: atas, kanan, bawah, lalu kiri!',
      guidePoints: [
        const Offset(95, 80),
        const Offset(225, 80),
        const Offset(225, 270),
        const Offset(95, 270),
        const Offset(95, 80),
      ],
    ),
    LetterTracingData(
      letter: '▭',
      word: 'PERSEGI PANJANG',
      illustrationKey: 'rumah',
      hint: 'Dua sisi mendatar panjang dan dua sisi tegak yang rapi!',
      guidePoints: [
        const Offset(75, 115),
        const Offset(245, 115),
        const Offset(245, 245),
        const Offset(75, 245),
        const Offset(75, 115),
      ],
    ),
    LetterTracingData(
      letter: '⭐',
      word: 'BINTANG',
      illustrationKey: 'bintang',
      hint: 'Tarik garis bintang dari puncak meliuk ke 5 sudut berkilau!',
      guidePoints: [
        const Offset(160, 55),
        const Offset(185, 140),
        const Offset(245, 140),
        const Offset(195, 185),
        const Offset(215, 275),
        const Offset(160, 220),
        const Offset(105, 275),
        const Offset(125, 185),
        const Offset(75, 140),
        const Offset(135, 140),
        const Offset(160, 55),
      ],
    ),
    LetterTracingData(
      letter: '❤️',
      word: 'HATI',
      illustrationKey: 'ceri',
      hint: 'Lengkungkan dua bukit cinta yang bertemu manis di sudut bawah!',
      guidePoints: [
        const Offset(160, 120),
        const Offset(120, 65),
        const Offset(80, 110),
        const Offset(105, 185),
        const Offset(160, 285),
        const Offset(215, 185),
        const Offset(240, 110),
        const Offset(200, 65),
        const Offset(160, 120),
      ],
    ),
  ];

  static List<LetterTracingData> getTracingItems(int level, {bool isLowercase = false}) {
    switch (level) {
      case 2:
        return numbersTracing;
      case 3:
        return shapesTracing;
      case 1:
      default:
        return isLowercase ? lowercaseLetters : letters;
    }
  }

  // ==========================================
  // KERETA SUKU KATA (TRAIN) MULTI-LEVEL DATA
  // ==========================================
  static final List<TrainWordData> trainWordsLevel1 = [
    TrainWordData(word: "BOLA", syllables: ["BO", "LA"], illustrationKey: "bola", choices: ["BO", "LA", "MA", "KU"]),
    TrainWordData(word: "BUKU", syllables: ["BU", "KU"], illustrationKey: "buku", choices: ["BU", "KU", "KA", "PA"]),
    TrainWordData(word: "KUDA", syllables: ["KU", "DA"], illustrationKey: "kuda", choices: ["KU", "DA", "SA", "PI"]),
    TrainWordData(word: "ROTI", syllables: ["RO", "TI"], illustrationKey: "roti", choices: ["RO", "TI", "PI", "SA"]),
    TrainWordData(word: "MATA", syllables: ["MA", "TA"], illustrationKey: "mata", choices: ["MA", "TA", "BA", "LA"]),
    TrainWordData(word: "CERI", syllables: ["CE", "RI"], illustrationKey: "ceri", choices: ["CE", "RI", "CA", "RO"]),
    TrainWordData(word: "TOPI", syllables: ["TO", "PI"], illustrationKey: "topi", choices: ["TO", "PI", "TA", "PU"]),
    TrainWordData(word: "IKAN", syllables: ["I", "KAN"], illustrationKey: "ikan", choices: ["I", "KAN", "A", "KUN"]),
    TrainWordData(word: "GIGI", syllables: ["GI", "GI"], illustrationKey: "gigi", choices: ["GI", "GA", "GU", "GO"]),
    TrainWordData(word: "KAKI", syllables: ["KA", "KI"], illustrationKey: "kaki", choices: ["KA", "KI", "KU", "KO"]),
    TrainWordData(word: "DUKU", syllables: ["DU", "KU"], illustrationKey: "duku", choices: ["DU", "KU", "DA", "KA"]),
    TrainWordData(word: "SAWI", syllables: ["SA", "WI"], illustrationKey: "sawi", choices: ["SA", "WI", "SI", "WA"]),
    TrainWordData(word: "CABE", syllables: ["CA", "BE"], illustrationKey: "cabe", choices: ["CA", "BE", "CI", "BA"]),
    TrainWordData(word: "MEJA", syllables: ["ME", "JA"], illustrationKey: "meja", choices: ["ME", "JA", "MA", "JI"]),
    TrainWordData(word: "TALI", syllables: ["TA", "LI"], illustrationKey: "tali", choices: ["TA", "LI", "TU", "LA"]),
    TrainWordData(word: "NASI", syllables: ["NA", "SI"], illustrationKey: "nasi", choices: ["NA", "SI", "NI", "SA"]),
  ];

  static final List<TrainWordData> trainWordsLevel2 = [
    TrainWordData(word: "SEPEDA", syllables: ["SE", "PE", "DA"], illustrationKey: "sepeda", choices: ["SE", "PE", "DA", "KU"]),
    TrainWordData(word: "PESAWAT", syllables: ["PE", "SA", "WAT"], illustrationKey: "pesawat", choices: ["PE", "SA", "WAT", "BO"]),
    TrainWordData(word: "KERETA", syllables: ["KE", "RE", "TA"], illustrationKey: "kereta", choices: ["KE", "RE", "TA", "MA"]),
    TrainWordData(word: "SEPATU", syllables: ["SE", "PA", "TU"], illustrationKey: "sepatu", choices: ["SE", "PA", "TU", "KA"]),
    TrainWordData(word: "LEMARI", syllables: ["LE", "MA", "RI"], illustrationKey: "lemari", choices: ["LE", "MA", "RI", "LU"]),
    TrainWordData(word: "BONEKA", syllables: ["BO", "NE", "KA"], illustrationKey: "boneka", choices: ["BO", "NE", "KA", "BA"]),
    TrainWordData(word: "GURITA", syllables: ["GU", "RI", "TA"], illustrationKey: "gurita", choices: ["GU", "RI", "TA", "GA"]),
    TrainWordData(word: "KAMERA", syllables: ["KA", "ME", "RA"], illustrationKey: "kamera", choices: ["KA", "ME", "RA", "KO"]),
    TrainWordData(word: "CELANA", syllables: ["CE", "LA", "NA"], illustrationKey: "celana", choices: ["CE", "LA", "NA", "CI"]),
    TrainWordData(word: "PELANGI", syllables: ["PE", "LA", "NGI"], illustrationKey: "pelangi", choices: ["PE", "LA", "NGI", "PO"]),
    TrainWordData(word: "TOMAT", syllables: ["TO", "MA", "AT"], illustrationKey: "tomat", choices: ["TO", "MA", "AT", "TI"]),
    TrainWordData(word: "MATAHARI", syllables: ["MA", "TA", "HA", "RI"], illustrationKey: "matahari", choices: ["MA", "TA", "HA", "RI"]),
  ];

  static final List<TrainWordData> trainWordsLevel3 = [
    TrainWordData(word: "BUNGA", syllables: ["BU", "NGA"], illustrationKey: "bunga", choices: ["BU", "NGA", "BA", "NGI"]),
    TrainWordData(word: "BINTANG", syllables: ["BIN", "TANG"], illustrationKey: "bintang", choices: ["BIN", "TANG", "BAN", "TING"]),
    TrainWordData(word: "KUCING", syllables: ["KU", "CING"], illustrationKey: "kucing", choices: ["KU", "CING", "MA", "BA"]),
    TrainWordData(word: "BURUNG", syllables: ["BU", "RUNG"], illustrationKey: "burung", choices: ["BU", "RUNG", "BA", "RING"]),
    TrainWordData(word: "DOMBA", syllables: ["DOM", "BA"], illustrationKey: "domba", choices: ["DOM", "BA", "DAM", "BO"]),
    TrainWordData(word: "GAJAH", syllables: ["GA", "JAH"], illustrationKey: "gajah", choices: ["GA", "JAH", "GI", "JOH"]),
    TrainWordData(word: "POHON", syllables: ["PO", "HON"], illustrationKey: "pohon", choices: ["PO", "HON", "PA", "HAN"]),
    TrainWordData(word: "PISANG", syllables: ["PI", "SANG"], illustrationKey: "pisang", choices: ["PI", "SANG", "PA", "SING"]),
    TrainWordData(word: "HARIMAU", syllables: ["HA", "RI", "MAU"], illustrationKey: "harimau", choices: ["HA", "RI", "MAU", "MI"]),
    TrainWordData(word: "HUJAN", syllables: ["HU", "JAN"], illustrationKey: "hujan", choices: ["HU", "JAN", "HA", "JIN"]),
    TrainWordData(word: "PANTAI", syllables: ["PAN", "TAI"], illustrationKey: "pantai", choices: ["PAN", "TAI", "PIN", "TI"]),
    TrainWordData(word: "TANGAN", syllables: ["TA", "NGAN"], illustrationKey: "tangan", choices: ["TA", "NGAN", "TI", "NGIN"]),
  ];

  static final List<TrainWordData> trainSentences = [
    TrainWordData(
      word: "KUCING MINUM SUSU",
      syllables: ["KUCING", "MINUM", "SUSU"],
      illustrationKey: "kucing",
      choices: ["KUCING", "MINUM", "SUSU", "ROTI"],
    ),
    TrainWordData(
      word: "KUDA MENARIK GEROBAK",
      syllables: ["KUDA", "MENARIK", "GEROBAK"],
      illustrationKey: "kuda",
      choices: ["KUDA", "MENARIK", "GEROBAK", "BUKU"],
    ),
    TrainWordData(
      word: "ADIK MAKAN APEL",
      syllables: ["ADIK", "MAKAN", "APEL"],
      illustrationKey: "apel",
      choices: ["ADIK", "MAKAN", "APEL", "BOLA"],
    ),
    TrainWordData(
      word: "BURUNG MEMATUK BIJI",
      syllables: ["BURUNG", "MEMATUK", "BIJI"],
      illustrationKey: "burung",
      choices: ["BURUNG", "MEMATUK", "BIJI", "MEJA"],
    ),
    TrainWordData(
      word: "IKAN MEMAKAN CACING",
      syllables: ["IKAN", "MEMAKAN", "CACING"],
      illustrationKey: "ikan",
      choices: ["IKAN", "MEMAKAN", "CACING", "TOPI"],
    ),
    TrainWordData(
      word: "IBU MEMBACA BUKU",
      syllables: ["IBU", "MEMBACA", "BUKU"],
      illustrationKey: "buku",
      choices: ["IBU", "MEMBACA", "BUKU", "SAPI"],
    ),
    TrainWordData(
      word: "DOMBA MAKAN RUMPUT",
      syllables: ["DOMBA", "MAKAN", "RUMPUT"],
      illustrationKey: "domba",
      choices: ["DOMBA", "MAKAN", "RUMPUT", "MOBIL"],
    ),
    TrainWordData(
      word: "PILOT MENERBANGKAN PESAWAT",
      syllables: ["PILOT", "MENERBANGKAN", "PESAWAT"],
      illustrationKey: "pesawat",
      choices: ["PILOT", "MENERBANGKAN", "PESAWAT", "ROTI"],
    ),
    TrainWordData(
      word: "KAKAK MENENDANG BOLA",
      syllables: ["KAKAK", "MENENDANG", "BOLA"],
      illustrationKey: "bola",
      choices: ["KAKAK", "MENENDANG", "BOLA", "CERI"],
    ),
    TrainWordData(
      word: "ADIK MEMBAWA BUKU",
      syllables: ["ADIK", "MEMBAWA", "BUKU"],
      illustrationKey: "buku",
      choices: ["ADIK", "MEMBAWA", "BUKU", "KUDA"],
    ),
  ];

  static List<TrainWordData> getTrainWords(int level, {bool isSentenceMode = false}) {
    if (isSentenceMode) return trainSentences;
    switch (level) {
      case 2:
        return trainWordsLevel2;
      case 3:
        return trainWordsLevel3;
      case 1:
      default:
        return trainWordsLevel1;
    }
  }

  static List<TrainWordData> get trainWords => getTrainWords(1);

  // ==========================================
  // BALON KATA AJAIB (BALLOON) MULTI-LEVEL DATA
  // ==========================================
  static final List<BalloonWordData> balloonWordsLevel1 = [
    BalloonWordData(target: "KUDA", illustrationKey: "kuda", choices: ["KUDA", "SAPI", "KERA", "KURA-KURA"]),
    BalloonWordData(target: "MATA", illustrationKey: "mata", choices: ["MATA", "MEJA", "MAMA", "MADU"]),
    BalloonWordData(target: "PISANG", illustrationKey: "pisang", choices: ["PISANG", "PIRING", "PAYUNG", "PINTU"]),
    BalloonWordData(target: "RUMAH", illustrationKey: "rumah", choices: ["RUMAH", "RUMPUT", "RUSA", "ROTI"]),
    BalloonWordData(target: "BOLA", illustrationKey: "bola", choices: ["BOLA", "BUKU", "BOLU", "BOTOL"]),
    BalloonWordData(target: "BUKU", illustrationKey: "buku", choices: ["BUKU", "BULU", "BUMI", "BUSA"]),
    BalloonWordData(target: "ROTI", illustrationKey: "roti", choices: ["ROTI", "RODA", "ROKET", "RUSA"]),
    BalloonWordData(target: "CERI", illustrationKey: "ceri", choices: ["CERI", "CABE", "CELANA", "CINCIN"]),
  ];

  static final List<BalloonWordData> balloonWordsLevel2 = [
    BalloonWordData(target: "LARI", illustrationKey: "kuda", choices: ["LARI", "TIDUR", "LACI", "DUDUK"]),
    BalloonWordData(target: "TERBANG", illustrationKey: "burung", choices: ["TERBANG", "TERANG", "TERJUN", "TERBIT"]),
    BalloonWordData(target: "LOMPAT", illustrationKey: "domba", choices: ["LOMPAT", "LEMPAR", "JALAN", "LUMBA-LUMBA"]),
    BalloonWordData(target: "SENANG", illustrationKey: "kucing", choices: ["SENANG", "TENANG", "MENANG", "RENANG"]),
    BalloonWordData(target: "BERSIH", illustrationKey: "rumah", choices: ["BERSIH", "BENIH", "BASAH", "BEDAK"]),
    BalloonWordData(target: "MANIS", illustrationKey: "ceri", choices: ["MANIS", "PEDAS", "MANDI", "ASAM"]),
    BalloonWordData(target: "CEPAT", illustrationKey: "mobil", choices: ["CEPAT", "CATAT", "LAMBAT", "LELAH"]),
    BalloonWordData(target: "TERANG", illustrationKey: "bintang", choices: ["TERANG", "TENANG", "TERBIT", "TELUR"]),
  ];

  static final List<BalloonWordData> balloonWordsLevel3 = [
    BalloonWordData(target: "AIR", illustrationKey: "ikan", choices: ["AIR", "API", "ASIN", "AWAN"]),
    BalloonWordData(target: "WORTEL", illustrationKey: "wortel", choices: ["WORTEL", "WADAH", "WAYANG", "WARNA"]),
    BalloonWordData(target: "LANGIT", illustrationKey: "pesawat", choices: ["LANGIT", "LAUT", "LEMBAH", "LAPANGAN"]),
    BalloonWordData(target: "BINTANG", illustrationKey: "bintang", choices: ["BINTANG", "BATANG", "BANTENG", "BANTU"]),
    BalloonWordData(target: "POHON", illustrationKey: "pohon", choices: ["POHON", "PONDOK", "PINTU", "POTONG"]),
    BalloonWordData(target: "MADU", illustrationKey: "madu", choices: ["MADU", "MAJU", "MALU", "MATA"]),
    BalloonWordData(target: "BUNGA", illustrationKey: "bunga", choices: ["BUNGA", "BUSA", "BULU", "BUKU"]),
    BalloonWordData(target: "SEPATU", illustrationKey: "sepatu", choices: ["SEPATU", "SEPEDA", "SEMUT", "SENDAL"]),
  ];

  static List<BalloonWordData> getBalloonWords(int level) {
    switch (level) {
      case 2:
        return balloonWordsLevel2;
      case 3:
        return balloonWordsLevel3;
      case 1:
      default:
        return balloonWordsLevel1;
    }
  }

  static List<BalloonWordData> get balloonWords => getBalloonWords(1);

  // ==========================================
  // KUIS SENTUH PINTAR (QUIZ) MULTI-LEVEL DATA
  // ==========================================
  static final List<QuizQuestionData> quizQuestionsLevel1 = [
    QuizQuestionData(question: "Mana gambar APEL?", answerKey: "apel", answerName: "APEL", choices: ["apel", "balon", "bola"]),
    QuizQuestionData(question: "Mana gambar MOBIL?", answerKey: "mobil", answerName: "MOBIL", choices: ["mobil", "rumah", "roti"]),
    QuizQuestionData(question: "Mana gambar KUCING?", answerKey: "kucing", answerName: "KUCING", choices: ["kucing", "domba", "kuda"]),
    QuizQuestionData(question: "Mana gambar BUKU?", answerKey: "buku", answerName: "BUKU", choices: ["buku", "ceri", "pisang"]),
    QuizQuestionData(question: "Mana gambar BOLA?", answerKey: "bola", answerName: "BOLA", choices: ["bola", "apel", "mobil"]),
    QuizQuestionData(question: "Mana gambar RUMAH?", answerKey: "rumah", answerName: "RUMAH", choices: ["rumah", "buku", "roti"]),
    QuizQuestionData(question: "Mana gambar PISANG?", answerKey: "pisang", answerName: "PISANG", choices: ["pisang", "ceri", "apel"]),
    QuizQuestionData(question: "Mana gambar ROTI?", answerKey: "roti", answerName: "ROTI", choices: ["roti", "domba", "mata"]),
    QuizQuestionData(question: "Mana gambar CERI?", answerKey: "ceri", answerName: "CERI", choices: ["ceri", "balon", "pisang"]),
    QuizQuestionData(question: "Mana gambar DOMBA?", answerKey: "domba", answerName: "DOMBA", choices: ["domba", "kucing", "kuda"]),
    QuizQuestionData(question: "Mana gambar KUDA?", answerKey: "kuda", answerName: "KUDA", choices: ["kuda", "mobil", "kucing"]),
    QuizQuestionData(question: "Mana gambar MATA?", answerKey: "mata", answerName: "MATA", choices: ["mata", "bola", "rumah"]),
  ];

  static final List<QuizQuestionData> quizQuestionsLevel2 = [
    QuizQuestionData(question: "Benda mana yang berawalan huruf B?", answerKey: "bola", answerName: "BOLA", choices: ["bola", "apel", "mobil"]),
    QuizQuestionData(question: "Benda mana yang berawalan huruf K?", answerKey: "kucing", answerName: "KUCING", choices: ["kucing", "domba", "rumah"]),
    QuizQuestionData(question: "Benda mana yang berawalan huruf P?", answerKey: "pisang", answerName: "PISANG", choices: ["pisang", "buku", "ceri"]),
    QuizQuestionData(question: "Benda mana yang berawalan huruf M?", answerKey: "mobil", answerName: "MOBIL", choices: ["mobil", "roti", "kuda"]),
    QuizQuestionData(question: "Benda mana yang berawalan huruf R?", answerKey: "roti", answerName: "ROTI", choices: ["roti", "apel", "kucing"]),
    QuizQuestionData(question: "Benda mana yang berawalan huruf C?", answerKey: "ceri", answerName: "CERI", choices: ["ceri", "balon", "bola"]),
    QuizQuestionData(question: "Kata mana yang berakhiran bunyi NG?", answerKey: "kucing", answerName: "KUCING", choices: ["kucing", "kuda", "domba"]),
    QuizQuestionData(question: "Kata mana yang punya 3 suku kata?", answerKey: "sepeda", answerName: "SEPEDA", choices: ["sepeda", "bola", "buku"]),
    QuizQuestionData(question: "Kendaraan mana yang bisa terbang?", answerKey: "pesawat", answerName: "PESAWAT", choices: ["pesawat", "mobil", "sepeda"]),
    QuizQuestionData(question: "Benda mana yang dipakai di kepala?", answerKey: "topi", answerName: "TOPI", choices: ["topi", "buku", "bola"]),
    QuizQuestionData(question: "Buah mana yang berwarna merah ceria?", answerKey: "apel", answerName: "APEL", choices: ["apel", "pisang", "roti"]),
    QuizQuestionData(question: "Hewan mana yang berbulu lembut putih?", answerKey: "domba", answerName: "DOMBA", choices: ["domba", "kucing", "kuda"]),
  ];

  static final List<QuizQuestionData> quizQuestionsLevel3 = [
    QuizQuestionData(question: "Roda dua dan dikayuh pedal! Siapa aku?", answerKey: "sepeda", answerName: "SEPEDA", choices: ["sepeda", "mobil", "pesawat"]),
    QuizQuestionData(question: "Buah kuning manis disukai monyet!", answerKey: "pisang", answerName: "PISANG", choices: ["pisang", "apel", "ceri"]),
    QuizQuestionData(question: "Suka mengeong dan menangkap tikus!", answerKey: "kucing", answerName: "KUCING", choices: ["kucing", "domba", "kuda"]),
    QuizQuestionData(question: "Punya sayap besar terbang di awan!", answerKey: "pesawat", answerName: "PESAWAT", choices: ["pesawat", "mobil", "kereta"]),
    QuizQuestionData(question: "Tempat tinggal kita yang hangat!", answerKey: "rumah", answerName: "RUMAH", choices: ["rumah", "buku", "topi"]),
    QuizQuestionData(question: "Bunyinya tuut tuut berjalan di rel!", answerKey: "kereta", answerName: "KERETA", choices: ["kereta", "sepeda", "mobil"]),
    QuizQuestionData(question: "Benda bundar ditendang memantul!", answerKey: "bola", answerName: "BOLA", choices: ["bola", "apel", "balon"]),
    QuizQuestionData(question: "Hewan gagah bisa ditunggangi lari!", answerKey: "kuda", answerName: "KUDA", choices: ["kuda", "domba", "kucing"]),
    QuizQuestionData(question: "Hewan berbulu tebal penghasil wol!", answerKey: "domba", answerName: "DOMBA", choices: ["domba", "kuda", "kucing"]),
    QuizQuestionData(question: "Buah merah mungil tangkai kembar!", answerKey: "ceri", answerName: "CERI", choices: ["ceri", "apel", "pisang"]),
    QuizQuestionData(question: "Wangi dipanggang enak dioles selai!", answerKey: "roti", answerName: "ROTI", choices: ["roti", "buku", "rumah"]),
    QuizQuestionData(question: "Kertas berjilid penuh cerita & ilmu!", answerKey: "buku", answerName: "BUKU", choices: ["buku", "topi", "bola"]),
  ];

  static final List<QuizQuestionData> quizRhymeQuestions = [
    QuizQuestionData(
      question: "Kata mana yang bunyi akhirnya berima sama dengan BUKU (-KU)?",
      answerKey: "duku",
      answerName: "DUKU",
      choices: ["duku", "apel", "roti"],
    ),
    QuizQuestionData(
      question: "Kata mana yang bunyi akhirnya berima sama dengan SAPI (-PI)?",
      answerKey: "topi",
      answerName: "TOPI",
      choices: ["topi", "bola", "kuda"],
    ),
    QuizQuestionData(
      question: "Kata mana yang bunyi akhirnya berima sama dengan BINTANG (-ANG)?",
      answerKey: "pisang",
      answerName: "PISANG",
      choices: ["pisang", "ceri", "meja"],
    ),
    QuizQuestionData(
      question: "Kata mana yang bunyi akhirnya berima sama dengan GAJAH (-AH)?",
      answerKey: "rumah",
      answerName: "RUMAH",
      choices: ["rumah", "mobil", "buku"],
    ),
    QuizQuestionData(
      question: "Kata mana yang bunyi akhirnya berima sama dengan SEPEDA (-DA)?",
      answerKey: "kuda",
      answerName: "KUDA",
      choices: ["kuda", "ikan", "domba"],
    ),
    QuizQuestionData(
      question: "Kata mana yang bunyi akhirnya berima sama dengan KERA (-RA)?",
      answerKey: "zebra",
      answerName: "ZEBRA",
      choices: ["zebra", "roti", "apel"],
    ),
    QuizQuestionData(
      question: "Kata mana yang bunyi akhirnya berima sama dengan KERETA (-TA)?",
      answerKey: "mata",
      answerName: "MATA",
      choices: ["mata", "pisang", "balon"],
    ),
    QuizQuestionData(
      question: "Kata mana yang bunyi akhirnya berima sama dengan LEMARI (-RI)?",
      answerKey: "ceri",
      answerName: "CERI",
      choices: ["ceri", "domba", "bola"],
    ),
    QuizQuestionData(
      question: "Kata mana yang bunyi akhirnya berima sama dengan ELANG (-ANG)?",
      answerKey: "udang",
      answerName: "UDANG",
      choices: ["udang", "topi", "kucing"],
    ),
    QuizQuestionData(
      question: "Kata mana yang bunyi akhirnya berima sama dengan LEMON (-ON)?",
      answerKey: "balon",
      answerName: "BALON",
      choices: ["balon", "rumah", "kuda"],
    ),
  ];

  static List<QuizQuestionData> getQuizQuestions(int level, {bool isRhymeMode = false}) {
    if (isRhymeMode) return quizRhymeQuestions;
    switch (level) {
      case 2:
        return quizQuestionsLevel2;
      case 3:
        return quizQuestionsLevel3;
      case 1:
      default:
        return quizQuestionsLevel1;
    }
  }

  static List<QuizQuestionData> get quizQuestions => getQuizQuestions(1);

  // ==========================================
  // LABIRIN KATA AJAIB (MAZE) MULTI-LEVEL DATA
  // ==========================================
  static final List<MazeWordData> mazeWordsLevel1 = [
    const MazeWordData(
      word: 'BOLA',
      illustrationKey: 'bola',
      sequence: ['B', 'O', 'L', 'A'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 1, 0, 0, 0],
        [1, 1, 0, 1, 0, 1, 0],
        [0, 0, 0, 0, 0, 1, 0],
        [0, 1, 1, 1, 0, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(0, 2), Point(2, 1), Point(2, 4), Point(4, 2)],
      bonusStars: [Point(4, 0), Point(0, 6)],
    ),
    const MazeWordData(
      word: 'BUKU',
      illustrationKey: 'buku',
      sequence: ['B', 'U', 'K', 'U'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 0, 0, 0, 0],
        [0, 1, 1, 0, 1, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
        [0, 1, 1, 0, 1, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(0, 3), Point(2, 1), Point(2, 5), Point(4, 3)],
      bonusStars: [Point(2, 0), Point(4, 0)],
    ),
    const MazeWordData(
      word: 'APEL',
      illustrationKey: 'apel',
      sequence: ['A', 'P', 'E', 'L'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 1, 0, 0, 0, 0],
        [1, 0, 1, 0, 1, 1, 0],
        [0, 0, 0, 0, 0, 1, 0],
        [0, 1, 1, 1, 0, 0, 0],
        [0, 0, 0, 0, 1, 1, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(1, 1), Point(2, 3), Point(3, 5), Point(4, 2)],
      bonusStars: [Point(0, 4), Point(4, 0)],
    ),
    const MazeWordData(
      word: 'IKAN',
      illustrationKey: 'ikan',
      sequence: ['I', 'K', 'A', 'N'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 0, 1, 0, 0],
        [0, 1, 1, 0, 1, 0, 1],
        [0, 1, 0, 0, 0, 0, 0],
        [0, 1, 0, 1, 1, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(0, 2), Point(2, 3), Point(2, 6), Point(4, 2)],
      bonusStars: [Point(0, 6), Point(3, 2)],
    ),
    const MazeWordData(
      word: 'ROTI',
      illustrationKey: 'roti',
      sequence: ['R', 'O', 'T', 'I'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 1, 0, 0, 0],
        [0, 1, 0, 0, 0, 1, 0],
        [0, 1, 1, 1, 0, 1, 0],
        [0, 0, 0, 1, 0, 0, 0],
        [1, 1, 0, 0, 0, 1, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(0, 2), Point(1, 4), Point(3, 2), Point(3, 5)],
      bonusStars: [Point(3, 0), Point(4, 3)],
    ),
  ];

  static final List<MazeWordData> mazeWordsLevel2 = [
    const MazeWordData(
      word: 'KUDA',
      illustrationKey: 'kuda',
      sequence: ['KU', 'DA'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 1, 0, 0, 0],
        [1, 1, 0, 1, 0, 1, 0],
        [0, 0, 0, 0, 0, 1, 0],
        [0, 1, 1, 1, 0, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(2, 1), Point(4, 3)],
      bonusStars: [Point(4, 0), Point(0, 6)],
    ),
    const MazeWordData(
      word: 'SAPI',
      illustrationKey: 'sapi',
      sequence: ['SA', 'PI'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 0, 0, 0, 0],
        [0, 1, 1, 0, 1, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
        [0, 1, 1, 0, 1, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(2, 2), Point(2, 5)],
      bonusStars: [Point(2, 0), Point(4, 0)],
    ),
    const MazeWordData(
      word: 'MATA',
      illustrationKey: 'mata',
      sequence: ['MA', 'TA'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 1, 0, 0, 0, 0],
        [1, 0, 1, 0, 1, 1, 0],
        [0, 0, 0, 0, 0, 1, 0],
        [0, 1, 1, 1, 0, 0, 0],
        [0, 0, 0, 0, 1, 1, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(2, 2), Point(3, 5)],
      bonusStars: [Point(0, 4), Point(4, 0)],
    ),
    const MazeWordData(
      word: 'RUMAH',
      illustrationKey: 'rumah',
      sequence: ['RU', 'MAH'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 0, 1, 0, 0],
        [0, 1, 1, 0, 1, 0, 1],
        [0, 1, 0, 0, 0, 0, 0],
        [0, 1, 0, 1, 1, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(2, 3), Point(4, 3)],
      bonusStars: [Point(0, 6), Point(3, 2)],
    ),
    const MazeWordData(
      word: 'PISANG',
      illustrationKey: 'pisang',
      sequence: ['PI', 'SANG'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 1, 0, 0, 0],
        [0, 1, 0, 0, 0, 1, 0],
        [0, 1, 1, 1, 0, 1, 0],
        [0, 0, 0, 1, 0, 0, 0],
        [1, 1, 0, 0, 0, 1, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(1, 4), Point(3, 4)],
      bonusStars: [Point(3, 0), Point(4, 3)],
    ),
  ];

  static final List<MazeWordData> mazeWordsLevel3 = [
    const MazeWordData(
      word: 'KERETA',
      illustrationKey: 'kereta',
      sequence: ['KE', 'RE', 'TA'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 1, 0, 0, 0],
        [1, 1, 0, 1, 0, 1, 0],
        [0, 0, 0, 0, 0, 1, 0],
        [0, 1, 1, 1, 0, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(0, 2), Point(2, 3), Point(4, 2)],
      bonusStars: [Point(4, 0), Point(0, 6)],
    ),
    const MazeWordData(
      word: 'PESAWAT',
      illustrationKey: 'pesawat',
      sequence: ['PE', 'SA', 'WAT'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 0, 0, 0, 0],
        [0, 1, 1, 0, 1, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
        [0, 1, 1, 0, 1, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(0, 4), Point(2, 2), Point(4, 2)],
      bonusStars: [Point(2, 0), Point(4, 0)],
    ),
    const MazeWordData(
      word: 'KELAPA',
      illustrationKey: 'apel',
      sequence: ['KE', 'LA', 'PA'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 1, 0, 0, 0, 0],
        [1, 0, 1, 0, 1, 1, 0],
        [0, 0, 0, 0, 0, 1, 0],
        [0, 1, 1, 1, 0, 0, 0],
        [0, 0, 0, 0, 1, 1, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(1, 1), Point(2, 4), Point(4, 3)],
      bonusStars: [Point(0, 4), Point(4, 0)],
    ),
    const MazeWordData(
      word: 'PELANGI',
      illustrationKey: 'balon',
      sequence: ['PE', 'LA', 'NGI'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 0, 1, 0, 0],
        [0, 1, 1, 0, 1, 0, 1],
        [0, 1, 0, 0, 0, 0, 0],
        [0, 1, 0, 1, 1, 1, 0],
        [0, 0, 0, 0, 0, 0, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(0, 3), Point(2, 4), Point(4, 2)],
      bonusStars: [Point(0, 6), Point(3, 2)],
    ),
    const MazeWordData(
      word: 'KUCING',
      illustrationKey: 'kucing',
      sequence: ['KU', 'CI', 'NG'],
      rows: 5,
      cols: 7,
      grid: [
        [0, 0, 0, 1, 0, 0, 0],
        [0, 1, 0, 0, 0, 1, 0],
        [0, 1, 1, 1, 0, 1, 0],
        [0, 0, 0, 1, 0, 0, 0],
        [1, 1, 0, 0, 0, 1, 0],
      ],
      startPos: Point(0, 0),
      goalPos: Point(4, 6),
      itemPositions: [Point(0, 2), Point(2, 4), Point(3, 5)],
      bonusStars: [Point(3, 0), Point(4, 3)],
    ),
  ];

  static List<MazeWordData> getMazeWords(int level) {
    switch (level) {
      case 2:
        return mazeWordsLevel2;
      case 3:
        return mazeWordsLevel3;
      case 1:
      default:
        return mazeWordsLevel1;
    }
  }

  static List<MazeWordData> get mazeWords => getMazeWords(1);

  static List<StickerItemData> get allStickers => stickers;

  static final List<StickerItemData> stickers = [
    StickerItemData(
      id: 'stk_apel',
      name: 'Apel Merah',
      illustrationKey: 'apel',
      cost: 3,
      description: 'Manis & Segar',
      soundQuote: 'Nyam nyam! Apel merah manis kaya vitamin!',
      sfx: 'star',
    ),
    StickerItemData(
      id: 'stk_balon',
      name: 'Balon Ceria',
      illustrationKey: 'balon',
      cost: 6,
      description: 'Terbang Tinggi',
      soundQuote: 'Pop! Balon warna-warni terbang tinggi di angkasa!',
      sfx: 'pop',
    ),
    StickerItemData(
      id: 'stk_ceri',
      name: 'Ceri Kembar',
      illustrationKey: 'ceri',
      cost: 9,
      description: 'Buah Mungil',
      soundQuote: 'Ceri mungil kembar siap dipetik di kebun!',
      sfx: 'ding',
    ),
    StickerItemData(
      id: 'stk_domba',
      name: 'Domba Putih',
      illustrationKey: 'domba',
      cost: 12,
      description: 'Bulu Lembut',
      soundQuote: 'Mbeee! Buluku lembut dan putih seperti awan!',
      sfx: 'ding',
    ),
    StickerItemData(
      id: 'stk_bola',
      name: 'Bola Juara',
      illustrationKey: 'bola',
      cost: 15,
      description: 'Bintang Lapangan',
      soundQuote: 'Boing boing! Tendangan gol spektakuler juara!',
      sfx: 'ding',
    ),
    StickerItemData(
      id: 'stk_buku',
      name: 'Buku Ajaib',
      illustrationKey: 'buku',
      cost: 18,
      description: 'Gudang Ilmu',
      soundQuote: 'Sret sret! Buka lembaran buku untuk menjelajah dunia!',
      sfx: 'whoosh',
    ),
    StickerItemData(
      id: 'stk_mobil',
      name: 'Mobil Balap',
      illustrationKey: 'mobil',
      cost: 21,
      description: 'Brumm Brumm!',
      soundQuote: 'Brumm brumm! Mobil balap merah meluncur kencang di sirkuit!',
      sfx: 'whoosh',
    ),
    StickerItemData(
      id: 'stk_kucing',
      name: 'Sahabat Miko',
      illustrationKey: 'kucing',
      cost: 24,
      description: 'Kucing Lucu',
      soundQuote: 'Meong! Halo sahabat cilik, Miko senang bermain denganmu!',
      sfx: 'ding',
    ),
    StickerItemData(
      id: 'stk_kuda',
      name: 'Kuda Gagah',
      illustrationKey: 'kuda',
      cost: 27,
      description: 'Lari Cepat',
      soundQuote: 'Klip klop klip klop! Kuda gagah berlari kencang di padang rumput!',
      sfx: 'whoosh',
    ),
    StickerItemData(
      id: 'stk_pisang',
      name: 'Pisang Manis',
      illustrationKey: 'pisang',
      cost: 30,
      description: 'Kuning Lezat',
      soundQuote: 'Nyam! Pisang manis kuning memberi banyak energi petualang!',
      sfx: 'star',
    ),
    StickerItemData(
      id: 'stk_rumah',
      name: 'Rumah Asri',
      illustrationKey: 'rumah',
      cost: 33,
      description: 'Tempat Tinggal',
      soundQuote: 'Tok tok tok! Selamat datang di rumah ajaib yang hangat dan nyaman!',
      sfx: 'ding',
    ),
    StickerItemData(
      id: 'stk_roti',
      name: 'Roti Panggang',
      illustrationKey: 'roti',
      cost: 36,
      description: 'Wangi Gurih',
      soundQuote: 'Hmm, wangi harum roti panggang mentega sangat lezat!',
      sfx: 'star',
    ),
    StickerItemData(
      id: 'stk_ikan',
      name: 'Ikan Emas',
      illustrationKey: 'ikan',
      cost: 39,
      description: 'Berenang Lincah',
      soundQuote: 'Kecipak kecipuk! Ikan emas berenang lincah di air jernih!',
      sfx: 'star',
    ),
    StickerItemData(
      id: 'stk_bintang',
      name: 'Bintang Kejora',
      illustrationKey: 'bintang',
      cost: 42,
      description: 'Kelap Kelip',
      soundQuote: 'Tring tring! Bintang ajaib berkilau menerangi mimpi indahmu!',
      sfx: 'star',
    ),
    StickerItemData(
      id: 'stk_pesawat',
      name: 'Pesawat Terbang',
      illustrationKey: 'pesawat',
      cost: 45,
      description: 'Jelajah Angkasa',
      soundQuote: 'Wuuush! Pesawat putih menembus awan tinggi di angkasa!',
      sfx: 'whoosh',
    ),
    StickerItemData(
      id: 'stk_dino',
      name: 'Dino Cilik',
      illustrationKey: 'dino',
      cost: 48,
      description: 'Sahabat Purba',
      soundQuote: 'Rawr! Halo sahabat, Dodi si dino cilik siap bertualang!',
      sfx: 'ding',
    ),
  ];

  // ==========================================
  // PULAU BERHITUNG AJAIB (COUNTING) 3-LEVEL DATA
  // ==========================================
  static String numberToIndonesianWord(int n) {
    const words = [
      'Nol',
      'Satu',
      'Dua',
      'Tiga',
      'Empat',
      'Lima',
      'Enam',
      'Tujuh',
      'Delapan',
      'Sembilan',
      'Sepuluh',
    ];
    if (n >= 0 && n < words.length) return words[n];
    return '$n';
  }

  static const List<CountingQuestionData> countingLevel1 = [
    CountingQuestionData(
      type: 'count',
      prompt: 'Ada berapa buah APEL segar? Sentuh sambil menghitung ya!',
      itemLabel: 'apel',
      illustrationKey: 'apel',
      firstCount: 1,
      answer: 1,
      choices: [1, 2, 3],
    ),
    CountingQuestionData(
      type: 'count',
      prompt: 'Ada berapa ekor KUCING lucu? Yuk hitung satu-satu!',
      itemLabel: 'kucing',
      illustrationKey: 'kucing',
      firstCount: 2,
      answer: 2,
      choices: [1, 2, 4],
    ),
    CountingQuestionData(
      type: 'count',
      prompt: 'Hitung berapa BINTANG berkilau di langit!',
      itemLabel: 'bintang',
      illustrationKey: 'bintang',
      firstCount: 3,
      answer: 3,
      choices: [2, 3, 5],
    ),
    CountingQuestionData(
      type: 'count',
      prompt: 'Ada berapa ekor IKAN yang sedang berenang?',
      itemLabel: 'ikan',
      illustrationKey: 'ikan',
      firstCount: 4,
      answer: 4,
      choices: [3, 4, 6],
    ),
    CountingQuestionData(
      type: 'count',
      prompt: 'Hitung berapa BALON warna-warni yang terbang!',
      itemLabel: 'balon',
      illustrationKey: 'balon',
      firstCount: 5,
      answer: 5,
      choices: [4, 5, 7],
    ),
    CountingQuestionData(
      type: 'count',
      prompt: 'Ada berapa buah CERI manis di keranjang?',
      itemLabel: 'ceri',
      illustrationKey: 'ceri',
      firstCount: 6,
      answer: 6,
      choices: [5, 6, 8],
    ),
    CountingQuestionData(
      type: 'count',
      prompt: 'Hitung jumlah PISANG kuning yang lezat ini!',
      itemLabel: 'pisang',
      illustrationKey: 'pisang',
      firstCount: 7,
      answer: 7,
      choices: [6, 7, 9],
    ),
    CountingQuestionData(
      type: 'count',
      prompt: 'Ada berapa BUKU cerita ajaib di rak Miko?',
      itemLabel: 'buku',
      illustrationKey: 'buku',
      firstCount: 8,
      answer: 8,
      choices: [7, 8, 9],
    ),
    CountingQuestionData(
      type: 'count',
      prompt: 'Hitung semua BOLA ceria di lapangan bermain!',
      itemLabel: 'bola',
      illustrationKey: 'bola',
      firstCount: 9,
      answer: 9,
      choices: [7, 8, 9, 10],
    ),
    CountingQuestionData(
      type: 'count',
      prompt: 'Wah indah! Ada berapa BUNGA mekar di taman?',
      itemLabel: 'bunga',
      illustrationKey: 'bunga',
      firstCount: 10,
      answer: 10,
      choices: [8, 9, 10, 6],
    ),
  ];

  static const List<CountingQuestionData> countingLevel2 = [
    CountingQuestionData(
      type: 'add',
      prompt: '1 apel ditambah 1 apel jadi berapa ya?',
      itemLabel: 'apel',
      illustrationKey: 'apel',
      firstCount: 1,
      secondCount: 1,
      answer: 2,
      choices: [1, 2, 3],
    ),
    CountingQuestionData(
      type: 'add',
      prompt: '2 balon ditambah 1 balon jadi berapa balon?',
      itemLabel: 'balon',
      illustrationKey: 'balon',
      firstCount: 2,
      secondCount: 1,
      answer: 3,
      choices: [2, 3, 4],
    ),
    CountingQuestionData(
      type: 'add',
      prompt: '2 bola ditambah 2 bola jadi berapa bola?',
      itemLabel: 'bola',
      illustrationKey: 'bola',
      firstCount: 2,
      secondCount: 2,
      answer: 4,
      choices: [3, 4, 5],
    ),
    CountingQuestionData(
      type: 'add',
      prompt: '3 bintang ditambah 2 bintang sama dengan berapa?',
      itemLabel: 'bintang',
      illustrationKey: 'bintang',
      firstCount: 3,
      secondCount: 2,
      answer: 5,
      choices: [4, 5, 6],
    ),
    CountingQuestionData(
      type: 'add',
      prompt: '4 ikan ditambah 2 ikan jadi berapa ekor?',
      itemLabel: 'ikan',
      illustrationKey: 'ikan',
      firstCount: 4,
      secondCount: 2,
      answer: 6,
      choices: [5, 6, 7],
    ),
    CountingQuestionData(
      type: 'add',
      prompt: '3 ceri ditambah 4 ceri semuanya jadi berapa?',
      itemLabel: 'ceri',
      illustrationKey: 'ceri',
      firstCount: 3,
      secondCount: 4,
      answer: 7,
      choices: [6, 7, 8],
    ),
    CountingQuestionData(
      type: 'add',
      prompt: '5 pisang ditambah 3 pisang jadi berapa ya?',
      itemLabel: 'pisang',
      illustrationKey: 'pisang',
      firstCount: 5,
      secondCount: 3,
      answer: 8,
      choices: [7, 8, 9],
    ),
    CountingQuestionData(
      type: 'add',
      prompt: '4 kucing ditambah 5 kucing semuanya ada berapa?',
      itemLabel: 'kucing',
      illustrationKey: 'kucing',
      firstCount: 4,
      secondCount: 5,
      answer: 9,
      choices: [8, 9, 10],
    ),
    CountingQuestionData(
      type: 'add',
      prompt: '6 buku ditambah 3 buku jadi berapa buku?',
      itemLabel: 'buku',
      illustrationKey: 'buku',
      firstCount: 6,
      secondCount: 3,
      answer: 9,
      choices: [7, 9, 10],
    ),
    CountingQuestionData(
      type: 'add',
      prompt: '5 jeruk ditambah 5 jeruk sama dengan berapa?',
      itemLabel: 'jeruk',
      illustrationKey: 'jeruk',
      firstCount: 5,
      secondCount: 5,
      answer: 10,
      choices: [8, 9, 10],
    ),
  ];

  static const List<CountingQuestionData> countingLevel3 = [
    CountingQuestionData(
      type: 'subtract',
      prompt: 'Ada 3 apel, dimakan 1. Tinggal berapa apel?',
      itemLabel: 'apel',
      illustrationKey: 'apel',
      firstCount: 3,
      secondCount: 1,
      answer: 2,
      choices: [1, 2, 3],
    ),
    CountingQuestionData(
      type: 'subtract',
      prompt: 'Ada 4 bola, diambil 2. Sisa berapa bola?',
      itemLabel: 'bola',
      illustrationKey: 'bola',
      firstCount: 4,
      secondCount: 2,
      answer: 2,
      choices: [1, 2, 3],
    ),
    CountingQuestionData(
      type: 'subtract',
      prompt: 'Ada 5 balon, meletus 2. Tinggal berapa balon?',
      itemLabel: 'balon',
      illustrationKey: 'balon',
      firstCount: 5,
      secondCount: 2,
      answer: 3,
      choices: [2, 3, 4],
    ),
    CountingQuestionData(
      type: 'subtract',
      prompt: 'Ada 6 ceri, dimakan 3. Sisa berapa ceri?',
      itemLabel: 'ceri',
      illustrationKey: 'ceri',
      firstCount: 6,
      secondCount: 3,
      answer: 3,
      choices: [2, 3, 4],
    ),
    CountingQuestionData(
      type: 'subtract',
      prompt: 'Ada 7 bintang, tertutup awan 2. Sisa berapa?',
      itemLabel: 'bintang',
      illustrationKey: 'bintang',
      firstCount: 7,
      secondCount: 2,
      answer: 5,
      choices: [4, 5, 6],
    ),
    CountingQuestionData(
      type: 'subtract',
      prompt: 'Ada 8 ikan, berenang pergi 3. Tinggal berapa?',
      itemLabel: 'ikan',
      illustrationKey: 'ikan',
      firstCount: 8,
      secondCount: 3,
      answer: 5,
      choices: [4, 5, 6],
    ),
    CountingQuestionData(
      type: 'subtract',
      prompt: 'Ada 9 pisang, dibagikan 4. Sisa berapa pisang?',
      itemLabel: 'pisang',
      illustrationKey: 'pisang',
      firstCount: 9,
      secondCount: 4,
      answer: 5,
      choices: [4, 5, 6],
    ),
    CountingQuestionData(
      type: 'subtract',
      prompt: 'Ada 8 buku, dipinjam 2. Tinggal berapa buku?',
      itemLabel: 'buku',
      illustrationKey: 'buku',
      firstCount: 8,
      secondCount: 2,
      answer: 6,
      choices: [5, 6, 7],
    ),
    CountingQuestionData(
      type: 'subtract',
      prompt: 'Ada 10 bunga, dipetik 3. Sisa berapa bunga?',
      itemLabel: 'bunga',
      illustrationKey: 'bunga',
      firstCount: 10,
      secondCount: 3,
      answer: 7,
      choices: [6, 7, 8],
    ),
    CountingQuestionData(
      type: 'subtract',
      prompt: 'Ada 10 jeruk, diberikan 4. Tinggal berapa jeruk?',
      itemLabel: 'jeruk',
      illustrationKey: 'jeruk',
      firstCount: 10,
      secondCount: 4,
      answer: 6,
      choices: [5, 6, 7],
    ),
  ];

  static List<CountingQuestionData> getCountingQuestions(int level) {
    switch (level) {
      case 2:
        return countingLevel2;
      case 3:
        return countingLevel3;
      case 1:
      default:
        return countingLevel1;
    }
  }

  // ==========================================
  // KEBUN POLA & LOGIKA (LOGIC GARDEN) 3-LEVEL DATA
  // ==========================================
  static const List<LogicQuestionData> logicLevel1 = [
    LogicQuestionData(
      type: 'pattern',
      prompt: 'Lengkapi polanya! Apel, Pisang, Apel... selanjutnya apa ya?',
      sequenceKeys: ['apel', 'pisang', 'apel'],
      answer: 'pisang',
      choices: ['pisang', 'bola', 'kucing'],
    ),
    LogicQuestionData(
      type: 'pattern',
      prompt: 'Bintang, Bulan, Bintang... gambar berikutnya yang mana?',
      sequenceKeys: ['bintang', 'bulan', 'bintang'],
      answer: 'bulan',
      choices: ['bulan', 'apel', 'mobil'],
    ),
    LogicQuestionData(
      type: 'pattern',
      prompt: 'Kucing, Ikan, Kucing... ayo lanjutkan polanya!',
      sequenceKeys: ['kucing', 'ikan', 'kucing'],
      answer: 'ikan',
      choices: ['ikan', 'topi', 'bunga'],
    ),
    LogicQuestionData(
      type: 'pattern',
      prompt: 'Bola, Buku, Bola... gambar apa yang cocok selanjutnya?',
      sequenceKeys: ['bola', 'buku', 'bola'],
      answer: 'buku',
      choices: ['buku', 'ceri', 'kuda'],
    ),
    LogicQuestionData(
      type: 'pattern',
      prompt: 'Bunga, Bunga, Bintang, Bunga, Bunga... selanjutnya apa?',
      sequenceKeys: ['bunga', 'bunga', 'bintang', 'bunga', 'bunga'],
      answer: 'bintang',
      choices: ['bintang', 'pisang', 'ikan'],
    ),
    LogicQuestionData(
      type: 'pattern',
      prompt: 'Apel, Apel, Jeruk, Apel, Apel... ayo tebak berikutnya!',
      sequenceKeys: ['apel', 'apel', 'jeruk', 'apel', 'apel'],
      answer: 'jeruk',
      choices: ['jeruk', 'bola', 'buku'],
    ),
    LogicQuestionData(
      type: 'pattern',
      prompt: 'Mobil, Sepeda, Pesawat, Mobil, Sepeda... selanjutnya?',
      sequenceKeys: ['mobil', 'sepeda', 'pesawat', 'mobil', 'sepeda'],
      answer: 'pesawat',
      choices: ['pesawat', 'apel', 'kucing'],
    ),
    LogicQuestionData(
      type: 'pattern',
      prompt: 'Ceri, Pisang, Jeruk, Ceri, Pisang... lengkapi polanya!',
      sequenceKeys: ['ceri', 'pisang', 'jeruk', 'ceri', 'pisang'],
      answer: 'jeruk',
      choices: ['jeruk', 'domba', 'topi'],
    ),
  ];

  static const List<LogicQuestionData> logicLevel2 = [
    LogicQuestionData(
      type: 'sort',
      prompt: 'Masukkan APEL ke keranjang kelompok yang tepat!',
      itemKey: 'apel',
      itemLabel: 'APEL',
      answer: 'buah',
      choices: ['buah', 'hewan', 'kendaraan'],
    ),
    LogicQuestionData(
      type: 'sort',
      prompt: 'KUCING termasuk kelompok yang mana ya?',
      itemKey: 'kucing',
      itemLabel: 'KUCING',
      answer: 'hewan',
      choices: ['buah', 'hewan', 'kendaraan'],
    ),
    LogicQuestionData(
      type: 'sort',
      prompt: 'Masukkan MOBIL ke keranjang yang sesuai!',
      itemKey: 'mobil',
      itemLabel: 'MOBIL',
      answer: 'kendaraan',
      choices: ['buah', 'hewan', 'kendaraan'],
    ),
    LogicQuestionData(
      type: 'sort',
      prompt: 'PISANG masuk ke keranjang yang mana?',
      itemKey: 'pisang',
      itemLabel: 'PISANG',
      answer: 'buah',
      choices: ['buah', 'hewan', 'kendaraan'],
    ),
    LogicQuestionData(
      type: 'sort',
      prompt: 'IKAN berenang lincah! Masuk kelompok apa ya?',
      itemKey: 'ikan',
      itemLabel: 'IKAN',
      answer: 'hewan',
      choices: ['buah', 'hewan', 'kendaraan'],
    ),
    LogicQuestionData(
      type: 'sort',
      prompt: 'PESAWAT terbang di angkasa! Pilih keranjangnya!',
      itemKey: 'pesawat',
      itemLabel: 'PESAWAT',
      answer: 'kendaraan',
      choices: ['buah', 'hewan', 'kendaraan'],
    ),
    LogicQuestionData(
      type: 'sort',
      prompt: 'WORTEL renyah dan sehat! Masuk kelompok mana?',
      itemKey: 'wortel',
      itemLabel: 'WORTEL',
      answer: 'buah',
      choices: ['buah', 'hewan', 'kendaraan'],
    ),
    LogicQuestionData(
      type: 'sort',
      prompt: 'DOMBA berbulu lembut! Masukkan ke kelompok yang tepat!',
      itemKey: 'domba',
      itemLabel: 'DOMBA',
      answer: 'hewan',
      choices: ['buah', 'hewan', 'kendaraan'],
    ),
  ];

  static const List<LogicQuestionData> logicLevel3 = [
    LogicQuestionData(
      type: 'compare',
      prompt: 'Bandingkan keranjang kiri dan kanan! Keranjang kiri lebih banyak, lebih sedikit, atau sama?',
      leftKey: 'apel',
      leftCount: 4,
      rightKey: 'apel',
      rightCount: 2,
      answer: 'more',
      choices: ['more', 'less', 'equal'],
    ),
    LogicQuestionData(
      type: 'compare',
      prompt: 'Lihat bintang di kiri dan kanan! Jumlah kiri dibanding kanan bagaimana?',
      leftKey: 'bintang',
      leftCount: 2,
      rightKey: 'bintang',
      rightCount: 5,
      answer: 'less',
      choices: ['more', 'less', 'equal'],
    ),
    LogicQuestionData(
      type: 'compare',
      prompt: 'Hitung ikan di kedua keranjang! Apakah sama banyak?',
      leftKey: 'ikan',
      leftCount: 3,
      rightKey: 'ikan',
      rightCount: 3,
      answer: 'equal',
      choices: ['more', 'less', 'equal'],
    ),
    LogicQuestionData(
      type: 'compare',
      prompt: 'Bandingkan jumlah ceri di kiri dengan yang di kanan!',
      leftKey: 'ceri',
      leftCount: 6,
      rightKey: 'ceri',
      rightCount: 3,
      answer: 'more',
      choices: ['more', 'less', 'equal'],
    ),
    LogicQuestionData(
      type: 'compare',
      prompt: 'Ada 1 kucing di kiri dan 4 kucing di kanan. Keranjang kiri...',
      leftKey: 'kucing',
      leftCount: 1,
      rightKey: 'kucing',
      rightCount: 4,
      answer: 'less',
      choices: ['more', 'less', 'equal'],
    ),
    LogicQuestionData(
      type: 'compare',
      prompt: 'Hitung bola di kiri dan kanan! Mana jawaban yang tepat?',
      leftKey: 'bola',
      leftCount: 4,
      rightKey: 'bola',
      rightCount: 4,
      answer: 'equal',
      choices: ['more', 'less', 'equal'],
    ),
    LogicQuestionData(
      type: 'compare',
      prompt: 'Keranjang kiri punya 7 pisang, kanan punya 4 pisang. Keranjang kiri...',
      leftKey: 'pisang',
      leftCount: 7,
      rightKey: 'pisang',
      rightCount: 4,
      answer: 'more',
      choices: ['more', 'less', 'equal'],
    ),
    LogicQuestionData(
      type: 'compare',
      prompt: 'Bandingkan buku di kiri (3) dengan di kanan (6)!',
      leftKey: 'buku',
      leftCount: 3,
      rightKey: 'buku',
      rightCount: 6,
      answer: 'less',
      choices: ['more', 'less', 'equal'],
    ),
  ];

  static List<LogicQuestionData> getLogicQuestions(int level) {
    switch (level) {
      case 2:
        return logicLevel2;
      case 3:
        return logicLevel3;
      case 1:
      default:
        return logicLevel1;
    }
  }
}
