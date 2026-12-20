import 'dart:async';

import 'package:flutter/material.dart';

import '../data/student.dart';
import '../services/api_client.dart';
import '../services/student_service.dart';

String _formatDate(DateTime? d) => d == null
    ? '-'
    : '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';

class Students extends StatefulWidget {
  const Students({super.key});

  @override
  State<Students> createState() => _StudentsState();
}

class _StudentsState extends State<Students> {
  final StudentService _service = StudentService();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchTimer;
  int _lastRequest = 0;

  List<Student> _students = [];
  int? _count;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    _service.close();
    super.dispose();
  }

  // Loads the list (all students, or the search result) and the total
  Future<void> _load() async {
    final request = ++_lastRequest;
    final nom = _searchController.text.trim();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final (students, count) = await (
        nom.isEmpty ? _service.getAll() : _service.search(nom),
        _service.count(),
      ).wait;
      // Ignore the answer if the page was closed or a newer search started
      if (!mounted || request != _lastRequest) return;
      setState(() {
        _students = students;
        _count = count;
        _loading = false;
      });
    } on ParallelWaitError catch (e) {
      if (!mounted || request != _lastRequest) return;
      final (listError, countError) = e.errors as (AsyncError?, AsyncError?);
      setState(() {
        _error = '${(listError ?? countError)?.error}';
        _loading = false;
      });
    }
  }

  // Waits until the user stops typing before calling the server
  void _onSearchChanged(String _) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 400), _load);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm([Student? student]) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _StudentForm(service: _service, student: student),
    );
    if (saved != true || !mounted) return;
    _showMessage(student == null ? 'Étudiant ajouté' : 'Étudiant modifié');
    _load();
  }

  Future<void> _edit(Student student) async {
    try {
      // Get the latest version from the server before editing
      final latest = await _service.getById(student.id!);
      if (mounted) await _openForm(latest);
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    }
  }

  Future<void> _delete(Student student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text('Supprimer ${student.prenom} ${student.nom} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _service.delete(student.id!);
      if (!mounted) return;
      _showMessage('Étudiant supprimé');
      _load();
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    }
  }

  Widget _buildList() {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, color: Colors.red)),
            const SizedBox(height: 15),
            ElevatedButton(onPressed: _load, child: const Text('Réessayer')),
          ],
        ),
      );
    }
    if (_students.isEmpty) {
      return _loading
          ? const Center(child: CircularProgressIndicator())
          : const Center(
              child: Text('Aucun étudiant', style: TextStyle(fontSize: 20)));
    }
    return ListView.builder(
      // Space so that the + button does not hide the last student
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.person, color: Colors.green, size: 35),
            title: Text('${student.prenom} ${student.nom}',
                style: const TextStyle(fontSize: 20, color: Colors.green)),
            subtitle: Text('Né(e) le : ${_formatDate(student.dateNaissance)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Modifier',
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _edit(student),
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _delete(student),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.school, color: Colors.green, size: 45),
            SizedBox(width: 15),
            Text('Students',
                style: TextStyle(fontSize: 35, color: Colors.green)),
          ],
        ),
        backgroundColor: Colors.amberAccent,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh, color: Colors.green),
            onPressed: _load,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Ajouter',
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
                labelText: 'Rechercher par nom',
              ),
              onChanged: _onSearchChanged,
            ),
            const SizedBox(height: 10),
            Text('Total : ${_count ?? '-'} étudiants',
                style: const TextStyle(fontSize: 20, color: Colors.green)),
            const SizedBox(height: 10),
            Expanded(child: _buildList()),
          ],
        ),
      ),
    );
  }
}

/// Dialog to add a student, or to edit [student] when it is given.
/// It stays open if the server returns an error, so nothing typed is lost.
class _StudentForm extends StatefulWidget {
  final StudentService service;
  final Student? student;

  const _StudentForm({required this.service, this.student});

  @override
  State<_StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends State<_StudentForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.student?.nom);
  late final _prenom = TextEditingController(text: widget.student?.prenom);
  late DateTime? _date = widget.student?.dateNaissance;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nom.dispose();
    _prenom.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Champ obligatoire' : null;

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime(2004),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final student = Student(
      nom: _nom.text.trim(),
      prenom: _prenom.text.trim(),
      dateNaissance: _date,
    );
    try {
      final id = widget.student?.id;
      if (id == null) {
        await widget.service.create(student);
      } else {
        await widget.service.update(id, student);
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(widget.student == null
          ? 'Ajouter un étudiant'
          : "Modifier l'étudiant"),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nom,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nom'),
              validator: _required,
            ),
            TextFormField(
              controller: _prenom,
              decoration: const InputDecoration(labelText: 'Prénom'),
              validator: _required,
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month),
              label: Text('Date de naissance : ${_formatDate(_date)}'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 15),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
