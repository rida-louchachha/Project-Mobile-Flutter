import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IonContent, IonIcon, IonSpinner, NavController, ToastController } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import { closeOutline, personOutline, ribbonOutline, mailOutline, calendarOutline } from 'ionicons/icons';
import { StudentService } from '../../services/student.service';
import { NavigationStateService } from '../../services/navigation-state.service';
import { Student } from '../../models/student.model';

@Component({
  selector: 'app-student-form-page',
  standalone: true,
  imports: [CommonModule, FormsModule, IonContent, IonIcon, IonSpinner],
  template: `
    <div class="form-page">
      <div class="app-bar">
        <button class="circle-btn" (click)="goBack()">
          <ion-icon name="close-outline"></ion-icon>
        </button>
        <span class="bar-title">{{ isEdit ? 'Edit Student' : 'New Student' }}</span>
        <div style="width:40px;"></div>
      </div>

      <ion-content>
        <div class="form-content">
          <div class="field">
            <label>First Name</label>
            <div class="input-wrap">
              <ion-icon name="person-outline" class="field-icon"></ion-icon>
              <input type="text" [(ngModel)]="form.prenom" placeholder="First Name" required/>
            </div>
          </div>
          <div class="field">
            <label>Last Name</label>
            <div class="input-wrap">
              <ion-icon name="person-outline" class="field-icon"></ion-icon>
              <input type="text" [(ngModel)]="form.nom" placeholder="Last Name" required/>
            </div>
          </div>
          <div class="field">
            <label>CNE</label>
            <div class="input-wrap">
              <ion-icon name="ribbon-outline" class="field-icon"></ion-icon>
              <input type="text" [(ngModel)]="form.cne" placeholder="CNE" required/>
            </div>
          </div>
          <div class="field">
            <label>Email</label>
            <div class="input-wrap">
              <ion-icon name="mail-outline" class="field-icon"></ion-icon>
              <input type="email" [(ngModel)]="form.email" placeholder="Email" required/>
            </div>
          </div>
          <div class="field">
            <label>Date of Birth</label>
            <div class="input-wrap">
              <ion-icon name="calendar-outline" class="field-icon"></ion-icon>
              <input type="date" [(ngModel)]="form.dateNaissance" required/>
            </div>
          </div>

          <div class="status-section">
            <label>Status</label>
            <div class="status-row">
              @for (s of statuts; track s) {
                <button class="status-chip" [class.selected]="form.statut === s" (click)="form.statut = s">
                  {{ s }}
                </button>
              }
            </div>
          </div>

          <button class="save-btn" [disabled]="saving" (click)="submit()">
            @if (saving) {
              <ion-spinner name="crescent" style="width:22px;height:22px;color:var(--app-background);"></ion-spinner>
            } @else {
              {{ isEdit ? 'Update Student' : 'Create Student' }}
            }
          </button>
        </div>
      </ion-content>
    </div>
  `,
  styles: [`
    :host { display: flex; flex-direction: column; height: 100%; background: var(--app-background); }
    .form-page { display: flex; flex-direction: column; height: 100%; padding-top: env(safe-area-inset-top, 0px); }

    .app-bar {
      display: flex; align-items: center; justify-content: space-between; padding: 8px 16px;
    }
    .circle-btn {
      width: 40px; height: 40px; border-radius: 50%; border: none;
      background: rgba(255, 255, 255, 0.08);
      display: flex; align-items: center; justify-content: center; cursor: pointer;
      ion-icon { font-size: 20px; color: var(--app-white-70); }
    }
    .bar-title { font-size: 16px; font-weight: 500; color: var(--app-white); }

    .form-content { padding: 8px 20px 40px; }

    .field { margin-bottom: 14px; }
    .field label { display: block; font-size: 14px; color: var(--app-white-50); margin-bottom: 6px; }
    .input-wrap {
      position: relative;
      .field-icon {
        position: absolute; left: 12px; top: 50%; transform: translateY(-50%);
        font-size: 20px; color: var(--app-white-30);
      }
      input {
        width: 100%; padding: 16px 16px 16px 42px; border-radius: 14px;
        border: 1px solid transparent; background: rgba(28, 32, 56, 0.5);
        color: var(--app-white); font-size: 15px; outline: none;
        &::placeholder { color: var(--app-white-50); }
        &:focus { border-color: var(--app-primary-cyan); }
      }
      input[type="date"] {
        color-scheme: dark;
        &::-webkit-calendar-picker-indicator { filter: invert(1); }
      }
    }

    .status-section { margin-top: 16px; margin-bottom: 32px; }
    .status-section label { font-size: 14px; color: var(--app-white-50); margin-bottom: 10px; display: block; }
    .status-row { display: flex; gap: 8px; }
    .status-chip {
      flex: 1; padding: 12px; border-radius: 12px; border: none; cursor: pointer;
      background: rgba(28, 32, 56, 0.5); border: 1px solid rgba(255, 255, 255, 0.05);
      font-size: 12px; font-weight: 400; color: var(--app-white-50); text-align: center;
      transition: all 0.2s;
      &.selected {
        background: linear-gradient(135deg, var(--app-primary-cyan), var(--app-primary-blue));
        border: none; font-weight: 600; color: var(--app-white);
      }
    }

    .save-btn {
      width: 100%; height: 52px; border-radius: 14px; border: none;
      background: var(--app-primary-cyan); color: var(--app-background);
      font-size: 16px; font-weight: 600; cursor: pointer;
      display: flex; align-items: center; justify-content: center;
      &:disabled { opacity: 0.7; cursor: not-allowed; }
    }
  `],
})
export class StudentFormPage implements OnInit {
  private studentService = inject(StudentService);
  private navState = inject(NavigationStateService);
  private navCtrl = inject(NavController);
  private toastCtrl = inject(ToastController);

  statuts = ['INSCRIT', 'DIPLOME', 'EXCLU'];
  saving = false;
  isEdit = false;
  editId?: number;

  form: Student = {
    cne: '', nom: '', prenom: '', email: '', dateNaissance: '', statut: 'INSCRIT',
  };

  constructor() {
    addIcons({ closeOutline, personOutline, ribbonOutline, mailOutline, calendarOutline });
  }

  ngOnInit() {
    const student = this.navState.studentFormData;
    if (student) {
      this.isEdit = true;
      this.editId = student.id;
      this.form = { ...student };
    }
  }

  async submit() {
    if (!this.form.prenom.trim() || !this.form.nom.trim() || !this.form.cne.trim() ||
        !this.form.email.trim() || !this.form.dateNaissance.trim()) {
      const toast = await this.toastCtrl.create({
        message: 'Please fill all fields', duration: 2000, color: 'danger',
        position: 'bottom', cssClass: 'custom-toast',
      });
      await toast.present();
      return;
    }

    this.saving = true;
    const obs = this.isEdit
      ? this.studentService.update(this.editId!, this.form)
      : this.studentService.create(this.form);

    obs.subscribe({
      next: async () => {
        const toast = await this.toastCtrl.create({
          message: this.isEdit ? 'Student updated' : 'Student created',
          duration: 2000, color: 'success', position: 'bottom',
        });
        await toast.present();
        this.navCtrl.back();
      },
      error: async (err) => {
        this.saving = false;
        const toast = await this.toastCtrl.create({
          message: `Error: ${err.message || err}`, duration: 3000, color: 'danger', position: 'bottom',
        });
        await toast.present();
      },
    });
  }

  goBack() { this.navCtrl.back(); }
}
