import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute, Router } from '@angular/router';
import { IonContent, IonIcon, IonSpinner, NavController } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import { arrowBackOutline, createOutline, barChartOutline, hammerOutline, navigateOutline, documentTextOutline } from 'ionicons/icons';
import { StudentService } from '../../services/student.service';
import { NavigationStateService } from '../../services/navigation-state.service';
import { Student, StudentNote } from '../../models/student.model';

@Component({
  selector: 'app-student-detail-page',
  standalone: true,
  imports: [CommonModule, IonContent, IonIcon, IonSpinner],
  template: `
    <ion-content>
      @if (student) {
        <div class="detail-content">
          <!-- App bar -->
          <div class="app-bar">
            <button class="circle-btn" (click)="goBack()">
              <ion-icon name="arrow-back-outline"></ion-icon>
            </button>
            <span class="bar-title">Student Details</span>
            <button class="circle-btn edit-btn" (click)="openEdit()">
              <ion-icon name="create-outline"></ion-icon>
            </button>
          </div>

          <!-- Profile hero -->
          <div class="hero-card">
            <div class="hero-avatar">{{ initials }}</div>
            <div class="hero-name">{{ student.prenom }} {{ student.nom }}</div>
            <div class="hero-email">{{ student.email }}</div>
            <div class="pills-row">
              <div class="pill"><span class="pill-label">CNE</span><span class="pill-value">{{ student.cne }}</span></div>
              <div class="pill"><span class="pill-label">Status</span><span class="pill-value">{{ student.statut }}</span></div>
              <div class="pill"><span class="pill-label">Born</span><span class="pill-value">{{ student.dateNaissance }}</span></div>
            </div>
          </div>

          <!-- Average -->
          <div class="section-card">
            <div class="section-head">
              <ion-icon name="bar-chart-outline"></ion-icon>
              <span>Average</span>
            </div>
            @if (moyenneLoading) { <ion-spinner name="crescent" color="primary" style="width:20px;height:20px;"></ion-spinner> }
            @else if (moyenneError) { <span class="err-text">Unavailable</span> }
            @else {
              <div class="avg-row">
                <span class="avg-value">{{ moyenne.toFixed(2) }}</span>
                <span class="avg-suffix">/20</span>
              </div>
            }
          </div>

          <!-- Decision -->
          <div class="section-card">
            <div class="section-head">
              <ion-icon name="hammer-outline"></ion-icon>
              <span>Decision</span>
            </div>
            @if (decisionLoading) { <ion-spinner name="crescent" color="primary" style="width:20px;height:20px;"></ion-spinner> }
            @else if (decisionError) { <span class="err-text">Unavailable</span> }
            @else {
              <div class="decision-badge" [style.background]="decisionColor(decision) + '26'"
                   [style.color]="decisionColor(decision)">
                {{ decision || '—' }}
              </div>
            }
          </div>

          <!-- Parcours -->
          <div class="section-card">
            <div class="section-head">
              <ion-icon name="navigate-outline"></ion-icon>
              <span>Parcours</span>
            </div>
            @if (parcoursLoading) { <ion-spinner name="crescent" color="primary" style="width:20px;height:20px;"></ion-spinner> }
            @else if (parcoursError) { <span class="err-text">Unavailable</span> }
            @else { <div [innerHTML]="renderParcours(parcours)"></div> }
          </div>

          <!-- Notes header -->
          <div class="notes-header">
            <ion-icon name="document-text-outline"></ion-icon>
            <span>Notes</span>
          </div>

          @if (notesLoading) {
            <div style="padding:32px;text-align:center;">
              <ion-spinner name="crescent" color="primary" style="width:20px;height:20px;"></ion-spinner>
            </div>
          } @else if (notesError) {
            <div style="padding:20px;"><span class="err-text">Unavailable</span></div>
          } @else if (notes.length === 0) {
            <div style="padding:20px;"><span style="color:var(--app-white-50);">No notes available</span></div>
          } @else {
            @for (note of notes; track note.matiere) {
              <div class="note-row">
                <span class="note-subject">{{ note.matiere }}</span>
                <div class="note-badge" [style.background]="(note.note >= 10 ? '#4CAF50' : '#EF5350') + '26'"
                     [style.color]="note.note >= 10 ? '#4CAF50' : '#EF5350'">
                  {{ note.note.toFixed(1) }}
                </div>
              </div>
            }
          }
          <div style="height: 32px;"></div>
        </div>
      }
    </ion-content>
  `,
  styles: [`
    :host { display: flex; flex-direction: column; height: 100%; }
    .detail-content { padding-top: env(safe-area-inset-top, 0px); }

    .app-bar {
      display: flex; align-items: center; justify-content: space-between; padding: 8px 16px;
    }
    .circle-btn {
      width: 40px; height: 40px; border-radius: 50%; border: none;
      background: rgba(255, 255, 255, 0.08);
      display: flex; align-items: center; justify-content: center; cursor: pointer;
      ion-icon { font-size: 18px; color: var(--app-white-70); }
    }
    .edit-btn ion-icon { color: var(--app-primary-cyan); }
    .bar-title { font-size: 16px; font-weight: 500; color: var(--app-white); }

    .hero-card {
      margin: 8px 20px 0; padding: 24px; border-radius: 24px;
      background: linear-gradient(135deg, #00B4D8, #0077B6, #005A8D);
      box-shadow: 0 6px 20px rgba(0, 180, 216, 0.25);
      text-align: center;
    }
    .hero-avatar {
      width: 64px; height: 64px; border-radius: 20px;
      background: rgba(255, 255, 255, 0.2); margin: 0 auto;
      display: flex; align-items: center; justify-content: center;
      font-size: 24px; font-weight: 700; color: var(--app-white);
    }
    .hero-name { font-size: 22px; font-weight: 600; color: var(--app-white); margin-top: 14px; }
    .hero-email { font-size: 13px; color: var(--app-white-70); margin-top: 4px; }
    .pills-row { display: flex; justify-content: space-evenly; margin-top: 16px; }
    .pill { display: flex; flex-direction: column; align-items: center; gap: 4px; }
    .pill-label { font-size: 10px; color: var(--app-white-70); }
    .pill-value {
      padding: 4px 10px; border-radius: 8px; background: rgba(255, 255, 255, 0.15);
      font-size: 12px; font-weight: 600; color: var(--app-white);
    }

    .section-card {
      margin: 12px 20px 0; padding: 16px; border-radius: 16px;
      background: rgba(28, 32, 56, 0.5); border: 1px solid rgba(255, 255, 255, 0.05);
    }
    .section-head {
      display: flex; align-items: center; gap: 8px; margin-bottom: 12px;
      ion-icon { font-size: 18px; color: var(--app-primary-cyan); }
      span { font-size: 15px; font-weight: 600; color: var(--app-white); }
    }
    .avg-row { display: flex; align-items: baseline; }
    .avg-value { font-size: 36px; font-weight: 700; color: var(--app-primary-cyan); }
    .avg-suffix { font-size: 16px; color: var(--app-white-50); margin-left: 8px; }
    .decision-badge { padding: 8px 14px; border-radius: 10px; font-size: 16px; font-weight: 600; display: inline-block; }
    .err-text { font-size: 13px; color: rgba(239, 83, 80, 0.7); }

    .notes-header {
      display: flex; align-items: center; gap: 8px; padding: 12px 20px 4px;
      ion-icon { font-size: 18px; color: var(--app-primary-cyan); }
      span { font-size: 20px; font-weight: 600; color: var(--app-white); }
    }
    .note-row {
      display: flex; align-items: center; justify-content: space-between;
      margin: 3px 20px; padding: 14px 16px; border-radius: 12px;
      background: rgba(28, 32, 56, 0.4);
    }
    .note-subject { font-size: 14px; color: var(--app-white); }
    .note-badge { padding: 4px 12px; border-radius: 8px; font-size: 15px; font-weight: 700; }
  `],
})
export class StudentDetailPage implements OnInit {
  private route = inject(ActivatedRoute);
  private router = inject(Router);
  private navCtrl = inject(NavController);
  private studentService = inject(StudentService);
  private navState = inject(NavigationStateService);

  student!: Student;
  initials = '';

  notes: StudentNote[] = [];
  notesLoading = true;
  notesError = false;

  moyenne = 0;
  moyenneLoading = true;
  moyenneError = false;

  decision = '';
  decisionLoading = true;
  decisionError = false;

  parcours: any = null;
  parcoursLoading = true;
  parcoursError = false;

  constructor() {
    addIcons({ arrowBackOutline, createOutline, barChartOutline, hammerOutline, navigateOutline, documentTextOutline });
  }

  ngOnInit() {
    this.student = this.navState.studentData!;
    if (!this.student) {
      this.navCtrl.back();
      return;
    }
    this.initials = ((this.student.prenom?.[0] ?? '') + (this.student.nom?.[0] ?? '')).toUpperCase();
    this.loadDetails();
  }

  private loadDetails() {
    const id = this.student.id!;

    this.studentService.getNotes(id).subscribe({
      next: n => { this.notes = n; this.notesLoading = false; },
      error: () => { this.notesError = true; this.notesLoading = false; },
    });

    this.studentService.getMoyenne(id).subscribe({
      next: m => { this.moyenne = m; this.moyenneLoading = false; },
      error: () => { this.moyenneError = true; this.moyenneLoading = false; },
    });

    this.studentService.getParcours(id).subscribe({
      next: p => { this.parcours = p; this.parcoursLoading = false; },
      error: () => { this.parcoursError = true; this.parcoursLoading = false; },
    });

    this.studentService.getDecision(id).subscribe({
      next: d => { this.decision = d; this.decisionLoading = false; },
      error: () => { this.decisionError = true; this.decisionLoading = false; },
    });
  }

  decisionColor(decision: string): string {
    const d = decision.toLowerCase();
    if (d.includes('admis') || d.includes('valid')) return '#4CAF50';
    if (d.includes('ajourn') || d.includes('refus') || d.includes('exclu')) return '#EF5350';
    return '#00D4FF';
  }

  renderParcours(data: any): string {
    if (!data) return '<span style="color:var(--app-white-50)">No parcours data</span>';
    if (typeof data === 'object' && !Array.isArray(data)) {
      const entries = Object.entries(data);
      if (entries.length === 0) return '<span style="color:var(--app-white-50)">No parcours data</span>';
      return entries.map(([k, v]) =>
        `<div style="padding:3px 0;"><span style="font-size:13px;color:var(--app-white-50)">${k}: </span><span style="font-size:13px;color:var(--app-white)">${v}</span></div>`
      ).join('');
    }
    if (Array.isArray(data)) {
      return data.map(item => {
        if (typeof item === 'object') {
          return `<div style="padding:3px 0;font-size:13px;color:var(--app-white)">${Object.entries(item).map(([k, v]) => `${k}: ${v}`).join(', ')}</div>`;
        }
        return `<div style="font-size:13px;color:var(--app-white)">${item}</div>`;
      }).join('');
    }
    return `<span style="font-size:13px;color:var(--app-white)">${data}</span>`;
  }

  openEdit() {
    this.navState.studentFormData = this.student;
    this.router.navigate(['/student-form']);
  }

  goBack() { this.navCtrl.back(); }
}
