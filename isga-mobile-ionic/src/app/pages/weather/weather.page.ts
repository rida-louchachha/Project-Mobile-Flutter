import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { IonContent, IonRefresher, IonRefresherContent, IonIcon, IonSpinner } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import {
  locationOutline, ellipsisVertical, cloudOffline, refreshOutline,
  waterOutline, umbrellaOutline, chevronForward,
} from 'ionicons/icons';
import { WeatherService } from '../../services/weather.service';
import { LocationService } from '../../services/location.service';
import { NavigationStateService } from '../../services/navigation-state.service';
import { WeatherData, ForecastDay } from '../../models/weather.model';
import { getWeatherAsset, formatWeatherDate, formatHour, formatDayName, isToday } from '../../core/weather-utils';

@Component({
  selector: 'app-weather-page',
  standalone: true,
  imports: [CommonModule, IonContent, IonRefresher, IonRefresherContent, IonIcon, IonSpinner],
  template: `
    <ion-content [scrollEvents]="true" (ionScroll)="onScroll($event)">
      <ion-refresher slot="fixed" (ionRefresh)="doRefresh($event)">
        <ion-refresher-content pullingIcon="lines" refreshingSpinner="crescent"></ion-refresher-content>
      </ion-refresher>

      @if (loading) {
        <div class="center-state">
          <ion-spinner name="crescent" color="primary"></ion-spinner>
        </div>
      } @else if (error) {
        <div class="center-state">
          <ion-icon name="cloud-offline" class="error-icon"></ion-icon>
          <h3>Unable to load weather</h3>
          <p class="error-text">{{ error }}</p>
          <button class="retry-btn" (click)="loadWeather()">
            <ion-icon name="refresh-outline"></ion-icon>
            Retry
          </button>
        </div>
      } @else if (weather) {
        <div class="weather-content"
             [style.transform]="'scale(' + headerScale + ')'"
             [style.opacity]="headerOpacity">
          <div class="header-section">
            <div class="location-row">
              <ion-icon name="location-outline" class="loc-icon"></ion-icon>
              <span class="loc-name">{{ weather.location.name }}</span>
              <ion-icon name="ellipsis-vertical" class="more-icon"></ion-icon>
            </div>

            <div class="updated-badge">
              <span class="dot"></span>
              <span>Updated</span>
            </div>

            <div class="weather-icon-wrap">
              <div class="icon-glow"></div>
              <img [src]="getAsset(weather.current.condition.code, weather.current.is_day)" class="weather-icon" alt="weather"/>
            </div>

            <div class="temp-row">
              <span class="temp-value">{{ weather.current.temp_c | number:'1.0-0' }}</span>
              <span class="temp-degree">&deg;</span>
            </div>

            <div class="condition-text">{{ weather.current.condition.text }}</div>
            <div class="date-text">{{ formatDate(weather.location.localtime) }}</div>
          </div>
        </div>

        <div class="stats-row">
          <div class="stat-item">
            <ion-icon name="location-outline" style="font-size:20px;color:var(--app-white-50)"></ion-icon>
            <span class="stat-value">{{ weather.current.wind_kph | number:'1.0-0' }} km/h</span>
            <span class="stat-label">Wind</span>
          </div>
          <div class="stat-divider"></div>
          <div class="stat-item">
            <ion-icon name="water-outline" style="font-size:20px;color:var(--app-white-50)"></ion-icon>
            <span class="stat-value">{{ weather.current.humidity }}%</span>
            <span class="stat-label">Humidity</span>
          </div>
          <div class="stat-divider"></div>
          <div class="stat-item">
            <ion-icon name="umbrella-outline" style="font-size:20px;color:var(--app-white-50)"></ion-icon>
            <span class="stat-value">{{ todayChanceOfRain }}%</span>
            <span class="stat-label">Rain chance</span>
          </div>
        </div>

        <div class="section-header">
          <span class="section-title">Today</span>
          <span class="feels-like">Feels like {{ weather.current.feelslike_c | number:'1.0-0' }}&deg;</span>
        </div>

        @if (todayForecast) {
          <div class="hourly-scroll">
            @for (hour of upcomingHours; track hour.time; let i = $index) {
              <button class="hour-card" [class.selected]="i === selectedHourIndex" (click)="selectedHourIndex = i">
                <span class="hour-time">{{ i === 0 ? 'Now' : formatHourTime(hour.time) }}</span>
                <img [src]="getAsset(hour.condition.code, hour.is_day)" class="hour-icon" alt="weather"/>
                <span class="hour-temp">{{ hour.temp_c | number:'1.0-0' }}&deg;</span>
              </button>
            }
          </div>
        }

        <div class="section-title" style="padding: 28px 20px 8px;">7-Day Forecast</div>

        @for (day of weather.forecast.forecastday; track day.date; let i = $index) {
          <button class="day-row" (click)="openForecastDetail(i)">
            <span class="day-name" [class.today]="isDayToday(day.date)">
              {{ isDayToday(day.date) ? 'Today' : getDayName(day.date) }}
            </span>
            <img [src]="getAsset(day.day.condition.code, 1)" class="day-icon" alt="weather"/>
            <span class="day-condition">{{ day.day.condition.text }}</span>
            <span class="day-max">+{{ day.day.maxtemp_c | number:'1.0-0' }}&deg;</span>
            <span class="day-min">+{{ day.day.mintemp_c | number:'1.0-0' }}&deg;</span>
            <ion-icon name="chevron-forward" class="day-chevron"></ion-icon>
          </button>
        }
        <div style="height: 20px;"></div>
      }
    </ion-content>
  `,
  styles: [`
    :host { display: flex; flex-direction: column; height: 100%; }

    .center-state {
      display: flex; flex-direction: column; align-items: center; justify-content: center;
      height: 100%; padding: 32px; text-align: center;
      h3 { font-size: 20px; font-weight: 600; color: var(--app-white); margin: 16px 0 8px; }
      .error-text { font-size: 12px; color: var(--app-white-50); }
      .error-icon { font-size: 64px; color: var(--app-white-30); }
    }
    .retry-btn {
      margin-top: 24px; padding: 10px 24px; border-radius: 8px; border: none;
      background: var(--app-primary-cyan); color: var(--app-background);
      font-size: 14px; font-weight: 600; display: flex; align-items: center; gap: 6px; cursor: pointer;
    }

    .header-section { padding: 16px 20px 8px; text-align: center; }
    .location-row {
      display: flex; align-items: center; justify-content: center; gap: 4px;
      .loc-icon { font-size: 18px; color: var(--app-primary-cyan); }
      .loc-name { font-size: 16px; font-weight: 500; color: var(--app-white); }
      .more-icon { font-size: 18px; color: var(--app-white-50); margin-left: 4px; }
    }
    .updated-badge {
      display: inline-flex; align-items: center; gap: 6px; margin-top: 4px;
      padding: 3px 10px; border-radius: 12px;
      background: rgba(0, 212, 255, 0.15);
      .dot { width: 6px; height: 6px; border-radius: 50%; background: var(--app-accent-cyan); }
      span { font-size: 11px; color: var(--app-accent-cyan); }
    }
    .weather-icon-wrap {
      position: relative; height: 160px; display: flex; align-items: center; justify-content: center; margin-top: 20px;
      .icon-glow {
        position: absolute; width: 120px; height: 120px; border-radius: 50%;
        box-shadow: 0 0 60px 20px rgba(0, 212, 255, 0.15);
      }
      .weather-icon { width: 150px; height: 150px; object-fit: contain; position: relative; z-index: 1; }
    }
    .temp-row {
      display: flex; align-items: flex-start; justify-content: center;
      .temp-value { font-size: 80px; font-weight: 200; color: var(--app-white); line-height: 1; }
      .temp-degree { font-size: 36px; font-weight: 300; color: var(--app-white-70); padding-top: 8px; }
    }
    .condition-text { font-size: 22px; font-weight: 500; color: var(--app-white); margin-top: 4px; }
    .date-text { font-size: 14px; color: var(--app-primary-cyan); margin-top: 4px; }

    .stats-row {
      margin: 16px 20px; padding: 16px 0; display: flex; align-items: center;
      background: rgba(28, 32, 56, 0.6); border-radius: 16px;
      border: 1px solid rgba(255, 255, 255, 0.05);
    }
    .stat-item {
      flex: 1; display: flex; flex-direction: column; align-items: center; gap: 6px;
      .stat-value { font-size: 16px; font-weight: 600; color: var(--app-white); }
      .stat-label { font-size: 11px; color: var(--app-white-50); }
    }
    .stat-divider { width: 1px; height: 40px; background: rgba(255, 255, 255, 0.08); }

    .section-header {
      display: flex; justify-content: space-between; align-items: center; padding: 8px 20px 12px;
      .section-title { font-size: 20px; font-weight: 600; color: var(--app-white); }
      .feels-like { font-size: 13px; color: var(--app-white-50); }
    }
    .section-title { font-size: 20px; font-weight: 600; color: var(--app-white); }

    .hourly-scroll {
      display: flex; gap: 8px; padding: 0 16px; overflow-x: auto;
      scrollbar-width: none; &::-webkit-scrollbar { display: none; }
    }
    .hour-card {
      flex-shrink: 0; width: 72px; padding: 12px 4px; border-radius: 20px; border: none;
      background: rgba(28, 32, 56, 0.5); border: 1px solid rgba(255, 255, 255, 0.05);
      display: flex; flex-direction: column; align-items: center; justify-content: space-between;
      gap: 8px; height: 110px; cursor: pointer; -webkit-tap-highlight-color: transparent;
      .hour-time { font-size: 12px; font-weight: 400; color: var(--app-white-50); }
      .hour-icon { width: 36px; height: 36px; object-fit: contain; }
      .hour-temp { font-size: 16px; font-weight: 600; color: var(--app-white-70); }
      &.selected {
        background: linear-gradient(135deg, #00B4D8, #0077B6); border: none;
        .hour-time { font-weight: 600; color: var(--app-white); }
        .hour-temp { color: var(--app-white); }
      }
    }

    .day-row {
      display: flex; align-items: center; margin: 4px 20px; padding: 14px 16px;
      background: rgba(28, 32, 56, 0.4); border-radius: 14px; border: none;
      width: calc(100% - 40px); cursor: pointer; -webkit-tap-highlight-color: transparent;
      .day-name {
        width: 50px; font-size: 14px; font-weight: 400; color: var(--app-white-70); text-align: left;
        &.today { font-weight: 600; color: var(--app-primary-cyan); }
      }
      .day-icon { width: 32px; height: 32px; object-fit: contain; margin-left: 8px; }
      .day-condition { flex: 1; font-size: 13px; color: var(--app-white-70); margin-left: 12px; text-align: left; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
      .day-max { font-size: 15px; font-weight: 600; color: var(--app-white); }
      .day-min { font-size: 15px; color: var(--app-white-50); margin-left: 6px; }
      .day-chevron { font-size: 18px; color: var(--app-white-30); margin-left: 8px; }
    }
  `],
})
export class WeatherPage implements OnInit {
  private weatherService = inject(WeatherService);
  private locationService = inject(LocationService);
  private navState = inject(NavigationStateService);
  private router = inject(Router);

  weather: WeatherData | null = null;
  loading = true;
  error = '';
  scrollOffset = 0;
  selectedHourIndex = 0;

  get headerOpacity(): number { return Math.max(0, Math.min(1, 1 - this.scrollOffset / 200)); }
  get headerScale(): number { return Math.max(0.7, Math.min(1, 1 - this.scrollOffset / 500)); }

  get todayForecast(): ForecastDay | null {
    return this.weather?.forecast.forecastday[0] ?? null;
  }

  get todayChanceOfRain(): number {
    return this.todayForecast?.day.daily_chance_of_rain ?? 0;
  }

  get upcomingHours() {
    if (!this.todayForecast) return [];
    const now = new Date();
    const cutoff = new Date(now.getTime() - 3600000);
    return this.todayForecast.hour
      .filter(h => { const t = new Date(h.time); return !isNaN(t.getTime()) && t > cutoff; })
      .slice(0, 12);
  }

  constructor() {
    addIcons({ locationOutline, ellipsisVertical, cloudOffline, refreshOutline, waterOutline, umbrellaOutline, chevronForward });
  }

  ngOnInit() { this.loadWeather(); }

  async loadWeather() {
    this.loading = true;
    this.error = '';
    try {
      const location = await this.locationService.getLocation();
      this.weatherService.getForecast(location).subscribe({
        next: data => { this.weather = data; this.loading = false; },
        error: err => { this.error = err.message || 'Unknown error'; this.loading = false; },
      });
    } catch (e: any) {
      this.error = e.message || 'Unknown error';
      this.loading = false;
    }
  }

  onScroll(event: any) {
    this.scrollOffset = event?.detail?.scrollTop ?? 0;
  }

  doRefresh(event: any) {
    this.loadWeather();
    setTimeout(() => event.target.complete(), 1500);
  }

  openForecastDetail(index: number) {
    if (!this.weather) return;
    this.navState.forecastData = {
      selectedDay: this.weather.forecast.forecastday[index],
      allDays: this.weather.forecast.forecastday,
      selectedIndex: index,
    };
    this.router.navigate(['/forecast-detail']);
  }

  getAsset = getWeatherAsset;
  formatDate = formatWeatherDate;
  formatHourTime = formatHour;
  getDayName = formatDayName;
  isDayToday = isToday;
}
