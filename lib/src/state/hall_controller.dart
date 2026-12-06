import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/hall_data.dart';

const _storageKey = 'spoke_card_v1';

final hallProvider = StateNotifierProvider<HallNotifier, HallData?>((ref) {
  return HallNotifier();
});

final hallTabProvider = StateProvider<int>((ref) => 0);

final bookFilterProvider = StateProvider<BookKind?>((ref) => null);

class HallNotifier extends StateNotifier<HallData?> {
  HallNotifier() : super(null) {
    _load();
  }

  SharedPreferences? _prefs;

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      state = HallData.empty();
      return;
    }
    try {
      state = HallData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      state = HallData.empty();
    }
  }

  Future<void> _persist() async {
    final data = state;
    if (data == null) return;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_storageKey, jsonEncode(data.toJson()));
  }

  void _emit(HallData data) {
    state = data;
    _persist();
  }

  void finishOverture() {
    final data = state;
    if (data == null) return;
    _emit(data.copyWith(overtureSeen: true));
  }

  void setLight(String light) {
    final data = state;
    if (data == null) return;
    _emit(data.copyWith(light: light));
  }

  void addBook(PracticeBook book) {
    final data = state;
    if (data == null) return;
    _emit(data.copyWith(books: [...data.books, book]));
  }

  void updateBook(PracticeBook book) {
    final data = state;
    if (data == null) return;
    _emit(data.copyWith(books: [
      for (final item in data.books) item.id == book.id ? book : item,
    ]));
  }

  void deleteBook(String id) {
    final data = state;
    if (data == null) return;
    _emit(data.copyWith(
      books: data.books.where((book) => book.id != id).toList(),
      pieces: data.pieces.where((piece) => piece.bookId != id).toList(),
    ));
  }

  int _nextCue(HallData data) {
    final orders = data.pieces.where((piece) => piece.inCue).map((p) => p.cueOrder);
    if (orders.isEmpty) return 0;
    return orders.reduce((a, b) => a > b ? a : b) + 1;
  }

  void addPiece(ScorePiece piece) {
    final data = state;
    if (data == null) return;
    final next = piece.inCue ? piece.copyWith(cueOrder: _nextCue(data)) : piece;
    _emit(data.copyWith(pieces: [...data.pieces, next]));
  }

  void updatePiece(ScorePiece piece) {
    final data = state;
    if (data == null) return;
    ScorePiece? previous;
    for (final item in data.pieces) {
      if (item.id == piece.id) {
        previous = item;
        break;
      }
    }
    var next = piece;
    if (next.inCue && previous?.inCue != true) {
      next = next.copyWith(cueOrder: _nextCue(data));
    }
    _emit(data.copyWith(pieces: [
      for (final item in data.pieces) item.id == next.id ? next : item,
    ]));
  }

  void deletePiece(String id) {
    final data = state;
    if (data == null) return;
    _emit(data.copyWith(
      pieces: data.pieces.where((piece) => piece.id != id).toList(),
    ));
  }

  void reorderCue(int oldIndex, int newIndex) {
    final data = state;
    if (data == null) return;
    final cue = [...data.cuePieces];
    if (oldIndex < 0 || oldIndex >= cue.length) return;
    if (newIndex < 0 || newIndex >= cue.length) return;
    final moved = cue.removeAt(oldIndex);
    cue.insert(newIndex, moved);
    final order = {for (var i = 0; i < cue.length; i++) cue[i].id: i};
    _emit(data.copyWith(pieces: [
      for (final piece in data.pieces)
        order.containsKey(piece.id)
            ? piece.copyWith(cueOrder: order[piece.id]!)
            : piece,
    ]));
  }

  String exportCatalog() {
    final data = state ?? HallData.empty();
    return const JsonEncoder.withIndent('  ').convert(data.toCatalog());
  }

  void restoreCatalog(String raw) {
    final data = state;
    if (data == null) return;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Not a Spoke Card log');
    }
    final incoming = HallData.fromJson(decoded);
    _emit(incoming.copyWith(overtureSeen: true));
  }
}
