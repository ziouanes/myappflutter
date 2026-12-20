class Student {
  final int? id; // null until the server has created the student
  final String nom;
  final String prenom;
  final DateTime? dateNaissance;

  const Student({
    this.id,
    required this.nom,
    required this.prenom,
    this.dateNaissance,
  });

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        id: json['id'],
        nom: json['nom'] ?? '',
        prenom: json['prenom'] ?? '',
        dateNaissance: DateTime.tryParse(json['dateNaissance'] ?? ''),
      );

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'prenom': prenom,
        // The server expects yyyy-MM-dd
        'dateNaissance': dateNaissance?.toIso8601String().substring(0, 10),
      };
}
