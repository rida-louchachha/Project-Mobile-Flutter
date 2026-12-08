import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { ApiConstants } from '../core/constants';
import { WeatherData } from '../models/weather.model';

@Injectable({ providedIn: 'root' })
export class WeatherService {
  private http = inject(HttpClient);

  getForecast(city?: string): Observable<WeatherData> {
    const url = `${ApiConstants.baseUrl}${ApiConstants.forecastEndpoint}`;
    return this.http.get<WeatherData>(url, {
      params: {
        key: ApiConstants.apiKey,
        q: city ?? ApiConstants.defaultCity,
        days: ApiConstants.forecastDays.toString(),
        aqi: 'no',
        alerts: 'no',
      },
    });
  }
}
