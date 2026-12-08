# 🚂 RailX for iOS

### One backend. Two apps. Zero invented trains.

<img src="docs/screenshots/app-icon.png" width="128" alt="RailX app icon — same as Android">

![Swift](https://img.shields.io/badge/Swift-5.0-F05138?style=for-the-badge&logo=swift&logoColor=white),
![SwiftUI](https://img.shields.io/badge/SwiftUI-iOS%2017-007AFF?style=for-the-badge&logo=swift&logoColor=white),
![Supabase](https://img.shields.io/badge/Supabase-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white),
![Razorpay](https://img.shields.io/badge/Razorpay-0B72E7?style=for-the-badge),
![Tests](https://img.shields.io/badge/Tests-32%20passing-success?style=for-the-badge),
![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)

**The native iOS client for RailX** — Kaushik's railway reservation app.
The Android app (Kotlin / Jetpack Compose) lives in
[RailX-Android](https://github.com/KaushikVegulla/RailX-Android); this repo
is its iOS twin, built from the same Supabase backend — same users, same
bookings, same Edge Functions. No backend rewrite, no second database.

[📸 Screenshots](#-screenshots) •
[✅ What it does](#-what-it-does) •
[📊 Verified results](#-verified-results) •
[🧠 How it works](#-how-it-works) •
[🛠️ Run it locally](#️-run-it-locally) •
[🧪 Tests](#-tests) •
[🚀 TestFlight](#-testflight)

---

## ✅ What it does

| Feature | Status | Notes |
|---------|--------|-------|
| Live train search (RailRadar via proxy) | ✅ Built | Signed-in flow not yet tested live |
| Trips — cloud bookings, incl. Android's | ✅ Built | Read-only for now; booking creation is next |
| Cancellation Advisor (IRCTC slabs) | ✅ Verified | ₹4,520 1A case matches Android |
| Waitlist estimator | ✅ Built | Labelled a RailX estimate, never official data |
| Razorpay payments (order + server verify) | ✅ Built | Live ₹1 test payment not yet run |
| Test-a-payment screen (Profile → Payments) | ✅ Built | Order → Checkout → server verification |
| Account deletion (App Review 5.1.1(v)) | ✅ Built | Function live; signed-in deletion untested |
| App icon | ✅ Done | Matches the Android launcher exactly |
| TestFlight pipeline | ✅ Ready | Needs enrollment + 4 repo secrets |

---

## 📸 Screenshots

All screenshots are real, captured on an **iPhone 17 Pro simulator** by
`UITests/ScreenshotTests.swift` on every CI run (artifact
`ios-screenshots`), with no signed-in user — so they show the honest
signed-out state. Nothing is mocked or staged.

### Search — the journey form

![Search tab: journey form with station codes, date, class and quota](docs/screenshots/01-search.png)

The Search tab, in Android's order of importance: search first. Station
codes with a swap button, date (defaults to today — Dec 8, 2026 on the
runner), class (1A / 2A / 3A / SL / 2S / CC, default 3A) and quota (GN /
TQ / PT / LD / SS, default GN). **"Search trains" stays greyed out until
both codes are filled.** The About line says the quiet part out loud:
your Android bookings appear under Trips.

### Live search — signed out, honestly

![Results for NDLS to MMCT: sign-in required, proxy only answers signed-in users](docs/screenshots/02-results.png)

The test typed **NDLS → MMCT** and searched. The proxy answered 401
because it only serves signed-in users, so the screen says exactly that:
*"Sign in to search live trains. The railradar-proxy only answers
signed-in users, so the RailRadar API key never ships in this app."*
No train is ever invented. Once signed in, this same screen lists real
trains — number, name, times, duration — parsed exactly like Android's
`RailKitClient` (five-digit numbers, `HH:mm` times, `Xh Ym` durations).

### Trips — your cloud bookings

![Trips tab signed out: sign in to see your trips](docs/screenshots/03-trips.png)

Signed out: *"Sign in to see your trips — they're stored in your RailX
account, on Android and iOS alike."* Signed in, this tab lists the same
bookings Android shows — including tickets booked on Android — with a
detail screen per booking and the Cancellation Advisor on each one.

### Profile — account, passengers, danger zone

![Profile tab signed out: you're not signed in](docs/screenshots/04-profile.png)

Signed out: *"You're not signed in."* Signed in, Profile shows the
account (user ID, name, email, mobile), saved passengers, "Test a
payment", sign-out, and the Danger zone with **Delete account** — which
deletes bookings, passengers, favourite routes and the profile, then the
auth user itself, server-side through the `delete-account` function.

### Sign in — one account for both apps

![Sign-in screen: email and password, same account as Android](docs/screenshots/05-sign-in.png)

Email + password, "Sign in" / "Create account", and the note that matters:
*"Use the same account as RailX Android — both apps share one Supabase
backend."* No separate iOS account, no second login to remember.

---

## 📊 Verified results

**32 unit tests passing** on every push:

| Suite | Tests | What it proves |
|-------|-------|----------------|
| RefundCalculator | 4 | IRCTC slabs, incl. the ₹4,520 1A case verified on Android |
| WaitlistEstimator | 3 | Estimate behaviour, labelled as RailX-only |
| AuthService | 4 | Sign-in / sign-up / sign-out / current email |
| Booking models | 8 | Supabase schema parsing (string-or-number ages, both date formats) |
| Payments | 4 | Order creation + signature verification, mocked |
| RailRadar parser | 4 | Android `RailKitClient` parity |
| AccountService | 2 | Delete-account request + local sign-out |
| Results messages | 3 | A 401 asks for sign-in; it never blames the (live) proxy |

**Edge Functions deployed live** (20 Nov 2026, Supabase project
`etaaufimazvjdmpladom`, ap-northeast-2) — all four reject unauthenticated
calls with **401**:

| Function | Version | What it does |
|----------|---------|--------------|
| `railradar-proxy` | v1 | Holds the RailRadar key; read-only trains / seats / fare / status / PNR paths |
| `create-order` | v8 | Razorpay order, secret stays server-side |
| `verify-payment` | v8 | HMAC-SHA256 over `orderId\|paymentId` |
| `delete-account` | v1 | Deletes user data + auth user (service role) |

**Build:** unsigned IPA, arm64 / iPhoneOS, bundle `com.kaushikvegulla.railx`,
min iOS 17, version 0.4.0 build 4, Razorpay framework embedded.

---

## 🧠 How it works

```
iPhone app (SwiftUI, iOS 17+)
  │  Supabase Swift SDK — publishable key only;
  │  Row Level Security protects every table
  ▼
Supabase project etaaufimazvjdmpladom (ap-northeast-2)
  ├── Auth — email / password, same users as Android
  ├── Postgres — profiles / bookings / passengers / favourite_routes
  └── Edge Functions (Deno, secrets server-side only)
        ├── create-order ──► Razorpay (order)
        ├── verify-payment ──► Razorpay (HMAC-SHA256 signature)
        ├── railradar-proxy ──► RailRadar (trains, seats, fare, status, PNR)
        └── delete-account ──► deletes user data + auth user
```

Four design decisions worth knowing:

- **No secret ships in the app.** The RailRadar key and the Razorpay
  secret live only in Supabase secrets; the app holds the user's JWT
  and the publishable key, nothing else.
- **The proxy only answers signed-in users.** A signed-out search gets
  401, and the app says "sign in" instead of inventing trains or
  blaming the proxy.
- **Waitlist is labelled a RailX estimate.** It is a heuristic, never
  presented as official IRCTC data.
- **Cancellation matches Android exactly.** When a booking stores no
  departure time, estimates use 23:59 on the journey date — the same
  fallback Android uses.

---

## 🗂️ Project Layout

```
.
├── README.md — this file
├── TESTFLIGHT.md — enrollment + first-upload steps
├── Package.swift — SwiftPM package (RailXCore), iOS 17 minimum
├── project.yml — XcodeGen spec; CI generates RailX.xcodeproj
├── App/ — @main entry, Razorpay checkout bridge, icon, PrivacyInfo
├── Sources/RailXCore/ — shared logic + SwiftUI screens
│   ├── RefundCalculator.swift — IRCTC cancellation slabs (Android port)
│   ├── WaitlistEstimator.swift — heuristic, labelled RailX estimate
│   ├── AuthService.swift / BookingService.swift — real Supabase reads
│   ├── RailRadarSearch.swift — live search through railradar-proxy
│   ├── Payments.swift / PaymentService — order + server verify
│   └── AccountService.swift — delete-account client
├── Tests/RailXCoreTests/ — XCTest unit tests (32)
├── UITests/ — screenshot tests; real simulator captures for the README
├── supabase/functions/ — create-order, verify-payment,
│   railradar-proxy, delete-account (deployed, see table above)
├── docs/screenshots/ — the screenshots above, from CI
└── .github/workflows/
    ├── ios.yml — build + unit tests + UI screenshots + unsigned IPA
    └── testflight.yml — manual TestFlight upload (needs 4 secrets)
```

---

## 🛠️ Run it locally

**Requirements:** macOS + Xcode, and XcodeGen (`brew install xcodegen`).

```bash
git clone https://github.com/KaushikVegulla/RailX-IOS.git
cd RailX-IOS
xcodegen generate
open RailX.xcodeproj   # run on an iPhone simulator
swift test             # RailXCore unit tests — 32 passed
```

**No Mac?** Every push builds and tests on GitHub's macOS runners
(unsigned simulator builds — no Apple Developer account needed). Each
run also packages the unsigned IPA (`railx-ios-ipa-unsigned` artifact);
it won't install without signing (AltStore / SideStore re-sign with a
free Apple ID, or TestFlight with the paid program).

---

## 🧪 Tests

```bash
swift test   # 32 passed
```

CI runs the same suite plus the UI screenshot tests on every push
(`.github/workflows/ios.yml`). The screenshot tests launch the real app
on an iPhone simulator against the live backend and capture the five
screens in this README — a red screenshot test means the app itself
broke, not just a unit test.

---

## 🔒 Honesty Rules (non-negotiable)

- **No invented trains.** A search that can't reach live data says so,
  in plain words, and points at sign-in — never a plausible-looking
  guess.
- **No fake predictions.** Waitlist is labelled a RailX estimate.
- **No secrets in the app.** Keys live in Supabase secrets only; the
  service-role key never leaves the server.
- **No invented numbers.** Every figure in this README is a measured CI
  result or a deployed version, or labelled "not yet tested".

---

## 🚀 TestFlight

Phase 4 is prepared: icon, privacy manifest (`PrivacyInfo.xcprivacy`,
no tracking), encryption compliance (`ITSAppUsesNonExemptEncryption =
false`), account deletion, and the manual **TestFlight (manual)**
workflow (App Store Connect API-key automatic signing). Shipping the
first build needs Kaushik's Apple Developer enrollment **under his own
Apple ID** ($99/yr) plus four repo secrets (`APPLE_TEAM_ID`,
`ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_API_KEY_P8_BASE64`) — full steps in
`TESTFLIGHT.md`.

---

## 🚧 Known Limits & What's Next

- **Signed-in end-to-end flow not yet verified live** — search, ₹1 test
  payment, and account deletion on a disposable account all wait for a
  confirmed test user or the first TestFlight sign-in.
- **Booking a new ticket from iOS isn't built yet** — Trips is
  read-only; creation is the next feature.
- **RailRadar seats / PNR** are allowed by the proxy but have no iOS UI
  yet.
- **Phase 5:** App Store submission — screenshots, description, support
  URL, privacy labels, reviewer demo account.

---

**RailX-IOS** · Kaushik · MIT License
