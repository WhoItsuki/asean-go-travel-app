<div align="center">

<img src="asean-go-travel-mobile/assets/scenes/hero.jpg" alt="Illustration of a plane flying between tropical islands" width="100%">

# ✈️ ASEAN Go Travel

**A calm, senior-friendly travel planner for Southeast Asia.**
Plan a trip, see the whole cost in ringgit *and* local money, follow a day-by-day itinerary with named places to eat and visit, then book and print your flight and hotel.

[![Flutter](https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Laravel](https://img.shields.io/badge/Laravel-12-FF2D20?logo=laravel&logoColor=white)](https://laravel.com)
[![PHP](https://img.shields.io/badge/PHP-8.2%2B-777BB4?logo=php&logoColor=white)](https://www.php.net)
[![MySQL](https://img.shields.io/badge/MySQL-8-4479A1?logo=mysql&logoColor=white)](https://www.mysql.com)
[![Gemini](https://img.shields.io/badge/AI-Google%20Gemini-8E75B2?logo=googlegemini&logoColor=white)](https://ai.google.dev)

[![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-14574F)](#-getting-started)
[![Languages](https://img.shields.io/badge/languages-English%20%7C%20Bahasa%20Melayu-E3BE69)](#-designed-for-senior-travellers)
[![Text size](https://img.shields.io/badge/text%20size-up%20to%20200%25-183A36)](#-designed-for-senior-travellers)
[![App tests](https://img.shields.io/badge/app%20tests-66%20passing-2E7D32?logo=flutter)](#-testing)
[![API tests](https://img.shields.io/badge/API%20tests-91%20passing-2E7D32?logo=laravel)](#-testing)
[![Last commit](https://img.shields.io/github/last-commit/WhoItsuki/asean-go-travel-app?color=14574F)](https://github.com/WhoItsuki/asean-go-travel-app/commits/main)

[Features](#-features) · [Screenshots](#-screenshots) · [Tech stack](#-tech-stack) · [Getting started](#-getting-started) · [Project structure](#-project-structure) · [Testing](#-testing)

</div>

---

## 📖 About

ASEAN Go Travel is a Final Year Project (CSP600) travel application built for **older travellers** who want a trip that is simple to plan and gentle to follow. Most booking apps are dense and fast; this one uses large text, clear steps, plain language and a relaxed pace with rest breaks built into every day.

The system has two parts:

| Part | What it does |
|---|---|
| 📱 **Mobile app** (`asean-go-travel-mobile`, Flutter) | What travellers use: sign in, plan a trip, review costs, follow the itinerary, book and print. |
| 🖥️ **Backend** (`asean-go-travel-backend`, Laravel) | REST API for the app plus an admin web portal for inventory, bookings and provider settings. Talks to Gemini, Open-Meteo and the exchange-rate service. |

### 🌏 Destinations

| 🇲🇾 Malaysia | 🇹🇭 Thailand | 🇸🇬 Singapore | 🇮🇩 Indonesia |
|---|---|---|---|
| Kuala Lumpur · Penang | Bangkok · Chiang Mai | Singapore | Bali · Jakarta |

<p align="center">
  <img src="asean-go-travel-mobile/assets/cities/kul.jpg" width="13%" alt="Kuala Lumpur">
  <img src="asean-go-travel-mobile/assets/cities/pen.jpg" width="13%" alt="Penang">
  <img src="asean-go-travel-mobile/assets/cities/bkk.jpg" width="13%" alt="Bangkok">
  <img src="asean-go-travel-mobile/assets/cities/cnx.jpg" width="13%" alt="Chiang Mai">
  <img src="asean-go-travel-mobile/assets/cities/sin.jpg" width="13%" alt="Singapore">
  <img src="asean-go-travel-mobile/assets/cities/dps.jpg" width="13%" alt="Bali">
  <img src="asean-go-travel-mobile/assets/cities/jkt.jpg" width="13%" alt="Jakarta">
</p>

---

## ✨ Features

### 🗺️ Trip planning
- Pick where you fly from, where you're going, your dates (2–14 days) and a total budget. The plan always stays **below your budget**.
- Optional preferences: flight time of day, direct flights, hotel level, hotel needs (lift, ground floor, near hospital, quiet), pace and interests (local food, culture, nature, shopping, places of worship).
- Tap a city in **Popular destinations** on the home screen to start planning there straight away.
- Change to a different flight or hotel later; options that would break your budget are clearly marked.

### 🤖 AI itinerary with real places
- **Google Gemini** chooses the best flight + hotel pair and writes a day-by-day itinerary, using tool calling so it only picks from options the server has checked.
- Itineraries name **real restaurants** with a dish to try, for example *"Dinner at **Nasi Padang Pagi Sore** — try the beef rendang"*, and **real sights** like *Istiqlal Mosque*, *The Grand Palace* or *Gardens by the Bay*.
- If the AI is busy or not configured, a clearly labelled template plan is made instead, so the traveller is never left with an error.
- Restaurant, hotel, place and airline names are shown in **bold**, and times, prices and temperatures are highlighted.

### 💱 Local currency
- Every price is shown in **RM** with the **destination's money** underneath, e.g. `RM 1,265.00` → `≈ Rp 5,568,011`.
- A **Money in [city]** card shows the exchange rate, the rate date and your home currency.
- Rates come from the free Frankfurter (ECB) service, cached for 12 hours, with built-in estimates if it can't be reached. Bookings are always charged in RM.

### 🌦️ Weather & preparation
- A 15-day forecast from **Open-Meteo**, with big badges for the **hottest day (°C)** and **chance of rain (%)**.
- Practical tips for heat and rain, with the key advice in bold.

### 🍜 Where to eat
- Four well-known places per city with cuisine, area, price level and a signature dish.
- A reminder to check halal status, branches and opening hours before going.

### 🎫 Booking & printing
- Two clear steps: traveller details, then a refreshed price to review and confirm.
- Prices are re-checked before booking, quotes expire after five minutes, and retries never double-book.
- Booking references look like `AGT-XXXXXXXX`. **Print or save a PDF** of any flight or hotel booking.
- Cancel a booking or a plan separately, with confirmation dialogs.

### 👤 Account
- Register, sign in, password reset, email verification, change email or password.
- Secure token storage on the device, with sign-out revoking the server token.

---

## 📸 Screenshots

<table>
  <tr>
    <td align="center"><img src="asean-go-travel-mobile/docs/screenshots/readme/sign-in.png" width="220" alt="Sign-in screen"><br><sub><b>Sign in</b></sub></td>
    <td align="center"><img src="asean-go-travel-mobile/docs/screenshots/readme/home.png" width="220" alt="Home screen"><br><sub><b>Home</b></sub></td>
    <td align="center"><img src="asean-go-travel-mobile/docs/screenshots/readme/popular.png" width="220" alt="Popular destinations"><br><sub><b>Popular destinations</b></sub></td>
    <td align="center"><img src="asean-go-travel-mobile/docs/screenshots/readme/planner.png" width="220" alt="Trip planner"><br><sub><b>Plan a trip</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="asean-go-travel-mobile/docs/screenshots/readme/trip-overview.png" width="220" alt="Trip overview with total in RM and rupiah"><br><sub><b>Trip total in RM + local money</b></sub></td>
    <td align="center"><img src="asean-go-travel-mobile/docs/screenshots/readme/local-currency.png" width="220" alt="Money in Jakarta card"><br><sub><b>Money in Jakarta</b></sub></td>
    <td align="center"><img src="asean-go-travel-mobile/docs/screenshots/readme/where-to-eat.png" width="220" alt="Where to eat list"><br><sub><b>Where to eat</b></sub></td>
    <td align="center"><img src="asean-go-travel-mobile/docs/screenshots/readme/weather.png" width="220" alt="Weather badges"><br><sub><b>Weather & preparation</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="asean-go-travel-mobile/docs/screenshots/readme/itinerary.png" width="220" alt="Daily itinerary with bold names"><br><sub><b>Daily itinerary</b></sub></td>
    <td align="center"><img src="asean-go-travel-mobile/docs/screenshots/readme/booking-review.png" width="220" alt="Booking review"><br><sub><b>Review your booking</b></sub></td>
    <td align="center" colspan="2">
      <img src="asean-go-travel-mobile/assets/scenes/flight.jpg" width="200" alt="Airport illustration">
      <img src="asean-go-travel-mobile/assets/scenes/hotel.jpg" width="200" alt="Hotel illustration"><br>
      <img src="asean-go-travel-mobile/assets/scenes/food.jpg" width="200" alt="Food illustration">
      <img src="asean-go-travel-mobile/assets/scenes/journey.jpg" width="200" alt="Journey illustration"><br>
      <sub><b>Original illustrations used across the app</b></sub>
    </td>
  </tr>
</table>

> Screenshots use sample data. All pictures are original illustrations drawn with Python scripts in [`tool/`](asean-go-travel-mobile/tool), not stock photos.

---

## 🧓 Designed for senior travellers

| | |
|---|---|
| 🔠 **Large, adjustable text** | 18–19 px body text, and an in-app text size of 100%, 125%, 150% or 200% on top of the phone setting. Layouts wrap instead of cutting text off. |
| 🎯 **Big touch targets** | Main buttons are at least 58 px tall, with icons and words together. |
| 🎨 **High contrast** | Deep teal, ivory and gold, with text/background pairs checked against the WCAG 4.5:1 minimum. |
| 🌐 **Two languages** | English and Bahasa Melayu, switchable any time, including dates and dialogs. |
| 🐢 **Relaxed pace** | Rest breaks every day, "Easy Walks" suggestions, and accessibility marked as unverified rather than promised. |
| 🛡️ **Safe actions** | Confirmations before cancelling or signing out, and clear messages instead of silent failures. |

Read the full [design and HCI rationale](asean-go-travel-mobile/docs/DESIGN.md).

---

## 🧰 Tech stack

| Layer | Technology |
|---|---|
| Mobile app | Flutter 3.41, Dart 3.11, Material 3, `http`, `flutter_secure_storage`, `pdf` + `printing` |
| Backend API | Laravel 12, PHP 8.2+, Laravel Sanctum (token auth), MySQL 8 |
| AI | Google Gemini (tool calling + structured JSON output) |
| Weather | [Open-Meteo](https://open-meteo.com) forecast API |
| Exchange rates | [Frankfurter](https://frankfurter.dev) (European Central Bank rates) |
| Travel inventory | Built-in flights and hotels (3 airlines, 3 hotel levels, 10 seats per flight and 10 rooms per hotel night) |
| Artwork | Python + Pillow scripts that draw the city and scene illustrations |

### 🏗️ How it fits together

```mermaid
flowchart LR
    A[📱 Flutter app] -- HTTPS + token --> B[🖥️ Laravel API]
    B --> C[(MySQL)]
    B --> D[🤖 Google Gemini]
    B --> E[🌦️ Open-Meteo]
    B --> F[💱 Frankfurter rates]
    B --> G[✈️ Travel inventory]
    H[🧑‍💼 Admin web portal] --> B
```

API keys stay on the server; the mobile app never holds provider secrets.

---

## 🚀 Getting started

### Prerequisites
- Flutter SDK 3.41+ (Dart 3.11+)
- PHP 8.2+, Composer, and MySQL 8
- An Android emulator or phone, or Chrome for the web preview
- *(Optional)* a Google Gemini API key for AI itineraries

### 1. Clone with the backend

```bash
git clone --recurse-submodules https://github.com/WhoItsuki/asean-go-travel-app.git
cd asean-go-travel-app
```

### 2. Start the backend

```bash
cd asean-go-travel-backend/laravel
composer install
cp .env.example .env        # set DB_CONNECTION=mysql + DB_*, optionally GEMINI_API_KEY
php artisan key:generate
php artisan migrate --seed
php artisan serve --host=0.0.0.0 --port=8000
```

Create an administrator for the web portal with `php artisan admin:create`, then open http://127.0.0.1:8000/admin/login.

**Sample admin for local demos:** set `SAMPLE_ADMIN_PASSWORD` (12+ characters) in your `.env`, then run

```bash
php artisan db:seed --class=SampleAdminSeeder
```

and sign in as `admin@aseango.test` with that password. The seeder only runs when `APP_ENV=local`, and the password is never stored in the repository. See the [backend README](asean-go-travel-backend/laravel/README.md) for every setting.

### 3. Run the mobile app

```bash
cd asean-go-travel-mobile
flutter pub get
flutter run                                   # Android emulator → http://10.0.2.2:8000
```

On a real phone, use your computer's LAN IP:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
```

Or preview in the browser:

```bash
flutter run -d chrome --web-port=5173 --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

On Windows, `start-all.bat` starts MySQL, the API and the app together (edit the folder paths at the top of the file first).

Then **register a traveller account in the app**. Mobile accounts are separate from administrator accounts.

---

## ⚙️ Configuration (backend `.env`)

| Setting | Purpose | Default |
|---|---|---|
| `GEMINI_API_KEY` | Enables AI itineraries; leave empty for template plans | *(empty)* |
| `SAMPLE_ADMIN_EMAIL` / `SAMPLE_ADMIN_PASSWORD` | Local sample administrator created by `SampleAdminSeeder` | `admin@aseango.test` / *(empty)* |
| `LIVE_EXCHANGE_RATES` | Fetch daily display rates from Frankfurter | `true` |
| `FRONTEND_ORIGINS` | Browser origins allowed by CORS | `http://localhost:5173,http://127.0.0.1:5173` |
| `DB_CONNECTION`, `DB_*` | Database; set `mysql` and your credentials for MySQL | `sqlite` |

Restaurants and sights live in `config/restaurants.php` and `config/attractions.php`; currencies and fallback rates in `config/travel.php`.

---

## 📁 Project structure

```text
asean-go-travel-app/
├── asean-go-travel-mobile/          📱 Flutter app
│   ├── lib/
│   │   ├── core/                    API client, app state, secure session, repository
│   │   ├── screens/                 auth, home shell, trips, preferences, bookings, profile
│   │   └── ui/                      design system, city/scene images, currency,
│   │                                highlighted text, booking PDF
│   ├── assets/cities/ · scenes/     original illustrations
│   ├── tool/                        Python scripts that draw the illustrations
│   ├── test/                        widget and unit tests (+ screenshot capture)
│   └── docs/                        design rationale and screenshots
├── asean-go-travel-backend/         🖥️ Laravel API + admin portal (git submodule)
│   └── laravel/
│       ├── app/Services/            TripPlanner, ExchangeRates, Restaurants,
│       │                            Attractions, WeatherService, BookingService…
│       ├── config/                  travel, restaurants, attractions
│       └── tests/Feature/           API feature tests
└── start-all.bat / start-app.bat    Windows helpers
```

---

## 🧪 Testing

```bash
# Mobile app
cd asean-go-travel-mobile
flutter analyze
flutter test                      # 66 tests

# Backend
cd asean-go-travel-backend/laravel
php artisan test                  # 91 tests
```

Tests use fake API responses and an in-memory database. No real bookings, payments or paid API calls happen. They cover narrow screens at normal and 200% text, contrast, booking safety, currency maths, highlighting and named-place itineraries.

To refresh the README screenshots:

```bash
cd asean-go-travel-mobile
flutter test test/readme_capture.dart --update-goldens
```

---

## 🛣️ Roadmap

- [ ] Usability sessions with senior travellers (SUS questionnaire)
- [ ] TalkBack / VoiceOver checks on real phones
- [ ] More ASEAN cities (Hanoi, Manila, Phnom Penh…)
- [ ] Offline copy of the itinerary
- [ ] Map view for restaurants and sights

---

## ⚠️ Notes

- Exchange rates are a guide only; bookings are charged in Malaysian ringgit.
- Restaurant and attraction details (halal status, opening hours, access) can change. Travellers are asked to check before visiting.
- Accessibility of activities is labelled as **unverified**; the app does not make medical or safety guarantees.
- iOS builds need macOS and Xcode and have not been verified yet.

---

<div align="center">

Made with 💚 for travellers who like to take it easy.
**ASEAN Go Travel** · Final Year Project · 2026

</div>
