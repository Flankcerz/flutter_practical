import 'package:flutter/material.dart';

import '../models/note.dart';
import '../services/notes_repository.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _repository = NotesRepository();
  List<Note> _notes = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _run(() async {});
  }

  /// Виконує дію, перечитує список і показує помилку замість падіння.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      final notes = await _repository.load();
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  Future<void> _edit([Note? note]) async {
    var title = note?.title ?? '';
    var body = note?.body ?? '';

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(note == null ? 'Нова нотатка' : 'Редагування'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: title,
              onChanged: (v) => title = v,
              decoration: const InputDecoration(labelText: 'Заголовок'),
            ),
            TextFormField(
              initialValue: body,
              onChanged: (v) => body = v,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Текст'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await _run(
      () => _repository.save(
        Note(
          id: note?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
          title: title,
          body: body,
          updatedAt: DateTime.now(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Нотатки')),
      body: _error != null
          ? Center(child: Text(_error!))
          : ListView(
              children: [
                for (final note in _notes)
                  ListTile(
                    title: Text(note.title),
                    subtitle: Text(note.body),
                    onTap: () => _edit(note),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () =>
                          _run(() => _repository.delete(note.id)),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _edit,
        child: const Icon(Icons.add),
      ),
    );
  }
}
