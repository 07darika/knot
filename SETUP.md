# Knot — setup guide

Knot is a Flutter app for **Android** (primary) and **Chrome / web** (optional). It uses **Firebase Authentication (anonymous + display name)** and **Firestore** for users, listings, and an append-only style transaction ledger. Payments are **mock UPI** (no Razorpay keys required). You can add [Razorpay Flutter](https://pub.dev/packages/razorpay_flutter) later and replace `MockUpiScreen`.

---

## 1. Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- Android Studio or SDK + a physical Android device (recommended for GPS, mic, speech)
- A [Firebase](https://console.firebase.google.com) project
- **Optional — Chrome:** [Chrome](https://www.google.com/chrome/) installed (for `flutter run -d chrome`)

From the project root (`knot/`):

```bash
flutter doctor
flutter pub get
```

---

## 1b. Run in Chrome (web)

1. In [Firebase Console](https://console.firebase.google.com) → your project → **Project settings** (gear) → **Your apps** → **Add app** → **Web** (`</>`). Register the app (nickname e.g. `knot-web`).
2. Copy the **`appId`** from the `firebaseConfig` snippet (looks like `1:369468434065:web:xxxxxxxx`).
3. Open `lib/firebase_options.dart` and paste that value into **`DefaultFirebaseOptions.web.appId`** (replace the placeholder).
4. Start emulators (Auth + Firestore) on your PC — same as for mobile — **or** use **Cloud** Firestore with the rules in §2 published (required if you run Chrome **without** `USE_FIREBASE_EMULATOR`).
5. From `knot/`:

   **With emulators (recommended for local dev):**

   ```bash
   flutter run -d chrome --dart-define=USE_FIREBASE_EMULATOR=true
   ```

   Emulators default to **`localhost`** on web (no `FIREBASE_EMULATOR_HOST` needed). Override if needed:  
   `--dart-define=FIREBASE_EMULATOR_HOST=127.0.0.1`

   **Cloud only (no emulators):** publish Firestore rules (§2), then:

   ```bash
   flutter run -d chrome
   ```

6. **Browser note:** Geolocation may prompt for permission; **voice listing** is hidden on web. Use **Android** for full GPS/mic behavior.

Release build (optional):

```bash
flutter build web --release
```

Serve `build/web` with any static file server, or open `build/web/index.html` only for quick checks (some features expect a proper origin).

---

## 2. Firebase console

1. Create a project (e.g. `knot-msme`).
2. **Add an Android app** with package name: `com.knot.energy.knot` (must match `android/app/build.gradle.kts`).
3. Download **`google-services.json`** and place it at:

   `android/app/google-services.json`

   (Replace the placeholder file shipped with this repo.)

4. **Authentication → Sign-in method → Anonymous** — enable it (Knot signs users in anonymously, then stores their name in Firestore).  
   *Optional:* you can also enable **Phone** if you switch the app back to SMS OTP later.

5. **Firestore Database** — create the database, then paste the rules below (or copy from `firestore.cloud.rules` in this repo) and **Publish**. Without these rules, sign-in shows **`[cloud_firestore/permission-denied]`**.

### Suggested Firestore security rules (dev / demo)

Tighten before any real deployment (especially `rupeeBalance` / `FieldValue.increment`).

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function signedIn() {
      return request.auth != null;
    }

    function isOwner(uid) {
      return signedIn() && request.auth.uid == uid;
    }

    match /users/{uid} {
      allow read: if isOwner(uid);
      allow create: if isOwner(uid);
      allow update: if isOwner(uid);
      allow delete: if false;
    }

    match /listings/{id} {
      allow read: if signedIn();
      allow create: if signedIn()
        && request.resource.data.sellerId == request.auth.uid;
      allow update: if signedIn()
        && resource.data.sellerId == request.auth.uid;
      allow delete: if false;
    }

    match /transactions/{id} {
      allow read: if signedIn()
        && (resource.data.buyerId == request.auth.uid
            || resource.data.sellerId == request.auth.uid);
      // Escrow service uses client SDK transactions; for production use Cloud Functions.
      allow create, update: if signedIn();
      allow delete: if false;
    }
  }
}
```

> **Production note:** moving escrow writes to **Cloud Functions** with Admin SDK avoids trusting the client for `transactions` updates.

---

## 3. `firebase_options.dart` (recommended)

After placing `google-services.json`, generate typed options:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This overwrites `lib/firebase_options.dart` with real `apiKey`, `appId`, `projectId`, etc.

---

## 4. Run on a real Android device

1. Enable **Developer options** + **USB debugging** on the phone.
2. Connect USB (or use wireless debugging).
3. From `knot/`:

```bash
flutter devices
flutter run
```

Grant **location** and **microphone** when prompted (marketplace radius, heatmap, voice listing).

---

## 5. APK build instructions

**Debug APK** (quick share / testing):

```bash
cd knot
flutter build apk --debug
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

**Release APK** (smaller, optimized — needs signing for Play Store):

```bash
flutter build apk --release
```

For Play Store you will configure a **signing key** in `android/app/build.gradle.kts` (or `key.properties`). See [Flutter Android deployment](https://docs.flutter.dev/deployment/android).

---

## 6. Firestore collections (reference)

| Collection       | Purpose |
|-----------------|--------|
| `users`         | Profile, GPS, token balances, simulated INR wallet |
| `listings`      | Sell orders (token type, qty, price, lat/lng, status) |
| `transactions`  | Ledger rows (`escrow` → `completed` / `cancelled`) |

---

## 7. Optional: Razorpay test mode

1. Add `razorpay_flutter` to `pubspec.yaml`.
2. Use test keys from the Razorpay dashboard.
3. Replace navigation to `MockUpiScreen` in `listing_detail_screen.dart` with your checkout flow; on success still call `EscrowService.releaseAfterUpi`.

---

## 8. Troubleshooting

| Symptom | Check |
|--------|--------|
| App shows “Firebase setup” on launch | Valid `google-services.json` + `firebase_options.dart` |
| Sign-in fails | **Anonymous** auth enabled in Firebase; network / emulators running |
| **`[cloud_firestore/permission-denied]`** on Continue | You are hitting **Cloud** Firestore with locked rules. **Either:** publish the rules in §2 (or `firestore.cloud.rules`) in **Firestore → Rules**, **or** run with `--dart-define=USE_FIREBASE_EMULATOR=true` **and** keep emulators running. |
| **`[firebase_auth/network-request-failed]`** (phone) | Emulators on **`0.0.0.0`** (`firebase.json`); PC firewall; phone on same Wi‑Fi / correct `FIREBASE_EMULATOR_HOST` (see §9). |
| PowerShell: `firebase.ps1` cannot be loaded | Use **Command Prompt** for `firebase`, or run `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`, or: `& "$env:APPDATA\npm\firebase.cmd" emulators:start ...` |
| Listings empty | Create a listing after **Profile → Refresh GPS** |
| Voice listing silent | Microphone permission (Android); on **web**, voice is disabled |

---

## 9. No billing? Use the Firebase Emulator (local Firestore + Auth)

Google may require a **linked billing account** before you can **create** Cloud Firestore in the console. You can still build and run Knot **without** cloud Firestore by using the **Firebase Emulator Suite** (free, on your PC).

### One-time setup

1. **Java 21+** (required by current `firebase-tools` for the Firestore emulator). Example:

   ```bash
   winget install Microsoft.OpenJDK.21
   ```

   Set **JAVA_HOME** to the JDK folder (e.g. `C:\Program Files\Microsoft\jdk-21.0.10.7-hotspot`) and put its **`bin`** folder **first** on **Path** (user or system). Remove or deprioritize older JDK **17** entries. Open a **new** terminal and confirm: `java -version` → **21.x**.

2. Install [Node.js](https://nodejs.org/), then:

   ```bash
   npm install -g firebase-tools
   firebase login
   ```

3. From the **`knot/`** folder (where `firebase.json` lives), start emulators.

   **Windows — Command Prompt (recommended if PowerShell blocks scripts):**

   ```bat
   cd knot
   firebase emulators:start --only auth,firestore
   ```

   **PowerShell** (if `firebase` errors on `.ps1`):

   ```powershell
   cd knot
   & "$env:APPDATA\npm\firebase.cmd" emulators:start --only auth,firestore
   ```

   > No trailing `'` after `firestore` — that breaks the command.

   Leave this terminal open. Optional UI: open **http://localhost:4000**.

   **Physical phone on Wi‑Fi:** emulators must listen on all interfaces. This repo’s `firebase.json` sets **`host": "0.0.0.0"`** for Auth and Firestore so your phone can reach `YOUR_PC_IP:9099`. If you changed it back to localhost-only, LAN devices will get `network-request-failed`. When Windows Firewall asks, allow **Node.js** / **Java** on **private networks**.

### Run the Flutter app against emulators

- **Android Emulator** (same machine): default host `10.0.2.2` is already wired.

  ```bash
  flutter run --dart-define=USE_FIREBASE_EMULATOR=true
  ```

- **Physical phone** (same Wi‑Fi or correct hotspot path to the PC): use your PC’s IPv4 from **`ipconfig`** (e.g. `10.57.254.205`, `192.168.1.42`, or `192.168.43.x` on phone hotspot):

  ```bash
  flutter run --dart-define=USE_FIREBASE_EMULATOR=true --dart-define=FIREBASE_EMULATOR_HOST=YOUR_PC_IPV4
  ```

  Debug/profile builds allow **cleartext HTTP** to that IP (`android/app/src/debug/AndroidManifest.xml`) so the Auth emulator can be reached. **Release** APKs do not include that override.

### Auth emulator

Knot uses **anonymous** sign-in + a name field — no SMS. The Auth emulator accepts the same flow as production; no OTP step.

Data lives only on your PC and resets when you stop the emulators (unless you export/import).

### When you’re ready for production

Enable billing, create **Cloud** Firestore in the console, publish **security rules**, then run **without** `USE_FIREBASE_EMULATOR` so the app uses the real backend.

---

## 10. Project layout (`lib/`)

- `screens/` — UI flows (auth, home, marketplace, wallet, profile, heatmap, mock UPI)
- `models/` — `KnotUser`, `EnergyListing`, `KnotTransaction`, `TokenType`
- `services/` — Firebase auth, Firestore repos, geo, escrow, market rules
- `widgets/` — reusable cards and banners

Happy shipping.
