import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { BottomNavBarComponent } from '../../components/bottom-nav-bar/bottom-nav-bar.component';
import { WeatherPage } from '../weather/weather.page';
import { MediaPage } from '../media/media.page';
import { HomePage } from '../../home/home.page';
import { StudentsPage } from '../students/students.page';
import { ProfilePage } from '../profile/profile.page';

@Component({
  selector: 'app-tabs',
  standalone: true,
  imports: [
    CommonModule,
    BottomNavBarComponent,
    WeatherPage,
    MediaPage,
    HomePage,
    StudentsPage,
    ProfilePage,
  ],
  template: `
    <div class="tabs-shell">
      <div class="tab-content">
        <app-weather-page [hidden]="currentTab !== 0"></app-weather-page>
        <app-media-page [hidden]="currentTab !== 1"></app-media-page>
        <app-home-page [hidden]="currentTab !== 2"></app-home-page>
        <app-students-page [hidden]="currentTab !== 3"></app-students-page>
        <app-profile-page [hidden]="currentTab !== 4"></app-profile-page>
      </div>
      <app-bottom-nav-bar
        [currentIndex]="currentTab"
        (tabChange)="currentTab = $event">
      </app-bottom-nav-bar>
    </div>
  `,
  styles: [`
    :host {
      display: flex;
      flex-direction: column;
      height: 100%;
    }
    .tabs-shell {
      display: flex;
      flex-direction: column;
      height: 100%;
      background: var(--app-background);
    }
    .tab-content {
      flex: 1;
      position: relative;
      overflow: hidden;
    }
    .tab-content > * {
      position: absolute;
      inset: 0;
    }
  `],
})
export class TabsPage {
  currentTab = 2;
}
