import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { IonContent, IonIcon } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import {
  schoolOutline, calendarOutline, ribbonOutline, checkmarkCircleOutline,
  notificationsOutline, moonOutline, languageOutline, textOutline,
  helpCircleOutline, chatbubbleOutline, shieldOutline, informationCircleOutline,
} from 'ionicons/icons';

interface Tile {
  icon: string;
  color: string;
  value: string;
  label: string;
}

@Component({
  selector: 'app-profile-page',
  standalone: true,
  imports: [CommonModule, IonContent, IonIcon],
  template: `
    <ion-content>
      <div class="profile-content">
        <div class="profile-header">
          <h2>Profile</h2>
        </div>

        <div class="avatar">
          <span>RL</span>
        </div>
        <div class="name">Rida Louchachha</div>
        <div class="email">rida.louchachha&#64;isga.ma</div>

        <div class="tile-grid">
          @for (tile of infoTiles; track tile.label) {
            <div class="tile">
              <div class="tile-icon" [style.background]="tile.color + '1f'">
                <ion-icon [name]="tile.icon" [style.color]="tile.color"></ion-icon>
              </div>
              <div class="tile-value">{{ tile.value }}</div>
              <div class="tile-label">{{ tile.label }}</div>
            </div>
          }
        </div>

        <div class="section-label">Settings</div>
        <div class="tile-grid">
          @for (tile of settingsTiles; track tile.label) {
            <div class="tile">
              <div class="tile-icon" [style.background]="tile.color + '1f'">
                <ion-icon [name]="tile.icon" [style.color]="tile.color"></ion-icon>
              </div>
              <div class="tile-value">{{ tile.value }}</div>
              <div class="tile-label">{{ tile.label }}</div>
            </div>
          }
        </div>

        <div class="section-label">Support</div>
        <div class="tile-grid">
          @for (tile of supportTiles; track tile.label) {
            <div class="tile">
              <div class="tile-icon" [style.background]="tile.color + '1f'">
                <ion-icon [name]="tile.icon" [style.color]="tile.color"></ion-icon>
              </div>
              <div class="tile-value">{{ tile.value }}</div>
              <div class="tile-label">{{ tile.label }}</div>
            </div>
          }
        </div>
        <div style="height: 32px;"></div>
      </div>
    </ion-content>
  `,
  styles: [`
    :host { display: flex; flex-direction: column; height: 100%; }

    .profile-content { padding-top: env(safe-area-inset-top, 16px); }
    .profile-header {
      padding: 8px 20px;
      h2 { font-size: 28px; font-weight: 600; color: var(--app-white); margin: 0; }
    }

    .avatar {
      width: 70px; height: 70px; border-radius: 22px;
      background: linear-gradient(135deg, var(--app-primary), var(--app-primary-deep));
      display: flex; align-items: center; justify-content: center;
      margin: 8px auto 0;
      span { font-size: 26px; font-weight: 700; color: var(--app-white); }
    }
    .name {
      text-align: center; font-size: 20px; font-weight: 600; color: var(--app-white); margin-top: 12px;
    }
    .email {
      text-align: center; font-size: 13px; color: var(--app-white-50); margin-top: 4px;
    }

    .section-label {
      padding: 16px 20px 10px; font-size: 13px; font-weight: 600;
      color: var(--app-white-50); letter-spacing: 0.5px;
    }

    .tile-grid {
      display: grid; grid-template-columns: 1fr 1fr; gap: 12px; padding: 0 20px;
      margin-top: 16px;
    }
    .tile {
      padding: 14px; border-radius: 18px;
      background: rgba(28, 32, 56, 0.6);
      border: 1px solid rgba(255, 255, 255, 0.05);
      display: flex; flex-direction: column;
    }
    .tile-icon {
      width: 38px; height: 38px; border-radius: 12px;
      display: flex; align-items: center; justify-content: center;
      ion-icon { font-size: 20px; }
    }
    .tile-value {
      font-size: 18px; font-weight: 700; color: var(--app-white); margin-top: 12px;
    }
    .tile-label {
      font-size: 12px; color: var(--app-white-50); margin-top: 2px;
    }
  `],
})
export class ProfilePage {
  constructor() {
    addIcons({
      schoolOutline, calendarOutline, ribbonOutline, checkmarkCircleOutline,
      notificationsOutline, moonOutline, languageOutline, textOutline,
      helpCircleOutline, chatbubbleOutline, shieldOutline, informationCircleOutline,
    });
  }

  infoTiles: Tile[] = [
    { icon: 'school-outline', color: '#4CAF50', value: 'Informatique', label: 'Program' },
    { icon: 'calendar-outline', color: '#FFA726', value: '3rd Year', label: 'Level' },
    { icon: 'ribbon-outline', color: 'var(--app-primary)', value: 'CNE0123', label: 'CNE' },
    { icon: 'checkmark-circle-outline', color: '#4CAF50', value: 'INSCRIT', label: 'Status' },
  ];

  settingsTiles: Tile[] = [
    { icon: 'notifications-outline', color: '#EF5350', value: 'Enabled', label: 'Notifications' },
    { icon: 'moon-outline', color: '#7C4DFF', value: 'On', label: 'Dark Mode' },
    { icon: 'language-outline', color: '#29B6F6', value: 'French', label: 'Language' },
    { icon: 'text-outline', color: '#FFA726', value: 'Medium', label: 'Font Size' },
  ];

  supportTiles: Tile[] = [
    { icon: 'help-circle-outline', color: '#26A69A', value: 'FAQ', label: 'Help Center' },
    { icon: 'chatbubble-outline', color: '#42A5F5', value: 'Email', label: 'Contact Us' },
    { icon: 'shield-outline', color: '#AB47BC', value: 'Read', label: 'Privacy' },
    { icon: 'information-circle-outline', color: '#78909C', value: '1.0.0', label: 'App Version' },
  ];
}
