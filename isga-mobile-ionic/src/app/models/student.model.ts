function capitalize(s: string): string {
  if (!s) return s;
  return s.split(' ')
    .map(w => w ? w[0].toUpperCase() + w.substring(1).toLowerCase() : w)
    .join(' ');
}

export interface Student {
  id?: number;
  cne: string;
  nom: string;
  prenom: string;
  email: string;
  dateNaissance: string;
  statut: string;
}

export function studentFromJson(json: any): Student {
  return {
    id: json.id,
    cne: json.cne ?? '',
    nom: capitalize(json.nom ?? ''),
    prenom: capitalize(json.prenom ?? ''),
    email: json.email ?? '',
    dateNaissance: json.dateNaissance ?? '',
    statut: json.statut ?? '',
  };
}

export function studentToJson(student: Student): any {
  return {
    cne: student.cne,
    nom: capitalize(student.nom),
    prenom: capitalize(student.prenom),
    email: student.email,
    dateNaissance: student.dateNaissance,
    statut: student.statut,
  };
}

export interface StudentNote {
  matiere: string;
  note: number;
}

export function studentNoteFromJson(json: any): StudentNote {
  return {
    matiere: json.matiere ?? json.module ?? '',
    note: Number(json.note ?? json.valeur ?? 0),
  };
}
