import { Component, inject } from '@angular/core';
import { Router } from '@angular/router';
import { IonIcon } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import { calculatorOutline } from 'ionicons/icons';

@Component({
  selector: 'app-home-page',
  standalone: true,
  imports: [IonIcon],
  template: `
    <div class="home-center">
      <div class="logo-circle">
        <span>ISGA</span>
      </div>
      <div style="height: 24px;"></div>
      <h2 class="welcome-text">Welcome to ISGA</h2>
      <p class="subtitle">Your student portal</p>
      <p class="author">by Rida Louchachha</p>

      <button class="calc-btn" (click)="openCalculator()">
        <ion-icon name="calculator-outline"></ion-icon>
        <span>Calculatrice</span>
      </button>
    </div>
  `,
  styles: [`
    :host {
      display: flex; align-items: center; justify-content: center;
      height: 100%; background: var(--app-background);
    }
    .home-center {
      display: flex; flex-direction: column; align-items: center; gap: 4px;
    }
    .logo-circle {
      width: 120px; height: 120px; border-radius: 50%;
      background: linear-gradient(135deg, var(--app-primary-cyan), var(--app-primary-blue));
      display: flex; align-items: center; justify-content: center;
      box-shadow: 0 0 40px 8px rgba(0, 212, 255, 0.3);
      span {
        font-size: 28px; font-weight: 800; color: var(--app-white); letter-spacing: 2px;
      }
    }
    .welcome-text {
      font-size: 28px; font-weight: 600; color: var(--app-white); margin: 0;
    }
    .subtitle {
      font-size: 16px; color: var(--app-white-70); margin: 0;
    }
    .author {
      font-size: 12px; color: var(--app-white-50); margin: 0;
    }
    .calc-btn {
      margin-top: 32px; padding: 14px 28px; border: none; border-radius: 16px;
      background: linear-gradient(135deg, var(--app-primary-cyan), var(--app-primary-blue));
      color: #0B0F1E; font-size: 16px; font-weight: 600; cursor: pointer;
      display: flex; align-items: center; gap: 10px;
      box-shadow: 0 6px 20px rgba(0, 212, 255, 0.25);
      transition: transform 0.08s ease;
    }
    .calc-btn:active { transform: scale(0.96); }
    .calc-btn ion-icon { font-size: 20px; }
  `],
})
export class HomePage {
  private router = inject(Router);

  constructor() {
    addIcons({ calculatorOutline });
  }

  openCalculator() {
    this.router.navigate(['/calculator']);
  }
}
