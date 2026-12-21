import { Component, Input } from '@angular/core';
import { CommonModule } from '@angular/common';
import { StudentNote, SubjectStat, noteLabel } from '../../models/student.model';

/**
 * Each of a student's marks as a bar on the 0–20 scale, with the class
 * average for that subject marked on the same bar.
 *
 * The list of marks already says what the student scored. What it cannot say
 * is whether 12 was a good 12, which is the question this answers.
 *
 * The Flutter version positions the bar and the markers with a Stack and a
 * LayoutBuilder to get the pixel width. Here the percentages go straight into
 * CSS `left` and `width`, so the browser does the arithmetic.
 */
@Component({
  selector: 'app-subject-comparison',
  standalone: true,
  imports: [CommonModule],
  template: `
    @if (notes?.length) {
      <div class="card">
        <div class="card-head">
          <span class="head-icon"></span>
          <span>AGAINST THE CLASS</span>
        </div>

        @for (note of notes; track note.code) {
          <div class="row">
            <div class="row-head">
              <span class="subject">{{ label(note) }}</span>
              <span class="mark" [class.fail]="note.note < 10">
                {{ note.note.toFixed(1) }}
              </span>
              <span class="over">/20</span>
            </div>

            <div class="bar">
              <div class="fill"
                   [class.fail]="note.note < 10"
                   [style.width.%]="pct(note.note)"></div>
              <div class="pass-line"></div>
              @if (classAverage(note.code) !== null) {
                <div class="class-marker"
                     [style.left.%]="pct(classAverage(note.code)!)"></div>
              }
            </div>

            <div class="caption">{{ comparison(note) }}</div>
          </div>
        }

        <div class="legend">
          <span class="legend-marker"></span>
          the marker is the class average &middot; the line at 10 is the pass
        </div>
      </div>
    }
  `,
  styles: [`
    .card {
      margin: 12px 20px 0; padding: 14px 16px 16px;
      background: rgba(36, 28, 64, 0.5);
      border: 1px solid rgba(255, 255, 255, 0.06);
      border-radius: 18px;
    }
    .card-head {
      display: flex; align-items: center; gap: 6px;
      font-size: 11px; letter-spacing: 1.1px; font-weight: 600;
      color: var(--app-white-50); margin-bottom: 14px;
    }
    .head-icon {
      width: 10px; height: 10px; border-radius: 2px;
      background: var(--app-white-50); opacity: 0.6;
    }

    .row { margin-bottom: 14px; }
    .row-head { display: flex; align-items: baseline; gap: 6px; }
    .subject {
      flex: 1; min-width: 0; font-size: 13px; color: var(--app-white);
      overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
    }
    .mark { font-size: 14px; font-weight: 700; color: #4CAF50; }
    .mark.fail { color: #EF5350; }
    .over { font-size: 11px; color: var(--app-white-30); }

    .bar {
      position: relative; height: 10px; margin-top: 6px;
      background: rgba(255, 255, 255, 0.07); border-radius: 5px;
    }
    .fill {
      position: absolute; left: 0; top: 0; bottom: 0; border-radius: 5px;
      background: linear-gradient(90deg, rgba(76,175,80,0.55), #4CAF50);
    }
    .fill.fail {
      background: linear-gradient(90deg, rgba(239,83,80,0.55), #EF5350);
    }
    .pass-line {
      position: absolute; left: 50%; top: -2px; bottom: -2px; width: 1px;
      background: rgba(255, 255, 255, 0.25);
    }
    .class-marker {
      position: absolute; top: -3px; bottom: -3px; width: 3px;
      margin-left: -1.5px; border-radius: 2px;
      background: var(--app-white-70);
    }

    .caption { margin-top: 5px; font-size: 11px; color: var(--app-white-50); }

    .legend {
      display: flex; align-items: center; gap: 6px;
      font-size: 10.5px; color: var(--app-white-30);
    }
    .legend-marker {
      width: 10px; height: 3px; border-radius: 2px;
      background: var(--app-white-70);
    }
  `],
})
export class SubjectComparisonComponent {
  @Input({ required: true }) notes: StudentNote[] = [];
  @Input({ required: true }) subjects: SubjectStat[] = [];

  private readonly max = 20;

  label(note: StudentNote): string {
    return noteLabel(note);
  }

  /** A mark as a percentage of the 0–20 scale. */
  pct(value: number): number {
    return Math.max(0, Math.min(100, (value / this.max) * 100));
  }

  /**
   * The class average for a subject, or null when nobody has a mark in it —
   * in which case there is nothing to compare against.
   */
  classAverage(code: string): number | null {
    const found = this.subjects.find(s => s.code === code);
    if (!found || found.nombreNotes === 0) return null;
    return found.moyenne;
  }

  comparison(note: StudentNote): string {
    const avg = this.classAverage(note.code);
    if (avg === null) return 'no class average yet';
    const diff = note.note - avg;
    if (Math.abs(diff) < 0.05) return 'exactly the class average';
    const word = diff > 0 ? 'above' : 'below';
    return `${Math.abs(diff).toFixed(1)} ${word} the class (${avg.toFixed(2)})`;
  }
}
