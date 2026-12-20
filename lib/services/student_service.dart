import '../data/student.dart';
import 'api_client.dart';

class StudentService {
  final _api = ApiClient('students', errorMessages: const {
    400: 'Le nom et le prénom sont obligatoires',
    404: 'Étudiant introuvable',
    409: 'Cet étudiant est inscrit à des cours : suppression impossible',
  });

  void close() => _api.close();

  Future<List<Student>> getAll() async => _toList(await _api.get());

  Future<Student> getById(int id) async =>
      Student.fromJson(await _api.get('/$id'));

  Future<List<Student>> search(String nom) async => _toList(
      await _api.get('/search?nom=${Uri.encodeQueryComponent(nom)}'));

  Future<int> count() async => (await _api.get('/count'))['count'];

  Future<void> create(Student s) => _api.post(s.toJson());

  Future<void> update(int id, Student s) => _api.put(id, s.toJson());

  Future<void> delete(int id) => _api.delete(id);

  List<Student> _toList(dynamic json) =>
      (json as List).map((e) => Student.fromJson(e)).toList();
}
