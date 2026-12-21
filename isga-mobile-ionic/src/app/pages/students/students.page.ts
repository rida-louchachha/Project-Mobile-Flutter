import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { IonContent, IonRefresher, IonRefresherContent, IonIcon, IonSpinner, AlertController } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import {
  addOutline, searchOutline, closeOutline, alertCircleOutline,
  refreshOutline, schoolOutline, searchCircleOutline, trashOutline,
  locationOutline, callOutline,
} from 'ionicons/icons';
import { StudentService } from '../../services/student.service';
import { ClassOverviewComponent } from '../../components/class-overview/class-overview.component';
import { NavigationStateService } from '../../services/navigation-state.service';
import { Student, ClassStats } from '../../models/student.model';

@Component({
  selector: 'app-students-page',
  standalone: true,
  imports: [CommonModule, FormsModule, IonContent, IonRefresher, IonRefresherContent, IonIcon, IonSpinner, ClassOverviewComponent],
  template: `
    <ion-content>
      <ion-refresher slot="fixed" (ionRefresh)="doRefresh($event)">
        <ion-refresher-content pullingIcon="lines" refreshingSpinner="crescent"></ion-refresher-content>
      </ion-refresher>

      <div class="students-content">
        <div class="page-header">
          <h2>Students</h2>
          <button class="add-btn" (click)="openForm()">
            <ion-icon name="add-outline"></ion-icon>
            <span>Add</span>
          </button>
        </div>

        <div class="search-wrap">
          <ion-icon name="search-outline" class="search-icon"></ion-icon>
          <input type="text" class="search-input"
                 placeholder="Search by name, address, phone..."
                 [(ngModel)]="searchQuery"/>
          @if (searchQuery) {
            <button class="clear-btn" (click)="searchQuery = ''">
              <ion-icon name="close-outline"></ion-icon>
            </button>
          }
        </div>

        @if (!loading && !error) {
          <div class="count-label">
            {{ filteredStudents.length }} student{{ filteredStudents.length !== 1 ? 's' : '' }}{{ searchQuery ? ' found' : '' }}
          </div>
        }

        @if (loading) {
          <div class="center-state">
            <ion-spinner name="crescent" color="primary"></ion-spinner>
          </div>
        } @else if (error) {
          <div class="center-state">
            <ion-icon name="alert-circle-outline" class="state-icon"></ion-icon>
            <h3>Unable to load students</h3>
            <p class="state-text">{{ error }}</p>
            <button class="retry-btn" (click)="loadStudents()">
              <ion-icon name="refresh-outline"></ion-icon>
              Retry
            </button>
          </div>
        } @else if (students.length === 0) {
          <div class="center-state">
            <ion-icon name="school-outline" class="state-icon"></ion-icon>
            <h3>No students yet</h3>
            <p class="state-text">Tap + to add a student</p>
          </div>
        } @else if (filteredStudents.length === 0) {
          <div class="center-state">
            <ion-icon name="search-circle-outline" class="state-icon"></ion-icon>
            <h3>No results</h3>
            <p class="state-text">Try a different search term</p>
          </div>
        } @else {
          @if (stats) {
            <app-class-overview [stats]="stats"></app-class-overview>
          }
          <div class="student-list">
            @for (student of filteredStudents; track student.id) {
              <div class="student-card" (click)="openDetail(student)">
                <div class="card-head">
                  <div class="avatar">{{ getInitials(student) }}</div>
                  <div class="head-text">
                    <div class="name">{{ student.prenom }} {{ student.nom }}</div>
                    <div class="student-id">Etudiant #{{ student.id }}</div>
                  </div>
                  <button class="delete-btn" (click)="confirmDelete($event, student)" title="Delete">
                    <ion-icon name="trash-outline"></ion-icon>
                  </button>
                </div>

                <div class="detail-rows">
                  <div class="detail-row">
                    <ion-icon name="location-outline"></ion-icon>
                    <span class="detail-label">Adresse</span>
                    <span class="detail-value">
                      {{ student.adresse || 'Non renseignee' }}
                    </span>
                  </div>
                  <div class="detail-row">
                    <ion-icon name="call-outline"></ion-icon>
                    <span class="detail-label">Telephone</span>
                    <span class="detail-value">
                      {{ student.telephone || 'Non renseigne' }}
                    </span>
                  </div>
                </div>
              </div>
            }
          </div>
        }
      </div>
    </ion-content>
  `,
  styles: [`
    :host { display: flex; flex-direction: column; height: 100%; }
    .students-content { padding-top: env(safe-area-inset-top, 8px); }
    .page-header {
      display: flex; align-items: center; justify-content: space-between;
      padding: 8px 20px;
      h2 { font-size: 28px; font-weight: 600; color: var(--app-white); margin: 0; }
    }
    .add-btn {
      display: flex; align-items: center; gap: 4px; padding: 8px 14px;
      border-radius: 12px; border: none; cursor: pointer;
      background: linear-gradient(135deg, var(--app-primary), var(--app-primary-deep));
      ion-icon { font-size: 18px; color: var(--app-white); }
      span { font-size: 13px; font-weight: 600; color: var(--app-white); }
    }

    .search-wrap {
      position: relative; margin: 0 20px;
      .search-icon { position: absolute; left: 12px; top: 50%; transform: translateY(-50%); font-size: 20px; color: var(--app-white-30); }
      .search-input {
        width: 100%; padding: 12px 40px 12px 40px; border-radius: 14px; border: 1px solid transparent;
        background: rgba(28, 32, 56, 0.6); color: var(--app-white); font-size: 14px; outline: none;
        &::placeholder { color: var(--app-white-30); }
        &:focus { border-color: var(--app-primary); }
      }
      .clear-btn {
        position: absolute; right: 12px; top: 50%; transform: translateY(-50%);
        background: none; border: none; cursor: pointer;
        ion-icon { font-size: 18px; color: var(--app-white-50); }
      }
    }

    .count-label { padding: 12px 24px 4px; font-size: 13px; color: var(--app-white-50); }

    .center-state {
      display: flex; flex-direction: column; align-items: center; justify-content: center;
      padding: 80px 32px; text-align: center;
      .state-icon { font-size: 56px; color: var(--app-white-30); }
      h3 { font-size: 20px; font-weight: 600; color: var(--app-white); margin: 16px 0 8px; }
      .state-text { font-size: 12px; color: var(--app-white-50); }
    }
    .retry-btn {
      margin-top: 20px; padding: 10px 24px; border-radius: 8px; border: none;
      background: var(--app-primary); color: var(--app-background);
      font-size: 14px; font-weight: 600; display: flex; align-items: center; gap: 6px; cursor: pointer;
    }

    .student-list { padding: 0 20px; }
    /* Stacked card: the Flutter list puts a student on one row, so this one
       is laid out as a small record instead, with the details labelled. */
    .student-card {
      position: relative; padding: 14px 16px 12px 18px; margin: 8px 0;
      background: rgba(36, 28, 64, 0.55); border-radius: 14px;
      border: 1px solid rgba(255, 255, 255, 0.05); cursor: pointer;
      overflow: hidden;
      -webkit-tap-highlight-color: transparent;
    }
    .student-card::before {
      content: ''; position: absolute; left: 0; top: 0; bottom: 0; width: 3px;
      background: linear-gradient(var(--app-primary), var(--app-primary-deep));
    }
    .student-card:active { background: rgba(36, 28, 64, 0.8); }

    .card-head { display: flex; align-items: center; gap: 12px; }
    .head-text { flex: 1; min-width: 0; }
    .student-id {
      font-size: 11px; color: var(--app-white-30); margin-top: 2px;
      letter-spacing: 0.4px;
    }

    .detail-rows {
      margin-top: 12px; padding-top: 10px;
      border-top: 1px solid rgba(255, 255, 255, 0.06);
      display: flex; flex-direction: column; gap: 7px;
    }
    .detail-row { display: flex; align-items: center; gap: 8px; min-width: 0; }
    .detail-row ion-icon {
      font-size: 14px; color: var(--app-primary); flex: none;
    }
    .detail-label {
      font-size: 11px; color: var(--app-white-50);
      width: 68px; flex: none; text-transform: uppercase; letter-spacing: 0.5px;
    }
    .detail-value {
      font-size: 13px; color: var(--app-white); flex: 1; min-width: 0;
      overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
    }
    .avatar {
      width: 44px; height: 44px; border-radius: 50%; flex-shrink: 0;
      background: linear-gradient(135deg, var(--app-primary), var(--app-primary-deep));
      display: flex; align-items: center; justify-content: center;
      font-size: 15px; font-weight: 700; color: var(--app-white);
    }
    .name {
      font-size: 15px; font-weight: 600; color: var(--app-white);
      overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
    }
    .delete-btn {
      background: none; border: none; cursor: pointer; margin-left: 4px; padding: 6px;
      -webkit-tap-highlight-color: transparent;
      ion-icon { font-size: 18px; color: rgba(239, 83, 80, 0.6); }
    }
  `],
})
export class StudentsPage implements OnInit {
  private studentService = inject(StudentService);
  private navState = inject(NavigationStateService);
  private router = inject(Router);
  private alertCtrl = inject(AlertController);

  students: Student[] = [];
  loading = true;
  error = '';
  searchQuery = '';

  constructor() {
    addIcons({
      addOutline, searchOutline, closeOutline, alertCircleOutline,
      refreshOutline, schoolOutline, searchCircleOutline, trashOutline,
      locationOutline, callOutline,
    });
  }

  stats: ClassStats | null = null;

  ngOnInit() {
    this.loadStudents();
    this.loadStats();
  }

  /**
   * The class summary is loaded separately from the list, so a slow or
   * failing summary never delays the students themselves; on failure the
   * card is simply not rendered.
   */
  private loadStats() {
    this.studentService.getStats().subscribe({
      next: s => (this.stats = s),
      error: () => (this.stats = null),
    });
  }

  get filteredStudents(): Student[] {
    if (!this.searchQuery) return this.students;
    const q = this.searchQuery.toLowerCase();
    return this.students.filter(s =>
      s.nom.toLowerCase().includes(q) ||
      s.prenom.toLowerCase().includes(q) ||
      s.adresse.toLowerCase().includes(q) ||
      s.telephone.toLowerCase().includes(q)
    );
  }

  loadStudents() {
    this.loadStats();
    this.loading = true;
    this.error = '';
    this.studentService.getAll().subscribe({
      next: list => {
        this.students = list.sort((a, b) => (b.id ?? 0) - (a.id ?? 0));
        this.loading = false;
      },
      error: err => {
        this.error = err.message || 'Unknown error';
        this.loading = false;
      },
    });
  }

  doRefresh(event: any) {
    this.studentService.getAll().subscribe({
      next: list => {
        this.students = list.sort((a, b) => (b.id ?? 0) - (a.id ?? 0));
        event.target.complete();
      },
      error: () => event.target.complete(),
    });
  }

  getInitials(s: Student): string {
    return ((s.prenom?.[0] ?? '') + (s.nom?.[0] ?? '')).toUpperCase();
  }

  openDetail(student: Student) {
    if (student.id == null) return;
    this.navState.studentData = student;
    this.router.navigate(['/student-detail', student.id]);
  }

  openForm(student?: Student) {
    this.navState.studentFormData = student ?? null;
    this.router.navigate(['/student-form']);
  }

  async confirmDelete(event: Event, student: Student) {
    event.stopPropagation();
    const alert = await this.alertCtrl.create({
      header: 'Delete Student',
      message: `Remove ${student.prenom} ${student.nom}?`,
      buttons: [
        { text: 'Cancel', role: 'cancel' },
        {
          text: 'Delete',
          cssClass: 'danger-btn',
          handler: () => {
            if (student.id != null) {
              this.studentService.delete(student.id).subscribe({
                next: () => this.loadStudents(),
              });
            }
          },
        },
      ],
    });
    await alert.present();
  }
}
