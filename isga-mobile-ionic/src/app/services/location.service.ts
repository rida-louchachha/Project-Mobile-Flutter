import { Injectable } from '@angular/core';

@Injectable({ providedIn: 'root' })
export class LocationService {

  async getLocation(): Promise<string> {
    try {
      if (!navigator.geolocation) return 'Casablanca';

      const position = await new Promise<GeolocationPosition>((resolve, reject) => {
        navigator.geolocation.getCurrentPosition(resolve, reject, {
          enableHighAccuracy: false,
          timeout: 8000,
          maximumAge: 300000,
        });
      });

      return `${position.coords.latitude},${position.coords.longitude}`;
    } catch {
      return 'Casablanca';
    }
  }
}
