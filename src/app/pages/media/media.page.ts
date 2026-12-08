import {
  Component, ElementRef, ViewChild, AfterViewInit, OnDestroy,
  HostListener, ChangeDetectorRef, inject,
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { IonIcon, ToastController } from '@ionic/angular/standalone';
import { addIcons } from 'ionicons';
import {
  ellipsisVertical, musicalNotesOutline, cameraOutline, closeOutline,
  playOutline, pauseOutline, refreshOutline,
} from 'ionicons/icons';
import { Camera, CameraResultType, CameraSource } from '@capacitor/camera';

interface MediaItem {
  path: string;
  type: 'image' | 'video' | 'gif';
}

const DEFAULT_MEDIA: MediaItem[] = [
  { path: 'assets/media/media1.jpg', type: 'image' },
  { path: 'assets/media/media2.mp4', type: 'video' },
  { path: 'assets/media/media3.jpg', type: 'image' },
  { path: 'assets/media/media4.gif', type: 'gif' },
];

const AUDIO_PATH = 'assets/media/fatiha.mp3';

@Component({
  selector: 'app-media-page',
  standalone: true,
  imports: [CommonModule, IonIcon],
  template: `
    <div class="media-page">
      <div class="media-header">
        <h2>Media</h2>
        <div class="header-right">
          <span class="counter">{{ currentPage + 1 }}/{{ items.length }}</span>
          <button class="more-btn" (click)="toggleMenu($event)" #moreBtn>
            <ion-icon name="ellipsis-vertical"></ion-icon>
          </button>
        </div>

        @if (menuOpen) {
          <div class="popup-menu" (click)="$event.stopPropagation()">
            <button class="menu-item" (click)="openAudio()">
              <ion-icon name="musical-notes-outline"></ion-icon>
              <span>Play audio</span>
            </button>
            <div class="menu-divider"></div>
            <button class="menu-item" (click)="takePicture()">
              <ion-icon name="camera-outline"></ion-icon>
              <span>Take picture</span>
            </button>
          </div>
        }
      </div>

      <div class="carousel" #carousel (scroll)="onScroll()">
        @for (item of items; track item.path; let i = $index) {
          <div class="carousel-card"
               [style.transform]="getCardTransform(i)"
               [style.opacity]="getCardOpacity(i)">
            @if (item.type === 'video') {
              <div class="video-wrap">
                <video #videoEl
                       [src]="item.path"
                       [muted]="true"
                       playsinline
                       loop
                       class="media-content"
                       (loadeddata)="onVideoLoaded(videoEl, i)">
                </video>
                @if (videoLoaded[i]) {
                  <button class="play-btn" (click)="toggleVideo(videoEl)">
                    {{ videoEl.paused ? '&#9654;' : '&#10074;&#10074;' }}
                  </button>
                } @else {
                  <div class="video-loading"><div class="spinner"></div></div>
                }
              </div>
            } @else {
              <img [src]="item.path" class="media-content" alt="media"/>
            }
            <div class="card-gradient"></div>
          </div>
        }
      </div>

      <div class="indicators">
        @for (item of items; track item.path; let i = $index) {
          <div class="indicator" [class.active]="currentPage === i"
               [style.width.px]="currentPage === i ? 24 : 8"></div>
        }
      </div>
    </div>

    @if (audioOpen) {
      <div class="overlay" (click)="closeAudio()">
        <div class="audio-dialog" (click)="$event.stopPropagation()">
          <button class="close-btn" (click)="closeAudio()">
            <ion-icon name="close-outline"></ion-icon>
          </button>

          <div class="audio-cover">
            <ion-icon name="musical-notes-outline"></ion-icon>
          </div>
          <div class="audio-title">Al-Fatiha</div>
          <div class="audio-subtitle">Recitation</div>

          <div class="progress-row">
            <span class="time-text">{{ formatTime(audioCurrent) }}</span>
            <input type="range" class="progress-bar"
                   min="0" [max]="audioDuration || 0" step="0.1"
                   [value]="audioCurrent"
                   (input)="onSeek($event)"/>
            <span class="time-text">{{ formatTime(audioDuration) }}</span>
          </div>

          <div class="controls-row">
            <button class="ctrl-btn" (click)="restart()" title="Restart">
              <ion-icon name="refresh-outline"></ion-icon>
            </button>
            <button class="ctrl-btn primary" (click)="togglePlay()">
              <ion-icon [name]="audioPlaying ? 'pause-outline' : 'play-outline'"></ion-icon>
            </button>
            <div style="width:48px;"></div>
          </div>

          <audio #audioEl
                 [src]="audioPath"
                 (loadedmetadata)="onAudioMeta()"
                 (timeupdate)="onAudioTime()"
                 (ended)="onAudioEnded()"
                 preload="metadata">
          </audio>
        </div>
      </div>
    }
  `,
  styles: [`
    :host { display: flex; flex-direction: column; height: 100%; background: var(--app-background); }

    .media-page {
      display: flex; flex-direction: column; height: 100%;
      padding-top: env(safe-area-inset-top, 16px);
    }
    .media-header {
      position: relative;
      display: flex; align-items: center; justify-content: space-between;
      padding: 16px 24px;
      h2 { font-size: 28px; font-weight: 600; color: var(--app-white); margin: 0; }
      .counter { font-size: 14px; color: var(--app-white-50); }
      .header-right { display: flex; align-items: center; gap: 12px; }
    }
    .more-btn {
      width: 36px; height: 36px; border-radius: 50%; border: none; cursor: pointer;
      background: rgba(255,255,255,0.08);
      display: flex; align-items: center; justify-content: center;
      ion-icon { font-size: 20px; color: var(--app-white); }
    }
    .popup-menu {
      position: absolute; top: 56px; right: 24px; min-width: 180px;
      background: rgba(28, 32, 56, 0.98);
      border: 1px solid rgba(255,255,255,0.08);
      border-radius: 12px; box-shadow: 0 8px 24px rgba(0,0,0,0.4);
      padding: 6px; z-index: 50;
    }
    .menu-item {
      display: flex; align-items: center; gap: 12px; width: 100%;
      padding: 10px 12px; border-radius: 8px; border: none;
      background: transparent; cursor: pointer; color: var(--app-white);
      font-size: 14px; -webkit-tap-highlight-color: transparent;
      ion-icon { font-size: 18px; color: var(--app-primary-cyan); }
    }
    .menu-item:hover, .menu-item:active { background: rgba(255,255,255,0.06); }
    .menu-divider { height: 1px; background: rgba(255,255,255,0.06); margin: 2px 0; }

    .carousel {
      flex: 1; overflow-y: auto; scroll-snap-type: y mandatory;
      scrollbar-width: none; padding: 0 20px;
      &::-webkit-scrollbar { display: none; }
    }
    .carousel-card {
      scroll-snap-align: center;
      height: 75vh; margin: 8px 0; border-radius: 24px; overflow: hidden;
      position: relative; transition: transform 0.25s ease, opacity 0.25s ease;
      box-shadow: 0 8px 20px rgba(0, 0, 0, 0.4);
    }
    .media-content { width: 100%; height: 100%; object-fit: cover; }
    .card-gradient {
      position: absolute; left: 0; right: 0; bottom: 0; height: 160px;
      background: linear-gradient(to bottom, transparent, rgba(0, 0, 0, 0.7));
      pointer-events: none;
    }
    .video-wrap { width: 100%; height: 100%; position: relative; background: var(--app-card); }
    .play-btn {
      position: absolute; top: 16px; right: 16px; width: 40px; height: 40px;
      border-radius: 50%; border: none; background: rgba(0, 0, 0, 0.5);
      color: var(--app-white); font-size: 16px; cursor: pointer;
      display: flex; align-items: center; justify-content: center; z-index: 2;
    }
    .video-loading {
      position: absolute; inset: 0; display: flex; align-items: center; justify-content: center;
    }
    .spinner {
      width: 32px; height: 32px; border: 3px solid var(--app-primary-cyan);
      border-top-color: transparent; border-radius: 50%;
      animation: spin 0.8s linear infinite;
    }
    @keyframes spin { to { transform: rotate(360deg); } }

    .indicators { display: flex; justify-content: center; gap: 8px; padding: 8px 0 30px; }
    .indicator {
      height: 8px; width: 8px; border-radius: 4px;
      background: var(--app-white-30); transition: all 0.25s ease;
      &.active { background: var(--app-primary-cyan); }
    }

    .overlay {
      position: fixed; inset: 0; z-index: 100;
      background: rgba(0,0,0,0.7); backdrop-filter: blur(6px);
      display: flex; align-items: center; justify-content: center;
      padding: 24px;
    }
    .audio-dialog {
      position: relative;
      width: 100%; max-width: 360px;
      background: linear-gradient(160deg, #1c2038 0%, #14182a 100%);
      border: 1px solid rgba(255,255,255,0.06);
      border-radius: 24px; padding: 24px 22px;
      box-shadow: 0 20px 50px rgba(0,0,0,0.5);
      text-align: center;
    }
    .close-btn {
      position: absolute; top: 12px; right: 12px;
      width: 36px; height: 36px; border-radius: 50%; border: none;
      background: rgba(255,255,255,0.08); cursor: pointer;
      display: flex; align-items: center; justify-content: center;
      ion-icon { font-size: 20px; color: var(--app-white-70); }
    }
    .audio-cover {
      width: 120px; height: 120px; border-radius: 28px; margin: 8px auto 18px;
      background: linear-gradient(135deg, var(--app-primary-cyan), var(--app-primary-blue));
      display: flex; align-items: center; justify-content: center;
      box-shadow: 0 12px 30px rgba(0, 180, 216, 0.35);
      ion-icon { font-size: 56px; color: var(--app-white); }
    }
    .audio-title { font-size: 20px; font-weight: 700; color: var(--app-white); }
    .audio-subtitle { font-size: 13px; color: var(--app-white-50); margin-top: 4px; margin-bottom: 22px; }

    .progress-row {
      display: flex; align-items: center; gap: 10px; margin-bottom: 18px;
      .time-text { font-size: 11px; color: var(--app-white-50); min-width: 36px; }
    }
    .progress-bar {
      flex: 1; -webkit-appearance: none; appearance: none;
      height: 4px; border-radius: 2px;
      background: rgba(255,255,255,0.12); cursor: pointer;
    }
    .progress-bar::-webkit-slider-thumb {
      -webkit-appearance: none; appearance: none;
      width: 14px; height: 14px; border-radius: 50%;
      background: var(--app-primary-cyan); border: none; cursor: pointer;
    }
    .progress-bar::-moz-range-thumb {
      width: 14px; height: 14px; border-radius: 50%;
      background: var(--app-primary-cyan); border: none; cursor: pointer;
    }

    .controls-row {
      display: flex; align-items: center; justify-content: center; gap: 18px;
    }
    .ctrl-btn {
      width: 48px; height: 48px; border-radius: 50%; border: none; cursor: pointer;
      background: rgba(255,255,255,0.08);
      display: flex; align-items: center; justify-content: center;
      ion-icon { font-size: 22px; color: var(--app-white); }
    }
    .ctrl-btn.primary {
      width: 64px; height: 64px;
      background: linear-gradient(135deg, var(--app-primary-cyan), var(--app-primary-blue));
      box-shadow: 0 6px 16px rgba(0, 180, 216, 0.4);
      ion-icon { font-size: 28px; }
    }
  `],
})
export class MediaPage implements AfterViewInit, OnDestroy {
  @ViewChild('carousel') carouselRef!: ElementRef<HTMLDivElement>;
  @ViewChild('audioEl') audioRef?: ElementRef<HTMLAudioElement>;
  @ViewChild('moreBtn') moreBtnRef?: ElementRef<HTMLButtonElement>;

  private cdr = inject(ChangeDetectorRef);
  private toastCtrl = inject(ToastController);

  items: MediaItem[] = [...DEFAULT_MEDIA];
  currentPage = 0;
  videoLoaded: boolean[] = new Array(DEFAULT_MEDIA.length).fill(false);

  menuOpen = false;
  audioOpen = false;
  audioPath = AUDIO_PATH;
  audioPlaying = false;
  audioCurrent = 0;
  audioDuration = 0;

  constructor() {
    addIcons({
      ellipsisVertical, musicalNotesOutline, cameraOutline, closeOutline,
      playOutline, pauseOutline, refreshOutline,
    });
  }

  ngAfterViewInit() {}
  ngOnDestroy() {}

  // Close popup when clicking outside header area
  @HostListener('document:click', ['$event'])
  onDocumentClick(event: MouseEvent) {
    if (!this.menuOpen) return;
    const btn = this.moreBtnRef?.nativeElement;
    if (btn && btn.contains(event.target as Node)) return;
    this.menuOpen = false;
  }

  toggleMenu(event: Event) {
    event.stopPropagation();
    this.menuOpen = !this.menuOpen;
  }

  // Audio
  openAudio() {
    this.menuOpen = false;
    this.audioOpen = true;
    this.audioCurrent = 0;
    this.audioPlaying = false;
    setTimeout(() => {
      const a = this.audioRef?.nativeElement;
      if (!a) return;
      a.currentTime = 0;
      a.play().then(() => { this.audioPlaying = true; this.cdr.detectChanges(); }).catch(() => {});
    }, 50);
  }
  closeAudio() {
    const a = this.audioRef?.nativeElement;
    if (a) { a.pause(); a.currentTime = 0; }
    this.audioOpen = false;
    this.audioPlaying = false;
  }
  togglePlay() {
    const a = this.audioRef?.nativeElement;
    if (!a) return;
    if (a.paused) { a.play().then(() => this.audioPlaying = true).catch(() => {}); }
    else { a.pause(); this.audioPlaying = false; }
  }
  restart() {
    const a = this.audioRef?.nativeElement;
    if (!a) return;
    a.currentTime = 0;
    a.play().then(() => this.audioPlaying = true).catch(() => {});
  }
  onSeek(event: Event) {
    const a = this.audioRef?.nativeElement;
    if (!a) return;
    a.currentTime = Number((event.target as HTMLInputElement).value);
    this.audioCurrent = a.currentTime;
  }
  onAudioMeta() {
    const a = this.audioRef?.nativeElement;
    if (!a) return;
    this.audioDuration = isFinite(a.duration) ? a.duration : 0;
  }
  onAudioTime() {
    const a = this.audioRef?.nativeElement;
    if (!a) return;
    this.audioCurrent = a.currentTime;
  }
  onAudioEnded() { this.audioPlaying = false; this.audioCurrent = 0; }
  formatTime(secs: number): string {
    if (!isFinite(secs) || secs < 0) secs = 0;
    const m = Math.floor(secs / 60);
    const s = Math.floor(secs % 60);
    return `${m}:${s.toString().padStart(2, '0')}`;
  }

  // Camera
  async takePicture() {
    this.menuOpen = false;
    try {
      const photo = await this.capturePhoto();
      const dataUrl = photo?.dataUrl;
      if (!dataUrl) return;
      this.items = [{ path: dataUrl, type: 'image' }, ...this.items];
      this.videoLoaded = [false, ...this.videoLoaded];
      this.currentPage = 0;
      setTimeout(() => {
        this.carouselRef?.nativeElement?.scrollTo({ top: 0, behavior: 'smooth' });
      }, 50);
    } catch (e: any) {
      const message = e?.message || String(e);
      if (/cancel/i.test(message)) return;
      const toast = await this.toastCtrl.create({
        message: `Camera error: ${message}`,
        duration: 2500, color: 'danger', position: 'bottom',
      });
      await toast.present();
    }
  }

  private async capturePhoto() {
    try {
      return await Camera.getPhoto({
        quality: 90,
        resultType: CameraResultType.DataUrl,
        source: CameraSource.Camera,
        allowEditing: false,
        saveToGallery: false,
      });
    } catch (e: any) {
      // Simulator has no camera: fall back to photo library so the flow works there too.
      const message: string = e?.message || String(e);
      if (/not available|simulator|no camera/i.test(message)) {
        return await Camera.getPhoto({
          quality: 90,
          resultType: CameraResultType.DataUrl,
          source: CameraSource.Photos,
          allowEditing: false,
        });
      }
      throw e;
    }
  }

  // Carousel logic (unchanged from gallery)
  onScroll() {
    const el = this.carouselRef?.nativeElement;
    if (!el) return;
    const cardHeight = el.scrollHeight / this.items.length;
    this.currentPage = Math.round(el.scrollTop / cardHeight);
  }
  getCardTransform(index: number): string {
    const diff = Math.abs(index - this.currentPage);
    const scale = Math.max(0.8, 1 - diff * 0.12);
    return `scale(${scale})`;
  }
  getCardOpacity(index: number): number {
    const diff = Math.abs(index - this.currentPage);
    return Math.max(0.4, 1 - diff * 0.4);
  }
  onVideoLoaded(video: HTMLVideoElement, index: number) {
    this.videoLoaded[index] = true;
    if (index === this.currentPage) video.play().catch(() => {});
  }
  toggleVideo(video: HTMLVideoElement) {
    if (video.paused) video.play().catch(() => {});
    else video.pause();
  }
}
