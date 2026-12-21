String _capitalize(String s) {
  if (s.isEmpty) return s;
  return s
      .split(' ')
      .map(
        (w) => w.isEmpty
            ? w
            : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
      )
      .join(' ');
}

/// A student as the REST service returns it.
///
/// The fields mirror the `etudiants` table of `db_isi_fta`
/// (ID_ETUDIANT, NOM_ETUDIANT, PRENOM_ETUDIANT, ADRESSE_ETUDIANT,
/// TEL_ETUDIANT), which is what the service exposes.
class Student {
  final int? id;
  final String nom;
  final String prenom;
  final String adresse;
  final String telephone;

  Student({
    this.id,
    required this.nom,
    required this.prenom,
    required this.adresse,
    required this.telephone,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      nom: _capitalize(json['nom'] ?? ''),
      prenom: _capitalize(json['prenom'] ?? ''),
      adresse: json['adresse'] ?? '',
      telephone: json['telephone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': _capitalize(nom),
      'prenom': _capitalize(prenom),
      'adresse': adresse,
      'telephone': telephone,
    };
  }

  /// "Youssef ALAMI", the way the list and the detail header show it.
  String get fullName => '$prenom ${nom.toUpperCase()}';

  String get initials {
    final a = prenom.isNotEmpty ? prenom[0] : '';
    final b = nom.isNotEmpty ? nom[0] : '';
    return '$a$b'.toUpperCase();
  }

  Student copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? adresse,
    String? telephone,
  }) {
    return Student(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      adresse: adresse ?? this.adresse,
      telephone: telephone ?? this.telephone,
    );
  }
}

/// One mark, with the subject it belongs to.
///
/// The service joins `notes` with `matiere`, so the subject's code, name and
/// teaching hours arrive with the mark itself.
class StudentNote {
  final String code;
  final String designation;
  final double volumeHoraire;
  final double note;

  StudentNote({
    required this.code,
    required this.designation,
    required this.volumeHoraire,
    required this.note,
  });

  factory StudentNote.fromJson(Map<String, dynamic> json) {
    return StudentNote(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
      volumeHoraire: (json['volumeHoraire'] ?? 0).toDouble(),
      note: (json['note'] ?? 0).toDouble(),
    );
  }

  /// The subject name when the service supplied one, the code otherwise.
  String get label => designation.isNotEmpty ? designation : code;

  bool get isPass => note >= 10;
}

/// A subject offered by the school.
class Matiere {
  final String code;
  final String designation;
  final double volumeHoraire;

  Matiere({
    required this.code,
    required this.designation,
    required this.volumeHoraire,
  });

  factory Matiere.fromJson(Map<String, dynamic> json) {
    return Matiere(
      code: json['code'] ?? '',
      designation: json['designation'] ?? '',
      volumeHoraire: (json['volumeHoraire'] ?? 0).toDouble(),
    );
  }
}

/// The mention that goes with an average, on the usual /20 scale.
String mentionFor(double moyenne) {
  if (moyenne >= 16) return 'Très bien';
  if (moyenne >= 14) return 'Bien';
  if (moyenne >= 12) return 'Assez bien';
  if (moyenne >= 10) return 'Passable';
  return 'Insuffisant';
}
