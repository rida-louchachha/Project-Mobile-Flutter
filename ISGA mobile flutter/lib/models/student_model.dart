String _capitalize(String s) {
  if (s.isEmpty) return s;
  return s
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
      .join(' ');
}

class Student {
  final int? id;
  final String cne;
  final String nom;
  final String prenom;
  final String email;
  final String dateNaissance;
  final String statut;

  Student({
    this.id,
    required this.cne,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.dateNaissance,
    required this.statut,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      cne: json['cne'] ?? '',
      nom: _capitalize(json['nom'] ?? ''),
      prenom: _capitalize(json['prenom'] ?? ''),
      email: json['email'] ?? '',
      dateNaissance: json['dateNaissance'] ?? '',
      statut: json['statut'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cne': cne,
      'nom': _capitalize(nom),
      'prenom': _capitalize(prenom),
      'email': email,
      'dateNaissance': dateNaissance,
      'statut': statut,
    };
  }

  Student copyWith({
    int? id,
    String? cne,
    String? nom,
    String? prenom,
    String? email,
    String? dateNaissance,
    String? statut,
  }) {
    return Student(
      id: id ?? this.id,
      cne: cne ?? this.cne,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      dateNaissance: dateNaissance ?? this.dateNaissance,
      statut: statut ?? this.statut,
    );
  }
}

class StudentNote {
  final String matiere;
  final double note;

  StudentNote({required this.matiere, required this.note});

  factory StudentNote.fromJson(Map<String, dynamic> json) {
    return StudentNote(
      matiere: json['matiere'] ?? json['module'] ?? '',
      note: (json['note'] ?? json['valeur'] ?? 0).toDouble(),
    );
  }
}

class StudentParcours {
  final Map<String, dynamic> raw;

  StudentParcours({required this.raw});

  factory StudentParcours.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return StudentParcours(raw: json);
    }
    return StudentParcours(raw: {});
  }
}
