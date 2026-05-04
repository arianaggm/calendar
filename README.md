# Aesthetic Cal 🎨

Calendario con temas completamente personalizables + sincronización con Google Calendar.

## Stack
- Flutter (web + mobile)
- Google Fonts
- Google Calendar API v3
- Provider para state management

## Setup semana 1 (datos mock)

```bash
# 1. Crear proyecto Flutter
flutter create aesthetic_cal
cd aesthetic_cal

# 2. Reemplazar lib/ con los archivos de este proyecto

# 3. Instalar dependencias
flutter pub get

# 4. Correr en web
flutter run -d chrome

# 5. Correr en móvil
flutter run
```

## Estructura del proyecto
```
lib/
├── main.dart                  # Entry point
├── models/
│   └── cal_event.dart         # Modelo de evento + mock data
├── theme/
│   ├── month_theme.dart       # Modelo de tema + paletas preset
│   └── theme_provider.dart    # State management de temas
├── screens/
│   └── calendar_screen.dart   # Pantalla principal
└── widgets/
    ├── month_view.dart         # Vista mensual
    ├── week_view.dart          # Vista semanal
    └── theme_editor.dart       # Bottom sheet para editar tema
```

## Semana 2 — Google Calendar sync

1. Crear proyecto en [Google Cloud Console](https://console.cloud.google.com)
2. Habilitar **Google Calendar API**
3. Crear credenciales OAuth 2.0 (tipo: Web + Android/iOS)
4. Agregar `client_id` en la app
5. Implementar `CalendarService` usando el package `googleapis`

### Scopes necesarios
```dart
const scopes = [
  'https://www.googleapis.com/auth/calendar.readonly',
  'https://www.googleapis.com/auth/calendar.events',
];
```

## Paletas incluidas
- **Amethyst** — Linen / Dolphin / Amethyst · Playfair Display
- **Matcha Strawberry** — Verde sage / Rosa · Lato  
- **Vanilla** — Crema / Café · Cormorant Garamond

## Roadmap
- [x] Semana 1: Vista mensual + semanal, theme engine, mock data
- [ ] Semana 2: Google Calendar OAuth + leer/crear eventos
- [ ] Semana 3: Color picker hex, font picker completo, paletas por mes
- [ ] Semana 4: Export a imagen, animaciones, polish final
