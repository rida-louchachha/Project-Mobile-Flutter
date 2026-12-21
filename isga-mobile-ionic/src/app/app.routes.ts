import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: 'tabs',
    loadComponent: () => import('./pages/tabs/tabs.page').then(m => m.TabsPage),
  },
  {
    path: 'forecast-detail',
    loadComponent: () => import('./pages/forecast-detail/forecast-detail.page').then(m => m.ForecastDetailPage),
  },
  {
    path: 'student-detail/:id',
    loadComponent: () => import('./pages/student-detail/student-detail.page').then(m => m.StudentDetailPage),
  },
  {
    path: 'student-form',
    loadComponent: () => import('./pages/student-form/student-form.page').then(m => m.StudentFormPage),
  },
  {
    path: 'calculator',
    loadComponent: () => import('./pages/calculator/calculator.page').then(m => m.CalculatorPage),
  },
  {
    path: '',
    redirectTo: 'tabs',
    pathMatch: 'full',
  },
];
