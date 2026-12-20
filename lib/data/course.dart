class Course {
  final int? id; // null until the server has created the course
  final String titre;
  final String? description;
  final int? heures;
  final int? idProf; // a course may have no professor
  final String? nomProf;
  final String? prenomProf;

  const Course({
    this.id,
    required this.titre,
    this.description,
    this.heures,
    this.idProf,
    this.nomProf,
    this.prenomProf,
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
        id: json['id'],
        titre: json['titre'] ?? '',
        description: json['description'],
        heures: json['heures'],
        idProf: json['idProf'],
        nomProf: json['nomProf'],
        prenomProf: json['prenomProf'],
      );

  String get prof => idProf == null
      ? 'Aucun professeur'
      : '${prenomProf ?? ''} ${nomProf ?? ''}'.trim();

  // The professor's name is not sent: the server finds it with idProf
  Map<String, dynamic> toJson() => {
        'titre': titre,
        'description': description,
        'heures': heures,
        'idProf': idProf,
      };
}
