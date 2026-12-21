import { Injectable, signal } from '@angular/core';
import { ForecastDay } from '../models/weather.model';
import { Student } from '../models/student.model';

@Injectable({ providedIn: 'root' })
export class NavigationStateService {
  forecastData?: {
    selectedDay: ForecastDay;
    allDays: ForecastDay[];
    selectedIndex: number;
  };

  studentData?: Student;
  studentFormData?: Student | null;

  /**
   * The last calculation the user sent to the home screen.
   *
   * A signal rather than a plain field: the tabs shell keeps every page
   * alive, so the home page is never re-created and would not notice a
   * plain assignment. Reading a signal in its template makes it update.
   */
  readonly lastCalculation = signal<Calculation | null>(null);
}

/** One completed calculation, e.g. "12 + 15" giving "27". */
export interface Calculation {
  expression: string;
  result: string;
  at: Date;
}
