# ASEAN Go Travel mobile app

> 📘 Features, screenshots and the full overview are in the [main README](../README.md).

Flutter frontend for the existing Laravel API: senior-focused trip planning, itineraries, budgets, saved trips, local-currency prices, named restaurants and sights, and printable flight/hotel bookings. Deep teal, ivory and gold are shared across all screens. English/Bahasa Melayu and adjustable text sizes are included. Read [the design and HCI rationale](docs/DESIGN.md).

## Start the backend

```powershell
cd D:\asean-go-travel-app\asean-go-travel-backend\laravel
php artisan migrate
php artisan config:clear
php artisan serve --host=0.0.0.0 --port=8000
```

The main provider is the fictional local sandbox. Gemini keys stay in Laravel; never put provider keys in Flutter. Register a mobile user in the app; administrator accounts use the separate Laravel web portal.

## Run on Android

```powershell
cd D:\asean-go-travel-app\asean-go-travel-mobile
flutter pub get
flutter run
```

The Android emulator default is `http://10.0.2.2:8000/api/v1`. For a real phone on the same local network, replace the example IP with your computer's LAN IP:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
```

The debug Android manifest allows local HTTP development. Release builds should use HTTPS. Internet permission is included and token backups are disabled. An Android device/emulator must be connected to use `flutter run`; no emulator was attached during the initial implementation.

## Browser preview

```powershell
flutter run -d chrome --web-port=5173 --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

Laravel allows the local origins `http://localhost:5173` and `http://127.0.0.1:5173`. Other origins need the backend `FRONTEND_ORIGINS` comma-separated environment setting followed by `php artisan config:clear`. Native mobile apps do not require browser CORS. Web secure storage requires a secure context; localhost is supported.

## Tests and builds

```powershell
flutter analyze
flutter test
flutter build apk --debug
flutter build web --no-web-resources-cdn
```

Tests use fake API responses and in-memory session storage. No external travel requests, API secrets or real payments are used. Rendered UI previews use clearly synthetic data. The app itself connects to Laravel; it has no automatic fake-data fallback.

## Behaviour to know

- Planning can take several minutes; a loading message explains the work and prevents repeated submit taps. After an ambiguous generation timeout, check My trips before generating again.
- Flight and hotel confirmations are separate. A saved plan is not a confirmed booking. Prices and inventory are refreshed by the backend before confirmation.
- A quote expires after five minutes. The traveller must tick the confirmation box before booking. Retry a lost booking response from the same review screen to preserve its idempotency key and details; never generate another key automatically.
- Laravel currently allows five planning/quote/booking/refresh/cancellation requests per minute per user. HTTP 429 displays the wait time.
- Password-recovery and verification links use the backend mail transport. Its default log transport does not deliver email to an inbox.
- Existing itinerary content keeps the language it was generated in. Backend field-validation messages may still be English. Main interface copy and native dialogs are bilingual.
- Tokens use Flutter Secure Storage; startup checks the session with Laravel. Network loss offers a retry instead of silently deleting the token. Logout revokes the server token.
- iOS platform scaffolding is included. Building/signing iOS requires macOS/Xcode and has not been verified on this Windows machine. Device accessibility and senior-user usability testing remain required.
