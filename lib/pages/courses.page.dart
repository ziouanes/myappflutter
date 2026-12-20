import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/course.dart';
import '../services/api_client.dart';
import '../services/course_service.dart';

class Courses extends StatefulWidget {
  const Courses({super.key});

  @override
  State<Courses> createState() => _CoursesState();
}

class _CoursesState extends State<Courses> {
  final CourseService _service = CourseService();

  List<Course> _courses = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _service.close();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final courses = await _service.getAll();
      if (mounted) setState(() => _courses = courses);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
    if (mounted) setState(() => _loading = false);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm([Course? course]) async {
    // The API has no list of professors: use those found in the courses
    final profs = <int, String>{
      for (final c in [..._courses, ?course])
        if (c.idProf != null) c.idProf!: c.prof,
    };
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          _CourseForm(service: _service, profs: profs, course: course),
    );
    if (saved != true || !mounted) return;
    _showMessage(course == null ? 'Cours ajouté' : 'Cours modifié');
    _load();
  }

  Future<void> _edit(Course course) async {
    try {
      // Get the latest version from the server before editing
      final latest = await _service.getById(course.id!);
      if (mounted) await _openForm(latest);
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    }
  }

  Future<void> _delete(Course course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer'),
        content: Text('Supprimer le cours ${course.titre} ?'),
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
      await _service.delete(course.id!);
      if (!mounted) return;
      _showMessage('Cours supprimé');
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
    if (_courses.isEmpty) {
      return Center(
        child: _loading
            ? const CircularProgressIndicator()
            : const Text('Aucun cours', style: TextStyle(fontSize: 20)),
      );
    }
    return ListView.builder(
      // Space so that the + button does not hide the last course
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: _courses.length,
      itemBuilder: (context, index) {
        final course = _courses[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.menu_book, color: Colors.green, size: 35),
            title: Text(course.titre,
                style: const TextStyle(fontSize: 20, color: Colors.green)),
            subtitle: Text([
              'Prof : ${course.prof}',
              if (course.heures != null) 'Durée : ${course.heures} h',
              ?course.description,
            ].join('\n')),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Modifier',
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _edit(course),
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _delete(course),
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
            Icon(Icons.menu_book, color: Colors.green, size: 45),
            SizedBox(width: 15),
            Text('Courses',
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
        // Wait for the courses: the form needs their professors
        onPressed: _loading || _error != null ? null : _openForm,
        child: const Icon(Icons.add),
      ),
      body: Padding(padding: const EdgeInsets.all(15), child: _buildList()),
    );
  }
}

/// Dialog to add a course, or to edit [course] when it is given.
/// It stays open if the server returns an error, so nothing typed is lost.
class _CourseForm extends StatefulWidget {
  final CourseService service;
  final Map<int, String> profs; // id -> name
  final Course? course;

  const _CourseForm({required this.service, required this.profs, this.course});

  @override
  State<_CourseForm> createState() => _CourseFormState();
}

class _CourseFormState extends State<_CourseForm> {
  final _formKey = GlobalKey<FormState>();
  late final _titre = TextEditingController(text: widget.course?.titre);
  late final _description =
      TextEditingController(text: widget.course?.description);
  late final _heures =
      TextEditingController(text: widget.course?.heures?.toString());
  late int? _idProf = widget.course?.idProf;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _titre.dispose();
    _description.dispose();
    _heures.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final description = _description.text.trim();
    final course = Course(
      titre: _titre.text.trim(),
      description: description.isEmpty ? null : description,
      heures: int.tryParse(_heures.text),
      idProf: _idProf,
    );
    try {
      final id = widget.course?.id;
      if (id == null) {
        await widget.service.create(course);
      } else {
        await widget.service.update(id, course);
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
    // The server accepts at most 255 characters
    final maxLength = [LengthLimitingTextInputFormatter(255)];
    return AlertDialog(
      scrollable: true,
      title: Text(
          widget.course == null ? 'Ajouter un cours' : 'Modifier le cours'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titre,
              autofocus: true,
              inputFormatters: maxLength,
              decoration: const InputDecoration(labelText: 'Titre'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Champ obligatoire'
                  : null,
            ),
            TextFormField(
              controller: _description,
              inputFormatters: maxLength,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextFormField(
              controller: _heures,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
              decoration: const InputDecoration(labelText: "Nombre d'heures"),
            ),
            DropdownButtonFormField<int?>(
              initialValue: _idProf,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Professeur'),
              items: [
                const DropdownMenuItem(child: Text('Aucun professeur')),
                for (final prof in widget.profs.entries)
                  DropdownMenuItem(value: prof.key, child: Text(prof.value)),
              ],
              onChanged: (id) => _idProf = id,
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
