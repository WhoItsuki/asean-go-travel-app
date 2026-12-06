# ASEAN Go Travel mobile design

The mobile app uses one design system in `lib/ui/design.dart`. The aim is a welcoming travel companion with predictable actions, rather than a dense booking marketplace. The interface is informed by [W3C guidance for older users](https://www.w3.org/WAI/older-users/developing/); applying these principles is not a certification or a substitute for testing with senior citizens.

## Visual language

| Role | Colour | Usage |
|---|---|---|
| Main action | Deep teal `#14574F` | Primary buttons, travel highlights and branding |
| Main text | Forest ink `#183A36` | Titles, body copy and values |
| Background | Warm ivory `#FAF8F2` | Calm page background |
| Surfaces | White `#FFFFFF` | Forms and information cards |
| Supporting surface | Pale mint `#E9F2EC` | Notices and status labels |
| Accent | Warm gold `#E3BE69` | Restrained highlights with dark text |
| Error text | Dark red `#962E2E` | Errors accompanied by explanatory text and an icon |

Bundled Roboto fonts avoid dependence on downloading fonts. Body copy is 18–19 logical pixels; supporting copy is 16; headings are 25–34. Main buttons have a minimum height of 58 logical pixels and use flexible content. Cards use 22-pixel padding, 24-pixel corners and consistent spacing. The core text/background pairs have automated contrast checks against the [4.5:1 normal-text minimum](https://www.w3.org/WAI/WCAG21/Understanding/contrast-minimum.html).

## Interaction rules applied across screens

- Labels remain visible beside or above inputs; example text is not the only instruction.
- Home, My trips, Bookings and Profile form the same labelled navigation throughout the signed-in app. Navigation wraps to two columns at large text sizes.
- Forms use a vertical flow, spacious controls and explicit next actions. Booking has two steps: traveller details, then a refreshed quote and review.
- App text size supports 100%, 125%, 150% and 200%, on top of the device setting. Pages scroll rather than crop content to a fixed card height.
- English and Bahasa Melayu cover interface copy; Flutter's localized material controls handle calendars and dialogs. Saved itinerary content retains its generation language. Server field-validation messages may still be English.
- Password visibility controls have readable tooltips. Date values on the travel screens use day/month/year. Date of birth has a year-selection mode.
- Loading states describe the task. Errors have text and an icon, not colour alone; retry actions are explicit. Network loss does not silently erase a saved session.
- Cancellation and logout have confirmation dialogs. Cancelling a plan and cancelling a booking are different actions and are explained separately.
- Quotes show refreshed prices, the updated whole-plan estimate and expiry. A fresh quote can be requested before submitting; explicit simulation acknowledgement is required.
- Booking retries reuse the exact same guest details and idempotency key. Ambiguous results direct the user to booking history instead of automatically starting another purchase attempt.
- Simulated travel data and template-vs-AI itineraries are labelled. The interface does not claim verified accessibility or guarantee an activity is safe for every traveller.

## Screens

Implemented: login, registration, recovery request, home, trip planner, travel preferences, trip overview, choose another flight/hotel, daily itinerary, trip history, traveller details, quote review, booking result, booking history, booking details, profile, language/text preferences, password change and email change. Loading, empty, validation, connection-error and confirmation states share the same components.

`docs/screenshots/` contains rendered Flutter previews with synthetic data. Recreate them with:

```powershell
flutter test test/visual_capture.dart --update-goldens
```

## Travel preferences (19 November 2026)

- The planner has an optional "Your preferences" card. It opens one screen with large tappable choices: flight time, direct flights, hotel type, hotel needs, daily pace and interests. Every question has a "no preference" path, and the last answers are pre-filled next time. The same screen is available from Profile > Travel preferences.
- The trip overview shows a "Why we chose this" card with the plain-language reason and who chose it (AI assistant, your preferences, or you).
- "Choose a different flight/hotel" lists the three sandbox options with price, new total and labels such as "Your current choice", "Matches your preferences", "Over your budget" or "Sold out". Options that break the budget have no choose button. If that part already has a simulated booking, the screen explains that it must be cancelled first.

## Evaluation still required

Automated checks cover narrow-screen layouts at normal and 200% text, key contrast pairs and booking acknowledgement. They do not establish full WCAG conformance. Perform TalkBack/VoiceOver checks on real devices, keyboard/focus testing, system-scale testing and moderated senior-user tasks. For the FYP, evaluate login, planning, finding the total, saving a trip and cancelling a simulated booking, then record SUS results and observed difficulties.


## Implementation verification — 31 October 2026

- Flutter analyzer: no issues.
- Mobile automated suite: 44 tests passed, including API errors, sign-in, narrow screens at 100%/200%, registration confirmation, enlarged calendar dialogs, explicit booking acknowledgement and expired quotes.
- Backend regression suite: 63 tests passed, 431 assertions. Local web-preview CORS was added with explicit localhost origins and bearer-token support.
- Android debug APK and self-contained web builds passed. No Android device was attached; iOS builds require a Mac and have not been run.
- Actual browser sign-in and destination retrieval passed against local Laravel. A synthetic account and a clearly labelled template trip were used for UI verification, without changing the configured Gemini credentials.
- The external Gemini service returned HTTP 503 during live generation attempts. Explicit provider rejection remains retryable; genuinely ambiguous connection loss directs users to history. No AI success or confirmed trip was fabricated.
- The default app has no placeholder-data fallback. Screenshots in this folder use synthetic fixture data; `live-preview.jpg` records the live connection-error state observed during verification.
