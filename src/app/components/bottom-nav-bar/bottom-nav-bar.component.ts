import { Component, Input, Output, EventEmitter } from '@angular/core';
import { CommonModule } from '@angular/common';
import { IonIcon } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import {
  cloudOutline, cloud,
  imagesOutline, images,
  schoolOutline, school,
  personOutline, person,
} from 'ionicons/icons';

@Component({
  selector: 'app-bottom-nav-bar',
  standalone: true,
  imports: [CommonModule, IonIcon],
  template: `
    <div class="wave-nav">
      <svg class="wave-bg" viewBox="0 0 400 92" preserveAspectRatio="none" xmlns="http://www.w3.org/2000/svg">
        <path d="M0,32 L148,32 Q165,32 172,18 Q180,2 200,0 Q220,2 228,18 Q235,32 252,32 L400,32 L400,92 L0,92 Z"
              fill="var(--app-nav-bar)"/>
        <path d="M0,32 L148,32 Q165,32 172,18 Q180,2 200,0 Q220,2 228,18 Q235,32 252,32 L400,32"
              fill="none" stroke="rgba(0,212,255,0.15)" stroke-width="0.5"/>
      </svg>

      <button class="center-button" (click)="tabChange.emit(2)" [class.active]="currentIndex === 2">
        <span>ISGA</span>
      </button>

      <div class="nav-items">
        <button class="nav-item" [class.active]="currentIndex === 0" (click)="tabChange.emit(0)">
          <ion-icon [name]="currentIndex === 0 ? 'cloud' : 'cloud-outline'"></ion-icon>
          <span>Weather</span>
        </button>
        <button class="nav-item" [class.active]="currentIndex === 1" (click)="tabChange.emit(1)">
          <ion-icon [name]="currentIndex === 1 ? 'images' : 'images-outline'"></ion-icon>
          <span>Media</span>
        </button>
        <div class="nav-spacer"></div>
        <button class="nav-item" [class.active]="currentIndex === 3" (click)="tabChange.emit(3)">
          <ion-icon [name]="currentIndex === 3 ? 'school' : 'school-outline'"></ion-icon>
          <span>Students</span>
        </button>
        <button class="nav-item" [class.active]="currentIndex === 4" (click)="tabChange.emit(4)">
          <ion-icon [name]="currentIndex === 4 ? 'person' : 'person-outline'"></ion-icon>
          <span>Profile</span>
        </button>
      </div>
    </div>
  `,
  styles: [`
    :host { display: block; }

    .wave-nav {
      position: relative;
      height: 90px;
      flex-shrink: 0;
    }

    .wave-bg {
      position: absolute;
      inset: 0;
      width: 100%;
      height: 100%;
    }

    .center-button {
      position: absolute;
      top: -22px;
      left: 50%;
      transform: translateX(-50%);
      width: 64px;
      height: 64px;
      border-radius: 50%;
      border: none;
      background: linear-gradient(135deg, var(--app-primary-cyan), var(--app-primary-blue));
      display: flex;
      align-items: center;
      justify-content: center;
      box-shadow: 0 4px 16px rgba(0, 212, 255, 0.4);
      z-index: 10;
      cursor: pointer;
      -webkit-tap-highlight-color: transparent;

      span {
        font-size: 13px;
        font-weight: 800;
        color: var(--app-white);
        letter-spacing: 1.2px;
        text-shadow: 0 1px 4px rgba(0, 0, 0, 0.3);
      }
    }

    .nav-items {
      position: absolute;
      bottom: 0;
      left: 0;
      right: 0;
      height: 60px;
      display: flex;
      align-items: center;
      padding-bottom: env(safe-area-inset-bottom, 0px);
    }

    .nav-spacer {
      flex: 1;
    }

    .nav-item {
      flex: 1;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      gap: 4px;
      background: none;
      border: none;
      cursor: pointer;
      -webkit-tap-highlight-color: transparent;
      padding: 0;

      ion-icon {
        font-size: 24px;
        color: var(--app-white-50);
      }

      span {
        font-size: 10px;
        font-weight: 400;
        color: var(--app-white-50);
      }

      &.active {
        ion-icon { color: var(--app-primary-cyan); }
        span {
          color: var(--app-primary-cyan);
          font-weight: 600;
        }
      }
    }
  `],
})
export class BottomNavBarComponent {
  @Input() currentIndex = 2;
  @Output() tabChange = new EventEmitter<number>();

  constructor() {
    addIcons({ cloudOutline, cloud, imagesOutline, images, schoolOutline, school, personOutline, person });
  }
}
