# ASEAN Go Travel

Senior-focused FYP travel application: Laravel supplies the admin web portal and API, and Flutter supplies the user app. Travel inventory and bookings use the fictional local sandbox. Gemini is a separate external AI service.

- [Backend setup and API](asean-go-travel-backend/laravel/README.md)
- [Flutter setup and device connection](asean-go-travel-mobile/README.md)
- [Mobile design and HCI rationale](asean-go-travel-mobile/docs/DESIGN.md)
- [Local sandbox behaviour](asean-go-travel-backend/laravel/docs/LOCAL-SANDBOX.md)

Start Laravel from `asean-go-travel-backend/laravel` with `php artisan serve --host=0.0.0.0 --port=8000`. In a second terminal, run `flutter run` from `asean-go-travel-mobile` with an Android emulator attached. For a browser preview use `flutter run -d chrome --web-port=5173` instead; if a preview server is already on port 5173, stop that server first or open the existing preview.

The Android emulator uses `10.0.2.2:8000`; a physical phone needs your computer's LAN IP passed as `--dart-define=API_BASE_URL=http://YOUR_LAN_IP:8000/api/v1`. The mobile user login is separate from the Laravel administrator login. Register a mobile account in the app.

No production travel bookings or real payments occur. Check Gemini availability separately: an explicit provider error is retryable, while a lost connection may require checking trip/booking history before retrying. Senior-user usability evaluation and testing on actual phones remain part of the FYP evaluation stage.
