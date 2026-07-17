# Maqast — Google Play release guide

Status of the app against Google's [Publishing Checklist for Google Play], item
by item. "Done" items are in the repo; "Console" items happen in the
[Play Console](https://play.google.com/console) and can't be automated from here.

Build the upload artifact with:

```sh
flutter build appbundle --release
# → build/app/outputs/bundle/release/app-release.aab
```

## 1–2. Publishing process & Play policies

- New apps upload an **.aab** (App Bundle), not an APK, and must enroll in
  **Play App Signing** (Google holds the app signing key; our keystore is only
  the *upload* key and can be reset through support if lost).
- Policy notes specific to this app:
  - Reviews are user-generated content → declare UGC in the console and have a
    way to report/remove abusive reviews (admin panel can delete; document it
    in the form).
  - A **privacy policy URL is mandatory** (the app collects phone numbers).
    ⚠️ TODO: host a privacy policy (a static page on the backend works) and
    link it in Console → App content.
  - **Data safety form**: declares collection of phone number (account
    identity), name, booking history, and FCM device token. All sent over
    HTTPS; no data sold/shared.

## 3. Core app quality — DONE (code side)

- `flutter analyze`: clean. `flutter test`: passing (stale test that referenced
  the removed `formatMinuteOfDay` was rewritten against `clockTime`).
- Release build no longer breaks networking: the **INTERNET permission was
  missing from the main manifest** (debug/profile declare their own) — added.
- `android:allowBackup="false"`: auth tokens in secure storage are excluded
  from device backups (also avoids flutter_secure_storage restore corruption).
- Remaining manual pass before upload: run the release build on a real device
  (`flutter run --release`), exercise login → browse → book → barber
  accept/decline → notification, in all three languages (RTL included).

## 4. Content rating — Console

Fill the IARC questionnaire; expect **Everyone** (booking utility, no
objectionable content). Declare user-generated content (shop reviews).

## 5. Country distribution — Console

Primary market: **Iraq** (seed data is Sulaymaniyah). The app is fully
localized for it (en / ar / ckb, RTL-first). Adding nearby countries or the
diaspora is safe from a localization standpoint; prices are IQD-only, so keep
distribution to markets where that makes sense.

## 6. App size — DONE

`app-release.aab` = **54 MB on disk, but ~28 MB of that is BUNDLE-METADATA**
(native debug symbols + R8 map that Play keeps for crash symbolication and
never ships). Per-device install is ~20 MB (one ABI). No expansion-file /
size concerns. R8 code + resource shrinking and icon-font tree-shaking
(1.6 MB → 4 KB) are enabled.

## 7. Platform & screen compatibility — DONE

- `minSdk 24` (Android 7.0+, Flutter default; every plugin satisfied —
  flutter_secure_storage needs 23+), `targetSdk`/`compileSdk 36` (meets Play's
  target-API requirement).
- ABIs: arm64-v8a, armeabi-v7a, x86_64 via bundle splits.
- Layouts are constraint-driven Flutter; phone-first. If tablets show up in
  pre-launch reports looking rough, consider limiting form factors in the
  console rather than shipping a poor tablet UX.

## 8–10. Free / priced, in-app billing — decided

**Free app, no in-app purchases.** (Remember: a free app can never become
paid.) Monetization is B2B — shops pay subscriptions outside the app; customers
book physical services, which Play explicitly exempts from Play Billing.

## 11. Localization — DONE (app), drafted (listing)

App strings ship in **English, Arabic, Kurdish Sorani** (`lib/l10n/*.arb`),
with Eastern Arabic-Indic digits and localized clock/currency. Store listing
drafts below (§14) — have a native speaker review before publishing.

## 12. Promotional graphics — in `store/listing/`

| Asset | File | Spec | Status |
|---|---|---|---|
| App icon | `store/listing/icon-512.png` | 512×512 PNG | ✅ generated from master |
| Feature graphic | `store/listing/feature-graphic.png` | 1024×500 PNG | ✅ generated (SVG source alongside) |
| Phone screenshots | — | ≥2, ideally 4–8, per language | ⚠️ TODO: capture from a device/emulator (home, shop page with map, booking slots, barber dashboard) — per language if possible |
| Video | — | YouTube URL | optional |

## 13. Release-ready build — DONE

- **Upload keystore generated**: `android/upload-keystore.jks`, credentials in
  `android/key.properties` (both gitignored; template in
  `android/key.properties.example`).
  🔑 **Back both files up somewhere safe** (password manager / encrypted
  drive). Upload-key SHA-256:
  `DC:37:5D:A9:AF:9C:E1:48:43:2B:D3:72:32:47:12:F6:7C:D1:DA:3B:E6:57:AB:0A:61:CA:74:16:60:91:2E:31`
- `android/app/build.gradle.kts` signs release builds with it (falls back to
  debug keys only when `key.properties` is absent), and enables R8
  minify + resource shrinking with `proguard-rules.pro`.
- Versioning comes from `pubspec.yaml` (`1.0.0+1`). **Bump the `+N`
  (versionCode) for every upload.**
- `android/app/google-services.json` (FCM) is gitignored — must be present on
  the building machine.

## 14. Product details — drafts (native-speaker review recommended)

**Title** (≤30 chars): `Maqast – Barber Booking` / ar: `مقص – حجز الحلاق` /
ckb: `مەقەست – نۆرەی سەرتاش`

**Short description** (≤80 chars):
- en: `Find barbershops near you, pick your barber, and book your cut in seconds.`
- ar: `اعثر على صالونات الحلاقة القريبة، اختر حلاقك، واحجز موعدك في ثوانٍ.`
- ckb: `سەرتاشخانەکانی نزیکت بدۆزەرەوە، سەرتاشەکەت هەڵبژێرە و نۆرەکەت بگرە.`

**Full description** (en; translate for ar/ckb):

> Maqast is the easiest way to book a barber in your city.
>
> • Browse barbershops, services, prices, and reviews
> • Pick a time from live 15-minute slots — no calls, no waiting
> • Choose your favorite barber, or let the shop assign one
> • Get notified the moment your booking is confirmed
> • Find the shop on the map and open directions in one tap
> • Rate your visit and help others find great barbers
> • Fully available in Kurdish (Sorani), Arabic, and English
>
> For barbers: manage booking requests, see your day at a glance, and keep
> track of your customers — right from the app.

Also needed in Console: category **Lifestyle** (or Beauty), support email,
website (optional), and the privacy policy URL from §2.

## 15. Badges & links — Console/marketing

After publish, generate localized "Get it on Google Play" badges and use
`https://play.google.com/store/apps/details?id=com.barberapp.barber_mobile`.

## 16. Final checks — Console

1. Backend is live and reachable (`lib/config.dart` →
   `https://brb-backend-pqwo.onrender.com/api`) and `FIREBASE_SERVICE_ACCOUNT`
   is set server-side so push works.
2. Upload the AAB to **internal testing** first; run the pre-launch report.
3. All §14 assets/text uploaded for en-US, ar, and ckb (Kurdish may need to be
   under "Kurdish" or fall back to ar — Console language list decides).
4. Content rating, data safety, UGC declaration, target-audience forms done.
5. Countries selected (§5), pricing set to Free.
6. Promote to production.

## 17. Post-launch

Watch ratings/ANRs/crashes in Play Console (deobfuscation works — the R8
mapping ships inside the AAB). Reply to reviews; keep the support email
monitored. Bump `pubspec.yaml` version and re-run the §13 build for every
update, with release notes in all three languages.

[Publishing Checklist for Google Play]: https://developer.android.com/distribute/googleplay/publish/preparing
