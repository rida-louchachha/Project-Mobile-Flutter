function capitalize(s: string): string {
  if (!s) return s;
  return s.split(' ')
    .map(w => w ? w[0].toUpperCase() + w.substring(1).toLowerCase() : w)
    .join(' ');
}

/**
 * A student as the REST service returns it.
 *
 * The fields mirror the `etudiants` table of `db_isi_fta`
 * (ID_ETUDIANT, NOM_ETUDIANT, PRENOM_ETUDIANT, ADRESSE_ETUDIANT,
 * TEL_ETUDIANT), which is what the service exposes.
 */
export interface Student {
  id?: number;
  nom: string;
  prenom: string;
  adresse: string;
  telephone: string;
}

export function studentFromJson(json: any): Student {
  return {
    id: json.id,
    nom: capitalize(json.nom ?? ''),
    prenom: capitalize(json.prenom ?? ''),
    adresse: json.adresse ?? '',
    telephone: json.telephone ?? '',
  };
}

export function studentToJson(student: Student): any {
  return {
    nom: capitalize(student.nom),
    prenom: capitalize(student.prenom),
    adresse: student.adresse,
    telephone: student.telephone,
  };
}

/** "YA" for Youssef Alami, used by the avatar. */
export function studentInitials(student: Student): string {
  const a = student.prenom ? student.prenom[0] : '';
  const b = student.nom ? student.nom[0] : '';
  return (a + b).toUpperCase();
}

/**
 * One mark, with the subject it belongs to.
 *
 * The service joins `notes` with `matiere`, so the subject's code, name and
 * teaching hours arrive with the mark itself.
 */
export interface StudentNote {
  code: string;
  designation: string;
  volumeHoraire: number;
  note: number;
}

export function studentNoteFromJson(json: any): StudentNote {
  return {
    code: json.code ?? '',
    designation: json.designation ?? '',
    volumeHoraire: Number(json.volumeHoraire ?? 0),
    note: Number(json.note ?? 0),
  };
}

/** The subject name when the service supplied one, the code otherwise. */
export function noteLabel(note: StudentNote): string {
  return note.designation || note.code;
}

/** A subject offered by the school. */
export interface Matiere {
  code: string;
  designation: string;
  volumeHoraire: number;
}

export function matiereFromJson(json: any): Matiere {
  return {
    code: json.code ?? '',
    designation: json.designation ?? '',
    volumeHoraire: Number(json.volumeHoraire ?? 0),
  };
}

/** Aggregate figures the /api/stats endpoint returns for the whole class. */
export interface ClassStats {
  etudiants: number;
  notes: number;
  moyenneClasse: number;
  admis: number;
  ajournes: number;
}

export function classStatsFromJson(json: any): ClassStats {
  return {
    etudiants: Number(json?.etudiants ?? 0),
    notes: Number(json?.notes ?? 0),
    moyenneClasse: Number(json?.moyenneClasse ?? 0),
    admis: Number(json?.admis ?? 0),
    ajournes: Number(json?.ajournes ?? 0),
  };
}

/** The class average for one subject, from /api/stats/matieres. */
export interface SubjectStat {
  code: string;
  designation: string;
  volumeHoraire: number;
  nombreNotes: number;
  moyenne: number;
}

export function subjectStatFromJson(json: any): SubjectStat {
  return {
    code: json?.code ?? '',
    designation: json?.designation ?? '',
    volumeHoraire: Number(json?.volumeHoraire ?? 0),
    nombreNotes: Number(json?.nombreNotes ?? 0),
    moyenne: Number(json?.moyenne ?? 0),
  };
}

/** The mention that goes with an average, on the usual /20 scale. */
export function mentionFor(moyenne: number): string {
  if (moyenne >= 16) return 'Tres bien';
  if (moyenne >= 14) return 'Bien';
  if (moyenne >= 12) return 'Assez bien';
  if (moyenne >= 10) return 'Passable';
  return 'Insuffisant';
}
