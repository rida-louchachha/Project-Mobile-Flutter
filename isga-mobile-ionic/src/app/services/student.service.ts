import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable, from, map, throwError } from 'rxjs';
import { catchError } from 'rxjs/operators';
import { Capacitor, CapacitorHttp, HttpResponse } from '@capacitor/core';
import { ApiConstants } from '../core/constants';
import {
  Student,
  StudentNote,
  Matiere,
  studentFromJson,
  studentToJson,
  studentNoteFromJson,
  matiereFromJson,
  ClassStats,
  classStatsFromJson,
  SubjectStat,
  subjectStatFromJson,
} from '../models/student.model';

@Injectable({ providedIn: 'root' })
export class StudentService {
  private http = inject(HttpClient);

  private get isNative(): boolean {
    return Capacitor.isNativePlatform();
  }

  /**
   * Resolve the right host for the current runtime.
   * - Browser / iOS simulator: localhost works because the simulator runs on the host.
   * - Android emulator: needs 10.0.2.2 (alias to host machine).
   * - Real device (any OS): replace localhost in constants with your Mac's LAN IP.
   */
  private resolveStudentApiBaseUrl(): string {
    const platform = Capacitor.getPlatform();
    if (platform === 'web' || platform === 'ios') return ApiConstants.studentApiBase;

    try {
      const url = new URL(ApiConstants.studentApiBase);
      if (platform === 'android' && (url.hostname === 'localhost' || url.hostname === '127.0.0.1')) {
        url.hostname = '10.0.2.2';
      }
      return url.toString().replace(/\/$/, '');
    } catch {
      return ApiConstants.studentApiBase;
    }
  }

  private get base(): string {
    return `${this.resolveStudentApiBaseUrl()}${ApiConstants.etudiantsEndpoint}`;
  }

  private get matieresBase(): string {
    return `${this.resolveStudentApiBaseUrl()}${ApiConstants.matieresEndpoint}`;
  }

  private get statsBase(): string {
    return `${this.resolveStudentApiBaseUrl()}${ApiConstants.statsEndpoint}`;
  }

  private get subjectStatsBase(): string {
    return `${this.resolveStudentApiBaseUrl()}${ApiConstants.subjectStatsEndpoint}`;
  }

  /** Native HTTP via Capacitor (no CORS, no ATS issues for HTTP). */
  private nativeRequest<T>(
    method: 'GET' | 'POST' | 'PUT' | 'DELETE',
    url: string,
    data?: unknown,
  ): Observable<T> {
    const promise = CapacitorHttp.request({
      url,
      method,
      headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
      data,
    }).then((res: HttpResponse) => {
      if (res.status < 200 || res.status >= 300) {
        throw new Error(`HTTP ${res.status}: ${typeof res.data === 'string' ? res.data : JSON.stringify(res.data)}`);
      }
      return res.data as T;
    });
    return from(promise);
  }

  private request<T>(
    method: 'GET' | 'POST' | 'PUT' | 'DELETE',
    url: string,
    data?: unknown,
  ): Observable<T> {
    if (this.isNative) return this.nativeRequest<T>(method, url, data);

    switch (method) {
      case 'GET': return this.http.get<T>(url);
      case 'POST': return this.http.post<T>(url, data);
      case 'PUT': return this.http.put<T>(url, data);
      case 'DELETE': return this.http.delete<T>(url);
    }
  }

  private toFriendlyError = (err: unknown): Observable<never> => {
    const baseUrl = this.resolveStudentApiBaseUrl();
    const message = (err instanceof Error) ? err.message : String(err);
    if (!message || message.includes('status: 0') || message.includes('Unknown Error')) {
      return throwError(() => new Error(
        `Cannot reach backend at ${baseUrl}. Make sure the Java REST server is running and reachable.`
      ));
    }
    return throwError(() => new Error(message));
  };

  getAll(): Observable<Student[]> {
    return this.request<any[]>('GET', this.base).pipe(
      map(list => (list ?? []).map(e => studentFromJson(e))),
      catchError(this.toFriendlyError),
    );
  }

  getById(id: number): Observable<Student> {
    return this.request<any>('GET', `${this.base}/${id}`).pipe(
      map(e => studentFromJson(e)),
      catchError(this.toFriendlyError),
    );
  }

  create(student: Student): Observable<any> {
    return this.request('POST', this.base, studentToJson(student)).pipe(
      catchError(this.toFriendlyError),
    );
  }

  update(id: number, student: Student): Observable<any> {
    return this.request('PUT', `${this.base}/${id}`, studentToJson(student)).pipe(
      catchError(this.toFriendlyError),
    );
  }

  delete(id: number): Observable<any> {
    return this.request('DELETE', `${this.base}/${id}`).pipe(
      catchError(this.toFriendlyError),
    );
  }

  getNotes(id: number): Observable<StudentNote[]> {
    return this.request<any[]>('GET', `${this.base}/${id}/notes`).pipe(
      map(list => (Array.isArray(list) ? list : []).map(e => studentNoteFromJson(e))),
      catchError(this.toFriendlyError),
    );
  }

  getMoyenne(id: number): Observable<number> {
    return this.request<any>('GET', `${this.base}/${id}/moyenne`).pipe(
      map(data => {
        if (typeof data === 'number') return data;
        if (typeof data === 'string') return Number(data.trim()) || 0;
        if (data && typeof data === 'object') {
          return Number(data.moyenne ?? data.average ?? 0);
        }
        return 0;
      }),
      catchError(this.toFriendlyError),
    );
  }

  getStats(): Observable<ClassStats> {
    return this.request<any>('GET', this.statsBase).pipe(
      map(data => classStatsFromJson(data)),
      catchError(this.toFriendlyError),
    );
  }

  getSubjectStats(): Observable<SubjectStat[]> {
    return this.request<any[]>('GET', this.subjectStatsBase).pipe(
      map(list => (Array.isArray(list) ? list : []).map(e => subjectStatFromJson(e))),
      catchError(this.toFriendlyError),
    );
  }

  getMatieres(): Observable<Matiere[]> {
    return this.request<any[]>('GET', this.matieresBase).pipe(
      map(list => (Array.isArray(list) ? list : []).map(e => matiereFromJson(e))),
      catchError(this.toFriendlyError),
    );
  }

}
