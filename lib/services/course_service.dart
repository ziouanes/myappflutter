import '../data/course.dart';
import 'api_client.dart';

class CourseService {
  final _api = ApiClient('courses', errorMessages: const {
    400: 'Données invalides : vérifiez le titre, les heures et le professeur',
    404: 'Cours introuvable',
    409: 'Des étudiants sont inscrits à ce cours : suppression impossible',
  });

  void close() => _api.close();

  Future<List<Course>> getAll() async =>
      (await _api.get() as List).map((e) => Course.fromJson(e)).toList();

  Future<Course> getById(int id) async =>
      Course.fromJson(await _api.get('/$id'));

  Future<void> create(Course c) => _api.post(c.toJson());

  Future<void> update(int id, Course c) => _api.put(id, c.toJson());

  Future<void> delete(int id) => _api.delete(id);
}
