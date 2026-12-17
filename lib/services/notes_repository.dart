import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/note.dart';

class NotesException implements Exception {
  final String message;
  NotesException(this.message);

  @override
  String toString() => message;
}

/// Завдання 2: нотатки в JSON-файлі в директорії документів.
class NotesRepository {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/notes.json');
  }

  Future<List<Note>> load() async {
    final file = await _file();
    if (!await file.exists()) return [];

    try {
      final data = jsonDecode(await file.readAsString()) as List<dynamic>;
      return data
          .map((e) => Note.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FileSystemException {
      throw NotesException('Не вдалося прочитати файл нотаток');
    } on FormatException {
      throw NotesException('Файл нотаток пошкоджений');
    } on TypeError {
      throw NotesException('Файл нотаток має неправильну структуру');
    }
  }

  /// Створює нову нотатку або оновлює наявну з тим самим id.
  Future<void> save(Note note) async {
    final notes = await load();
    final index = notes.indexWhere((n) => n.id == note.id);
    if (index == -1) {
      notes.add(note);
    } else {
      notes[index] = note;
    }
    await _write(notes);
  }

  Future<void> delete(String id) async {
    final notes = await load();
    notes.removeWhere((n) => n.id == id);
    await _write(notes);
  }

  Future<void> _write(List<Note> notes) async {
    final file = await _file();
    // Спочатку тимчасовий файл, щоб не зіпсувати основний при збої.
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(
      jsonEncode(notes.map((n) => n.toJson()).toList()),
      flush: true,
    );
    await temp.rename(file.path);
  }
}
