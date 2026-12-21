import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { IonIcon } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import { calculatorOutline, closeOutline } from 'ionicons/icons';
import { NavigationStateService } from '../services/navigation-state.service';

@Component({
  selector: 'app-home-page',
  standalone: true,
  imports: [CommonModule, IonIcon],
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

      <!-- The last calculation sent over from the calculator. Reading the
           signal here is what makes it appear without this page being
           rebuilt, since the tabs shell keeps every page alive. -->
      @if (calculation(); as calc) {
        <div class="result-card">
          <button class="dismiss" (click)="clearCalculation()" title="Effacer">
            <ion-icon name="close-outline"></ion-icon>
          </button>
          <div class="result-label">Dernier calcul</div>
          <div class="result-expression">{{ calc.expression }}</div>
          <div class="result-value">= {{ calc.result }}</div>
          <div class="result-time">{{ calc.at | date: 'HH:mm:ss' }}</div>
        </div>
      }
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
      background: linear-gradient(135deg, var(--app-primary), var(--app-primary-deep));
      display: flex; align-items: center; justify-content: center;
      box-shadow: 0 0 40px 8px rgba(168, 85, 247, 0.3);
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
      background: linear-gradient(135deg, var(--app-primary), var(--app-primary-deep));
      color: #0B0F1E; font-size: 16px; font-weight: 600; cursor: pointer;
      display: flex; align-items: center; gap: 10px;
      box-shadow: 0 6px 20px rgba(168, 85, 247, 0.25);
      transition: transform 0.08s ease;
    }
    .calc-btn:active { transform: scale(0.96); }
    .calc-btn ion-icon { font-size: 20px; }

    .result-card {
      position: relative;
      margin-top: 22px; padding: 16px 44px 14px 20px;
      min-width: 240px; text-align: left;
      background: rgba(36, 28, 64, 0.65);
      border: 1px solid rgba(168, 85, 247, 0.28);
      border-radius: 16px;
    }
    .result-label {
      font-size: 10px; letter-spacing: 1.1px; text-transform: uppercase;
      color: var(--app-white-50);
    }
    .result-expression {
      margin-top: 6px; font-size: 15px; color: var(--app-white-70);
    }
    .result-value {
      margin-top: 2px; font-size: 30px; font-weight: 700;
      color: var(--app-primary); line-height: 1.2;
    }
    .result-time {
      margin-top: 4px; font-size: 11px; color: var(--app-white-30);
    }
    .dismiss {
      position: absolute; top: 10px; right: 10px;
      width: 26px; height: 26px; border-radius: 50%;
      border: none; background: rgba(255,255,255,0.07);
      color: var(--app-white-50); cursor: pointer;
      display: flex; align-items: center; justify-content: center;
    }
    .dismiss ion-icon { font-size: 15px; }
  `],
})
export class HomePage {
  private router = inject(Router);
  private navState = inject(NavigationStateService);

  /** The last calculation sent from the calculator, or null. */
  readonly calculation = this.navState.lastCalculation;

  constructor() {
    addIcons({ calculatorOutline, closeOutline });
  }

  openCalculator() {
    this.router.navigate(['/calculator']);
  }

  clearCalculation() {
    this.navState.lastCalculation.set(null);
  }
}
