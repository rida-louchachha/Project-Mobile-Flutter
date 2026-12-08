import { Injectable } from '@angular/core';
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
}
