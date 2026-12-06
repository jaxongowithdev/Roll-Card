enum BookKind {
  studio,
  recital,
  fakebook;

  String get label => switch (this) {
        BookKind.studio => 'Color',
        BookKind.recital => 'Black',
        BookKind.fakebook => 'Slide',
      };

  static BookKind parse(String? raw) {
    return BookKind.values.firstWhere(
      (kind) => kind.name == raw,
      orElse: () => BookKind.studio,
    );
  }
}

enum PartMark {
  sound,
  torn,
  restock;

  String get label => switch (this) {
        PartMark.sound => 'Exposed',
        PartMark.torn => 'Developed',
        PartMark.restock => 'Sleeved',
      };

  static PartMark parse(String? raw) {
    return PartMark.values.firstWhere(
      (mark) => mark.name == raw,
      orElse: () => PartMark.sound,
    );
  }
}

class PracticeBook {
  const PracticeBook({
    required this.id,
    required this.title,
    required this.kind,
    this.note = '',
  });

  final String id;
  final String title;
  final BookKind kind;
  final String note;

  PracticeBook copyWith({String? title, BookKind? kind, String? note}) {
    return PracticeBook(
      id: id,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'kind': kind.name,
        'note': note,
      };

  factory PracticeBook.fromJson(Map<String, dynamic> json) {
    return PracticeBook(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      kind: BookKind.parse(json['kind'] as String?),
      note: json['note'] as String? ?? '',
    );
  }
}

class ScorePiece {
  const ScorePiece({
    required this.id,
    required this.bookId,
    required this.title,
    this.composer = '',
    this.movement = '',
    this.note = '',
    this.onProgramme = false,
    this.starred = false,
    this.inCue = false,
    this.cueOrder = -1,
    this.mark = PartMark.sound,
  });

  final String id;
  final String bookId;
  final String title;
  final String composer;
  final String movement;
  final String note;
  final bool onProgramme;
  final bool starred;
  final bool inCue;
  final int cueOrder;
  final PartMark mark;

  ScorePiece copyWith({
    String? bookId,
    String? title,
    String? composer,
    String? movement,
    String? note,
    bool? onProgramme,
    bool? starred,
    bool? inCue,
    int? cueOrder,
    PartMark? mark,
  }) {
    return ScorePiece(
      id: id,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      composer: composer ?? this.composer,
      movement: movement ?? this.movement,
      note: note ?? this.note,
      onProgramme: onProgramme ?? this.onProgramme,
      starred: starred ?? this.starred,
      inCue: inCue ?? this.inCue,
      cueOrder: cueOrder ?? this.cueOrder,
      mark: mark ?? this.mark,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookId': bookId,
        'title': title,
        'composer': composer,
        'movement': movement,
        'note': note,
        'onProgramme': onProgramme,
        'starred': starred,
        'inCue': inCue,
        'cueOrder': cueOrder,
        'mark': mark.name,
      };

  factory ScorePiece.fromJson(Map<String, dynamic> json) {
    return ScorePiece(
      id: json['id'] as String,
      bookId: json['bookId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      composer: json['composer'] as String? ?? '',
      movement: json['movement'] as String? ?? '',
      note: json['note'] as String? ?? '',
      onProgramme: json['onProgramme'] as bool? ?? false,
      starred: json['starred'] as bool? ?? false,
      inCue: json['inCue'] as bool? ?? false,
      cueOrder: json['cueOrder'] as int? ?? -1,
      mark: PartMark.parse(json['mark'] as String?),
    );
  }
}

class HallData {
  const HallData({
    required this.books,
    required this.pieces,
    required this.light,
    required this.overtureSeen,
  });

  final List<PracticeBook> books;
  final List<ScorePiece> pieces;

  /// `ivory`, `concert`, or `phone`.
  final String light;
  final bool overtureSeen;

  factory HallData.empty() => const HallData(
        books: [],
        pieces: [],
        light: 'phone',
        overtureSeen: false,
      );

  List<ScorePiece> get programme =>
      pieces.where((piece) => piece.onProgramme).toList();

  List<ScorePiece> get starred =>
      pieces.where((piece) => piece.starred).toList();

  List<ScorePiece> get tempo =>
      pieces.where((piece) => piece.mark != PartMark.sound).toList();

  List<ScorePiece> get cuePieces {
    final cue = pieces.where((piece) => piece.inCue).toList();
    cue.sort((a, b) => a.cueOrder.compareTo(b.cueOrder));
    return cue;
  }

  List<ScorePiece> piecesIn(String bookId) =>
      pieces.where((piece) => piece.bookId == bookId).toList();

  PracticeBook? bookById(String id) {
    for (final book in books) {
      if (book.id == id) return book;
    }
    return null;
  }

  HallData copyWith({
    List<PracticeBook>? books,
    List<ScorePiece>? pieces,
    String? light,
    bool? overtureSeen,
  }) {
    return HallData(
      books: books ?? this.books,
      pieces: pieces ?? this.pieces,
      light: light ?? this.light,
      overtureSeen: overtureSeen ?? this.overtureSeen,
    );
  }

  Map<String, dynamic> toJson() => {
        'app': 'Roll Card',
        'version': 1,
        'light': light,
        'overtureSeen': overtureSeen,
        'books': books.map((book) => book.toJson()).toList(),
        'pieces': pieces.map((piece) => piece.toJson()).toList(),
      };

  Map<String, dynamic> toCatalog() => {
        'app': 'Roll Card',
        'version': 1,
        'light': light,
        'books': books.map((book) => book.toJson()).toList(),
        'pieces': pieces.map((piece) => piece.toJson()).toList(),
      };

  factory HallData.fromJson(Map<String, dynamic> json) {
    if (json['app'] != 'Roll Card') {
      throw const FormatException('Not a Roll Card log');
    }
    final books = (json['books'] as List<dynamic>? ?? [])
        .map((item) => PracticeBook.fromJson(item as Map<String, dynamic>))
        .toList();
    final pieces = (json['pieces'] as List<dynamic>? ?? [])
        .map((item) => ScorePiece.fromJson(item as Map<String, dynamic>))
        .toList();
    final light = json['light'] as String? ?? 'phone';
    return HallData(
      books: books,
      pieces: pieces,
      light: light == 'ivory' || light == 'concert' || light == 'phone'
          ? light
          : 'phone',
      overtureSeen: json['overtureSeen'] as bool? ?? true,
    );
  }
}

String newHallId() => DateTime.now().microsecondsSinceEpoch.toString();
