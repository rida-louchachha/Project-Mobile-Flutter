import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { IonContent, IonIcon } from '@ionic/angular/standalone';
import { NavController } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import { arrowBackOutline, ellipsisVertical, calendarOutline, waterOutline, umbrellaOutline } from 'ionicons/icons';
import { NavigationStateService } from '../../services/navigation-state.service';
import { ForecastDay } from '../../models/weather.model';
import { getWeatherAsset, formatHour, formatDayName, isToday, isTomorrow, formatFullDayName } from '../../core/weather-utils';

@Component({
  selector: 'app-forecast-detail-page',
  standalone: true,
  imports: [CommonModule, IonContent, IonIcon],
  template: `
    <ion-content>
      @if (selectedDay && allDays.length) {
        <div class="detail-content">
          <!-- App bar -->
          <div class="app-bar">
            <button class="circle-btn" (click)="goBack()">
              <ion-icon name="arrow-back-outline"></ion-icon>
            </button>
            <div class="bar-center">
              <ion-icon name="calendar-outline" style="font-size:18px;color:var(--app-white-70)"></ion-icon>
              <span class="bar-title">7 days</span>
            </div>
            <button class="circle-btn">
              <ion-icon name="ellipsis-vertical"></ion-icon>
            </button>
          </div>

          <!-- Hero card -->
          <div class="hero-card">
            <div class="hero-label">{{ dayLabel }}</div>
            <div class="hero-row">
              <img [src]="getAsset(selectedDay.day.condition.code, 1)" class="hero-icon" alt="weather"/>
              <div class="hero-temp">
                <span class="hero-max">{{ selectedDay.day.maxtemp_c | number:'1.0-0' }}</span>
                <span class="hero-min">/{{ selectedDay.day.mintemp_c | number:'1.0-0' }}&deg;</span>
              </div>
            </div>
            <div class="hero-condition">{{ selectedDay.day.condition.text }}</div>
            <div class="hero-divider"></div>
            <div class="hero-stats">
              <div class="hero-stat">
                <ion-icon name="location-outline" style="font-size:18px;color:var(--app-white-70)"></ion-icon>
                <span class="hero-stat-val">{{ selectedDay.day.maxwind_kph | number:'1.0-0' }} km/h</span>
                <span class="hero-stat-lbl">Wind</span>
              </div>
              <div class="hero-stat-div"></div>
              <div class="hero-stat">
                <ion-icon name="water-outline" style="font-size:18px;color:var(--app-white-70)"></ion-icon>
                <span class="hero-stat-val">{{ selectedDay.day.avghumidity }}%</span>
                <span class="hero-stat-lbl">Humidity</span>
              </div>
              <div class="hero-stat-div"></div>
              <div class="hero-stat">
                <ion-icon name="umbrella-outline" style="font-size:18px;color:var(--app-white-70)"></ion-icon>
                <span class="hero-stat-val">{{ selectedDay.day.daily_chance_of_rain }}%</span>
                <span class="hero-stat-lbl">Chance of rain</span>
              </div>
            </div>
          </div>

          <!-- Hourly -->
          @if (selectedDay.hour.length) {
            <div class="section-title" style="padding: 24px 20px 12px;">Hourly</div>
            <div class="hourly-scroll">
              @for (hour of selectedDay.hour; track hour.time) {
                <div class="hour-card">
                  <span class="hour-time">{{ formatHourTime(hour.time) }}</span>
                  <img [src]="getAsset(hour.condition.code, hour.is_day)" class="hour-icon" alt="weather"/>
                  <span class="hour-temp">{{ hour.temp_c | number:'1.0-0' }}&deg;</span>
                </div>
              }
            </div>
          }

          <!-- 7-Day Forecast -->
          <div class="section-title" style="padding: 24px 20px 8px;">7-Day Forecast</div>
          @for (day of allDays; track day.date; let i = $index) {
            <button class="day-row" [class.selected]="i === selectedIndex" (click)="selectDay(i)">
              <span class="day-name" [class.highlight]="isDayToday(day.date) || i === selectedIndex">
                {{ isDayToday(day.date) ? 'Today' : getDayName(day.date) }}
              </span>
              <img [src]="getAsset(day.day.condition.code, 1)" class="day-icon" alt="weather"/>
              <span class="day-condition" [class.selected-text]="i === selectedIndex">{{ day.day.condition.text }}</span>
              <span class="day-max">+{{ day.day.maxtemp_c | number:'1.0-0' }}&deg;</span>
              <span class="day-min" [class.selected-min]="i === selectedIndex">+{{ day.day.mintemp_c | number:'1.0-0' }}&deg;</span>
            </button>
          }
          <div style="height: 32px;"></div>
        </div>
      }
    </ion-content>
  `,
  styles: [`
    :host { display: flex; flex-direction: column; height: 100%; }

    .detail-content { padding-top: env(safe-area-inset-top, 0px); }

    .app-bar {
      display: flex; align-items: center; justify-content: space-between;
      padding: 8px 16px;
    }
    .circle-btn {
      width: 40px; height: 40px; border-radius: 50%; border: none;
      background: rgba(255, 255, 255, 0.08);
      display: flex; align-items: center; justify-content: center;
      cursor: pointer; -webkit-tap-highlight-color: transparent;
      ion-icon { font-size: 18px; color: var(--app-white-70); }
    }
    .bar-center {
      display: flex; align-items: center; gap: 8px;
      .bar-title { font-size: 18px; font-weight: 600; color: var(--app-white); }
    }

    .hero-card {
      margin: 8px 20px 0; padding: 24px;
      border-radius: 28px;
      background: linear-gradient(135deg, var(--app-primary), var(--app-primary-deep), #005A8D);
      box-shadow: 0 8px 24px rgba(0, 180, 216, 0.3);
    }
    .hero-label { font-size: 16px; font-weight: 400; color: var(--app-white-70); text-align: center; }
    .hero-row { display: flex; align-items: center; justify-content: center; margin-top: 12px; }
    .hero-icon { width: 100px; height: 100px; object-fit: contain; }
    .hero-temp { display: flex; align-items: flex-start; margin-left: 12px; }
    .hero-max { font-size: 72px; font-weight: 200; color: var(--app-white); line-height: 1; }
    .hero-min { font-size: 24px; font-weight: 300; color: var(--app-white-70); padding-top: 10px; }
    .hero-condition { font-size: 15px; color: var(--app-white-70); text-align: center; margin-top: 4px; }
    .hero-divider { height: 1px; background: rgba(255, 255, 255, 0.12); margin: 20px 0 16px; }
    .hero-stats { display: flex; align-items: center; }
    .hero-stat {
      flex: 1; display: flex; flex-direction: column; align-items: center; gap: 6px;
      .hero-stat-val { font-size: 14px; font-weight: 600; color: var(--app-white); }
      .hero-stat-lbl { font-size: 10px; color: var(--app-white-70); text-align: center; }
    }
    .hero-stat-div { width: 1px; height: 40px; background: rgba(255, 255, 255, 0.15); }

    .section-title { font-size: 20px; font-weight: 600; color: var(--app-white); }

    .hourly-scroll {
      display: flex; gap: 8px; padding: 0 16px; overflow-x: auto;
      scrollbar-width: none; &::-webkit-scrollbar { display: none; }
    }
    .hour-card {
      flex-shrink: 0; width: 68px; padding: 12px 4px; border-radius: 20px;
      background: rgba(28, 32, 56, 0.5); border: 1px solid rgba(255, 255, 255, 0.05);
      display: flex; flex-direction: column; align-items: center; justify-content: space-between;
      gap: 8px; height: 110px;
      .hour-time { font-size: 11px; color: var(--app-white-50); }
      .hour-icon { width: 34px; height: 34px; object-fit: contain; }
      .hour-temp { font-size: 15px; font-weight: 600; color: var(--app-white-70); }
    }

    .day-row {
      display: flex; align-items: center; margin: 4px 20px; padding: 14px 16px;
      background: rgba(28, 32, 56, 0.4); border-radius: 14px; border: none;
      width: calc(100% - 40px); cursor: pointer; -webkit-tap-highlight-color: transparent;
      transition: background 0.2s;
      &.selected {
        background: linear-gradient(135deg, var(--app-primary), var(--app-primary-deep));
        border: none;
      }
      .day-name {
        width: 50px; font-size: 14px; font-weight: 400; color: var(--app-white-70); text-align: left;
        &.highlight { font-weight: 600; color: var(--app-white); }
      }
      .day-icon { width: 32px; height: 32px; object-fit: contain; margin-left: 8px; }
      .day-condition {
        flex: 1; font-size: 13px; color: var(--app-white-70); margin-left: 12px;
        text-align: left; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
        &.selected-text { color: var(--app-white); }
      }
      .day-max { font-size: 15px; font-weight: 600; color: var(--app-white); }
      .day-min {
        font-size: 15px; color: var(--app-white-50); margin-left: 6px;
        &.selected-min { color: rgba(255, 255, 255, 0.7); }
      }
    }
  `],
})
export class ForecastDetailPage implements OnInit {
  private navState = inject(NavigationStateService);
  private navCtrl = inject(NavController);

  selectedDay!: ForecastDay;
  allDays: ForecastDay[] = [];
  selectedIndex = 0;

  constructor() {
    addIcons({ arrowBackOutline, ellipsisVertical, calendarOutline, waterOutline, umbrellaOutline });
  }

  ngOnInit() {
    const data = this.navState.forecastData;
    if (data) {
      this.selectedDay = data.selectedDay;
      this.allDays = data.allDays;
      this.selectedIndex = data.selectedIndex;
    }
  }

  get dayLabel(): string {
    if (!this.selectedDay) return '';
    if (isToday(this.selectedDay.date)) return 'Today';
    if (isTomorrow(this.selectedDay.date)) return 'Tomorrow';
    return formatFullDayName(this.selectedDay.date);
  }

  selectDay(index: number) {
    this.selectedIndex = index;
    this.selectedDay = this.allDays[index];
  }

  goBack() { this.navCtrl.back(); }

  getAsset = getWeatherAsset;
  formatHourTime = formatHour;
  getDayName = formatDayName;
  isDayToday = isToday;
}
