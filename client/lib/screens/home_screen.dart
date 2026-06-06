import 'package:flutter/material.dart';

import '../services/notes_client.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final NotesService _notes;
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  // Notes from the server. Once codegen is wired, the list will be `List<Note>`.
  final List<_LocalNote> _notesList = [];

  @override
  void initState() {
    super.initState();
    _notes = NotesService();
  }

  @override
  void dispose() {
    _notes.shutdown();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    setState(() {
      _notesList.insert(
        0,
        _LocalNote(title: _titleCtrl.text.trim(), body: _bodyCtrl.text.trim()),
      );
      _titleCtrl.clear();
      _bodyCtrl.clear();
    });
    // TODO: after codegen, replace local state with:
    //   await _notes.createNote(title, body);
    //   (and subscribe to watchNotes for live updates)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes — Flutter ⇄ Rust gRPC')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _bodyCtrl,
              decoration: const InputDecoration(labelText: 'Body'),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _create, child: const Text('Create note')),
            const SizedBox(height: 24),
            const Divider(),
            Expanded(
              child: _notesList.isEmpty
                  ? const Center(
                      child: Text(
                        'No notes yet — create one above.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _notesList.length,
                      itemBuilder: (_, i) {
                        final n = _notesList[i];
                        return ListTile(
                          title: Text(n.title),
                          subtitle: Text(n.body),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalNote {
  final String title;
  final String body;
  _LocalNote({required this.title, required this.body});
}
