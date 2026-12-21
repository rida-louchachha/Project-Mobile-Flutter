import { Component, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { IonContent, IonIcon, NavController } from '@ionic/angular/standalone';
import { Router } from '@angular/router';
import { NavigationStateService } from '../../services/navigation-state.service';
import { addIcons } from 'ionicons';
import { arrowForwardCircleOutline, arrowBackOutline, backspaceOutline } from 'ionicons/icons';

type Operator = '+' | '-' | '×' | '÷';

@Component({
  selector: 'app-calculator-page',
  standalone: true,
  imports: [CommonModule, IonContent, IonIcon],
  template: `
    <ion-content [fullscreen]="true" class="calc-content">
      <div class="page">

        <div class="top-bar">
          <button class="circle-btn" (click)="goBack()" aria-label="Back">
            <ion-icon name="arrow-back-outline"></ion-icon>
          </button>
          <span class="title">Calculatrice</span>
          <span class="spacer"></span>
        </div>

        <!-- Screen. Once a result is showing it can be tapped to send the
             calculation to the home screen. -->
        <div class="screen"
             [class.tappable]="hasResult"
             (click)="sendToHome()">
          <div class="history">{{ history }}</div>
          <div class="display" [class.small]="display.length > 9">
            {{ display }}
          </div>
          @if (hasResult) {
            <div class="send-hint">
              <ion-icon name="arrow-forward-circle-outline"></ion-icon>
              Appuyer pour envoyer a l'accueil
            </div>
          }
        </div>

        <!-- Keypad -->
        <div class="keys">
          <button class="key fn" (click)="clear()">C</button>
          <button class="key fn" (click)="toggleSign()">+/−</button>
          <button class="key fn" (click)="percent()">%</button>
          <button class="key op" [class.active]="pendingOp === '÷'"
                  (click)="setOperator('÷')">÷</button>

          <button class="key" (click)="digit('7')">7</button>
          <button class="key" (click)="digit('8')">8</button>
          <button class="key" (click)="digit('9')">9</button>
          <button class="key op" [class.active]="pendingOp === '×'"
                  (click)="setOperator('×')">×</button>

          <button class="key" (click)="digit('4')">4</button>
          <button class="key" (click)="digit('5')">5</button>
          <button class="key" (click)="digit('6')">6</button>
          <button class="key op" [class.active]="pendingOp === '-'"
                  (click)="setOperator('-')">−</button>

          <button class="key" (click)="digit('1')">1</button>
          <button class="key" (click)="digit('2')">2</button>
          <button class="key" (click)="digit('3')">3</button>
          <button class="key op" [class.active]="pendingOp === '+'"
                  (click)="setOperator('+')">+</button>

          <button class="key" (click)="digit('0')">0</button>
          <button class="key" (click)="decimal()">,</button>
          <button class="key" (click)="backspace()" aria-label="Backspace">
            <ion-icon name="backspace-outline"></ion-icon>
          </button>
          <button class="key equals" (click)="equals()">=</button>
        </div>

      </div>
    </ion-content>
  `,
  styles: [`
    .calc-content { --background: var(--app-background); }
    /* On a phone the column fills the screen. In a desktop browser it is
       centred as a card instead of stretching to the window height, which
       otherwise leaves a large empty band above the display. */
    .calc-content::part(scroll) {
      display: flex; align-items: center; justify-content: center;
    }
    .page {
      display: flex; flex-direction: column;
      height: 100%; max-height: 680px;
      width: 100%; max-width: 400px;
      padding: 0 20px 24px; box-sizing: border-box;
    }

    .top-bar {
      display: flex; align-items: center; gap: 12px;
      padding: 12px 0 4px;
    }
    .title { font-size: 16px; font-weight: 500; color: var(--app-white); }
    .spacer { flex: 1; }
    .circle-btn {
      width: 40px; height: 40px; border-radius: 50%; border: none;
      background: rgba(255,255,255,0.08); color: var(--app-white);
      display: flex; align-items: center; justify-content: center;
      font-size: 18px; cursor: pointer;
    }

    .screen {
      flex: 1; display: flex; flex-direction: column;
      align-items: flex-end; justify-content: flex-end;
      padding: 16px 8px; min-height: 90px; overflow: hidden;
      border-radius: 16px; transition: background 0.15s ease;
    }
    .screen.tappable { cursor: pointer; }
    .screen.tappable:active { background: rgba(168, 85, 247, 0.07); }
    .send-hint {
      display: flex; align-items: center; gap: 5px;
      margin-top: 8px; font-size: 11px; color: var(--app-primary);
      opacity: 0.85;
    }
    .send-hint ion-icon { font-size: 14px; }
    .history {
      font-size: 15px; color: var(--app-white-50);
      min-height: 20px; margin-bottom: 6px;
      max-width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
    }
    .display {
      font-size: clamp(38px, 11vw, 52px); font-weight: 300; color: var(--app-white);
      line-height: 1.1; max-width: 100%;
      overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
    }
    .display.small { font-size: clamp(26px, 8vw, 36px); }

    .keys {
      display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px;
    }
    .key {
      height: clamp(50px, 8.5vh, 74px); border: none; border-radius: 18px;
      background: rgba(255,255,255,0.06); color: var(--app-white);
      font-size: 24px; font-weight: 500; cursor: pointer;
      display: flex; align-items: center; justify-content: center;
      transition: background 0.15s ease, transform 0.08s ease;
    }
    .key:active { transform: scale(0.94); background: rgba(255,255,255,0.14); }
    .key.fn { color: var(--app-primary); background: rgba(168, 85, 247,0.08); }
    .key.op {
      color: var(--app-primary); background: rgba(168, 85, 247,0.12);
      font-size: 26px;
    }
    .key.op.active {
      background: linear-gradient(135deg, var(--app-primary), var(--app-primary-deep));
      color: #0B0F1E;
    }
    .key.equals {
      background: linear-gradient(135deg, var(--app-primary), var(--app-primary-deep));
      color: #0B0F1E; font-weight: 700;
    }
    .key ion-icon { font-size: 22px; }
  `],
})
export class CalculatorPage {
  private navCtrl = inject(NavController);
  private router = inject(Router);
  private navState = inject(NavigationStateService);

  /**
   * True while a finished result is on screen, i.e. equals was the last
   * thing pressed. Typing anything new clears it, so only a real result can
   * be sent to the home screen.
   */
  hasResult = false;

  /** The two operands and the operator, e.g. "12 + 15". */
  private expression = '';

  /** What the screen shows. Always a string, so "0," is representable. */
  display = '0';

  /** The running expression above the display, e.g. "12 + ". */
  history = '';

  /** The left operand, kept while the right one is being typed. */
  private accumulator: number | null = null;

  /** The operator waiting for its right operand. */
  pendingOp: Operator | null = null;

  /**
   * True when the next digit starts a new number rather than appending.
   * It is set after an operator or an equals, so "2 + 3" replaces the 2
   * rather than producing 23.
   */
  private startNew = true;

  constructor() {
    addIcons({ arrowBackOutline, backspaceOutline, arrowForwardCircleOutline });
  }

  goBack() {
    this.navCtrl.back();
  }

  // -----------------------------------------------------------------
  // Entry
  // -----------------------------------------------------------------

  digit(d: string) {
    this.hasResult = false;
    if (this.startNew) {
      this.display = d;
      this.startNew = false;
      return;
    }
    // A lone leading zero is replaced, not appended to.
    this.display = this.display === '0' ? d : this.display + d;
  }

  decimal() {
    this.hasResult = false;
    if (this.startNew) {
      this.display = '0,';
      this.startNew = false;
      return;
    }
    if (!this.display.includes(',')) this.display += ',';
  }

  backspace() {
    this.hasResult = false;
    if (this.startNew) return;
    this.display = this.display.length > 1
      ? this.display.slice(0, -1)
      : '0';
    if (this.display === '0') this.startNew = true;
  }

  clear() {
    this.hasResult = false;
    this.expression = '';
    this.display = '0';
    this.history = '';
    this.accumulator = null;
    this.pendingOp = null;
    this.startNew = true;
  }

  toggleSign() {
    this.hasResult = false;
    if (this.display === '0') return;
    this.display = this.display.startsWith('-')
      ? this.display.slice(1)
      : '-' + this.display;
  }

  percent() {
    this.hasResult = false;
    this.display = this.format(this.value / 100);
    this.startNew = true;
  }

  // -----------------------------------------------------------------
  // Arithmetic
  // -----------------------------------------------------------------

  setOperator(op: Operator) {
    this.hasResult = false;
    // Pressing an operator twice only changes which one is pending.
    if (this.pendingOp && this.startNew) {
      this.pendingOp = op;
      this.history = `${this.format(this.accumulator ?? 0)} ${op} `;
      return;
    }

    if (this.pendingOp !== null && this.accumulator !== null) {
      // Chain: finish the previous operation before starting the next.
      const result = this.apply(this.accumulator, this.value, this.pendingOp);
      if (result === null) return this.showError();
      this.accumulator = result;
      this.display = this.format(result);
    } else {
      this.accumulator = this.value;
    }

    this.pendingOp = op;
    this.history = `${this.format(this.accumulator)} ${op} `;
    this.startNew = true;
  }

  equals() {
    if (this.pendingOp === null || this.accumulator === null) return;

    const right = this.value;
    const result = this.apply(this.accumulator, right, this.pendingOp);
    if (result === null) return this.showError();

    this.expression =
      `${this.format(this.accumulator)} ${this.pendingOp} ${this.format(right)}`;
    this.history = `${this.expression} =`;
    this.display = this.format(result);
    this.accumulator = null;
    this.pendingOp = null;
    this.startNew = true;
    this.hasResult = true;
  }

  /**
   * Sends the finished calculation to the home screen and goes there.
   *
   * Does nothing unless a result is actually on screen, so tapping a
   * half-typed number cannot navigate away by accident.
   */
  sendToHome() {
    if (!this.hasResult) return;
    this.navState.lastCalculation.set({
      expression: this.expression,
      result: this.display,
      at: new Date(),
    });
    this.router.navigate(['/tabs']);
  }

  /** Returns null when the operation has no result, i.e. division by zero. */
  private apply(a: number, b: number, op: Operator): number | null {
    switch (op) {
      case '+': return a + b;
      case '-': return a - b;
      case '×': return a * b;
      case '÷': return b === 0 ? null : a / b;
    }
  }

  private showError() {
    this.hasResult = false;
    this.display = 'Division par 0';
    this.history = '';
    this.accumulator = null;
    this.pendingOp = null;
    this.startNew = true;
  }

  // -----------------------------------------------------------------
  // Conversion
  // -----------------------------------------------------------------

  /** The displayed text as a number; the comma is the decimal separator. */
  private get value(): number {
    const n = Number(this.display.replace(',', '.'));
    return Number.isFinite(n) ? n : 0;
  }

  /**
   * A number as display text.
   *
   * Floating point leaves 0.1 + 0.2 as 0.30000000000000004, so the result is
   * rounded to ten significant digits before being shown; that is far below
   * the precision a calculator of this kind claims, and removes the artefact.
   */
  private format(n: number): string {
    if (!Number.isFinite(n)) return 'Erreur';
    const rounded = Number(n.toPrecision(10));
    return String(rounded).replace('.', ',');
  }
}
