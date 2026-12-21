import { Component, Input } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ClassStats, mentionFor } from '../../models/student.model';

/**
 * A summary of the whole class: a ring showing what share of the recorded
 * marks are a pass, the class average in the middle, and three counts.
 *
 * The Flutter application draws the same ring with a CustomPainter on a
 * canvas. Here it is an SVG circle whose dash pattern is set from the
 * percentage, which is the idiomatic way to do it on the web and needs no
 * drawing code at all.
 */
@Component({
  selector: 'app-class-overview',
  standalone: true,
  imports: [CommonModule],
  template: `
    <div class="card">
      <div class="card-head">
        <span class="dot-icon"></span>
        <span>CLASS OVERVIEW</span>
      </div>

      <div class="body">
        <div class="ring-wrap">
          <svg viewBox="0 0 120 120" class="ring">
            <defs>
              <linearGradient id="ringGrad" x1="0" y1="0" x2="1" y2="1">
                <stop offset="0%" stop-color="var(--app-primary)"/>
                <stop offset="100%" stop-color="#4CAF50"/>
              </linearGradient>
            </defs>

            <!-- Track -->
            <circle cx="60" cy="60" [attr.r]="radius"
                    fill="none" stroke="rgba(255,255,255,0.08)"
                    [attr.stroke-width]="stroke"/>

            <!-- Passing share. Rotated a quarter turn so it starts at the
                 top rather than at three o'clock. -->
            @if (!isEmpty) {
              <circle cx="60" cy="60" [attr.r]="radius"
                      fill="none" stroke="url(#ringGrad)"
                      [attr.stroke-width]="stroke"
                      stroke-linecap="round"
                      [attr.stroke-dasharray]="circumference"
                      [attr.stroke-dashoffset]="dashOffset"
                      transform="rotate(-90 60 60)"/>
            }
          </svg>

          <div class="ring-centre">
            <div class="avg">{{ isEmpty ? '—' : stats.moyenneClasse.toFixed(2) }}</div>
            <div class="avg-label">moyenne</div>
          </div>
        </div>

        <div class="lines">
          <div class="line">
            <span class="bullet" style="background:var(--app-primary)"></span>
            <span class="label">Students</span>
            <span class="value">{{ stats.etudiants }}</span>
          </div>
          <div class="line">
            <span class="bullet" style="background:#4CAF50"></span>
            <span class="label">Marks passed</span>
            <span class="value">{{ stats.admis }}</span>
          </div>
          <div class="line">
            <span class="bullet" style="background:#EF5350"></span>
            <span class="label">Marks failed</span>
            <span class="value">{{ stats.ajournes }}</span>
          </div>
        </div>
      </div>

      <div class="caption">
        @if (isEmpty) {
          No marks recorded yet
        } @else {
          {{ passPercent }}% of the {{ stats.notes }} recorded marks are a pass
          &middot; {{ mention }}
        }
      </div>
    </div>
  `,
  styles: [`
    .card {
      margin: 0 20px 12px; padding: 14px 16px 16px;
      background: rgba(28, 32, 56, 0.5);
      border: 1px solid rgba(255,255,255,0.06);
      border-radius: 18px;
    }
    .card-head {
      display: flex; align-items: center; gap: 6px;
      font-size: 11px; letter-spacing: 1.1px; font-weight: 600;
      color: var(--app-white-50);
    }
    .dot-icon {
      width: 10px; height: 10px; border-radius: 2px;
      background: var(--app-white-50); opacity: 0.6;
    }

    .body { display: flex; align-items: center; gap: 18px; margin-top: 14px; }

    .ring-wrap { position: relative; width: 104px; height: 104px; flex: none; }
    .ring { width: 104px; height: 104px; display: block; }
    .ring-centre {
      position: absolute; inset: 0;
      display: flex; flex-direction: column;
      align-items: center; justify-content: center;
    }
    .avg {
      font-size: 22px; font-weight: 700; color: var(--app-white); line-height: 1.1;
    }
    .avg-label { font-size: 10px; color: var(--app-white-50); }

    .lines { flex: 1; display: flex; flex-direction: column; gap: 10px; }
    .line { display: flex; align-items: center; gap: 8px; }
    .bullet { width: 8px; height: 8px; border-radius: 50%; flex: none; }
    .label { flex: 1; font-size: 12.5px; color: var(--app-white-70); }
    .value { font-size: 15px; font-weight: 700; color: var(--app-white); }

    .caption {
      margin-top: 12px; font-size: 11.5px; line-height: 1.3;
      color: var(--app-white-50);
    }
  `],
})
export class ClassOverviewComponent {
  @Input({ required: true }) stats!: ClassStats;

  readonly radius = 50;
  readonly stroke = 10;

  get circumference(): number {
    return 2 * Math.PI * this.radius;
  }

  get isEmpty(): boolean {
    return !this.stats || this.stats.notes === 0;
  }

  /** Share of marks that are a pass, 0 when nothing has been graded yet. */
  get passRate(): number {
    if (this.isEmpty) return 0;
    return this.stats.admis / this.stats.notes;
  }

  get passPercent(): number {
    return Math.round(this.passRate * 100);
  }

  /**
   * How much of the circle to leave undrawn. A dash array of the full
   * circumference plus an offset of the remaining part shows exactly the
   * passing share.
   */
  get dashOffset(): number {
    return this.circumference * (1 - this.passRate);
  }

  get mention(): string {
    return mentionFor(this.stats.moyenneClasse).toLowerCase();
  }
}
