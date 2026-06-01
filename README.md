# TyreAdda iOS

> India's on-demand home tyre service platform — book puncture repairs, wheel balancing, tyre replacements and more, all delivered to your doorstep.

**Companion Android app:** [github.com/sudhanshu-tyreadda/TyreAdda_Android](https://github.com/sudhanshu-tyreadda/TyreAdda_Android)
**Backend API:** `https://api.tyreadda.com/api/`

---

## Features

| Feature | Description |
|---|---|
| OTP Auth | Phone-number login via SMS OTP (MVP: OTP returned in response body) |
| Garage | Add/manage vehicles with per-wheel tyre health visualisation (FL/FR/RL/RR) |
| Book a Service | Schedule puncture repair, balancing, rotation, air fill, etc. with date/time picker |
| Live Tracking | Real-time mechanic status progression with animated card |
| Tyre Shop | Browse & buy tyres with brand/size filters |
| Booking History | Active + past bookings with cancel support |
| Wallet | In-app balance display |
| Profile | Edit profile, manage saved addresses, refer & earn |
| Glass-morphism UI | Dark mode only, matching the Android app design language |

---

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Swift 5.9 |
| UI | SwiftUI |
| Architecture | MVVM + ObservableObject |
| State management | @Published, @StateObject, @EnvironmentObject |
| Networking | URLSession (async/await) |
| Auth token storage | UserDefaults (access_token key) |
| Navigation | NavigationStack + TabView |
| Persistence | UserDefaults (@AppStorage) |
| Minimum iOS | 17.0 |
| Xcode required | 15.0+ |

---

## Project Structure

```
TyreWala/
│
├── TyreWalaApp.swift           # @main entry — routing based on isLoggedIn / hasSeenOnboarding
│
├── Models/
│   └── Models.swift            # All domain models: User, Vehicle, Booking, TyreService, Tyre, Address, Mechanic
│
├── Data/
│   └── DemoDataSource.swift    # Static demo data (used as fallback / for preview)
│
├── Network/                    # Full API integration layer
│   ├── APIModels.swift         # All Codable request/response DTOs
│   ├── APIClient.swift         # URLSession engine: get/post/patch/delete + auth
│   ├── APIService.swift        # Static async methods, one per API endpoint
│   └── APIRepository.swift     # @MainActor ObservableObject — app's data store
│
├── Theme/
│   └── AppTheme.swift          # Color, gradient, and typography constants
│
├── Views/
│   ├── Auth/
│   │   ├── LoginView.swift     # Phone number entry + OTP send
│   │   └── OtpView.swift       # 6-digit OTP entry + verify
│   ├── Onboarding/
│   │   └── OnboardingView.swift
│   ├── Main/
│   │   └── MainTabView.swift   # Root TabView: Home / Book / Garage / Shop / Profile
│   ├── Home/
│   │   └── HomeView.swift
│   ├── Booking/
│   │   └── BookingView.swift   # Service picker, date/time, vehicle + address selection
│   ├── Tracking/
│   │   └── TrackingView.swift  # Live mechanic status card
│   ├── Garage/
│   │   └── GarageView.swift    # Vehicle list + tyre health rings + AddVehicleView
│   ├── Shop/
│   │   ├── TyreShopView.swift  # Tyre listing + brand/size filter
│   │   └── TyreDetailView.swift
│   ├── Profile/
│   │   └── ProfileView.swift   # User info + addresses + wallet + sign out
│   ├── History/
│   │   └── HistoryView.swift   # Active + past bookings
│   ├── Address/
│   │   └── AddAddressView.swift
│   └── Components/
│       ├── GlassComponents.swift  # GlassCard, GlassButton, GlassTextField (modifier extensions)
│       └── BottomTabBar.swift
│
└── TyreWala.xcodeproj/
    └── project.pbxproj
```

---

## Architecture Overview

```
TyreWalaApp (@main)
    |
    |-- isLoggedIn / hasSeenOnboarding (AppStorage)
    |
    v
Root View (OnboardingView → LoginView → MainTabView)
    |
    | .environmentObject(api: APIRepository)
    |
    v
Feature Views (HomeView, BookingView, GarageView, ...)
    |
    | @EnvironmentObject var api: APIRepository
    |
    v
APIRepository  (@MainActor ObservableObject)
    |-- @Published currentUser, vehicles, bookings, ...
    |
    | async/await
    v
APIService  (static methods, one per endpoint)
    |
    v
APIClient  (URLSession, Bearer token injection, error mapping)
    |
    v
TyreAdda REST API  https://api.tyreadda.com/api/
```

**Key design rules:**
- `APIRepository` is the single source of truth for all app state — inject via `.environmentObject`.
- `APIService` contains only networking; no state.
- `APIClient` handles token injection, response decoding, and error mapping to `APIError`.
- Domain models in `Models.swift` are pure Swift structs — zero network dependencies.
- DTOs in `APIModels.swift` are `Codable` structs with snake_case `CodingKeys`.

---

## API Integration

**Base URL:** `https://api.tyreadda.com/api/`
**Auth:** JWT Bearer token saved in `UserDefaults["access_token"]`, injected by `APIClient` on every request.

### Auth Flow

```
1. APIService.sendOtp(phone:)
   POST auth/send-otp  { phone_number }
   → SendOtpResponse { message, otp? }     ← otp non-nil in MVP/dev mode only

2. APIService.verifyOtp(phone:otp:)
   POST auth/verify-otp  { phone_number, otp }
   → TokenResponse { access_token, token_type, expires_in }
   → APIClient.saveToken(access_token)     ← stored in UserDefaults

3. APIService.getProfile()
   GET users/me
   → UserProfileResponse                  ← sets APIRepository.currentUser

4. AppStorage("isLoggedIn") = true        ← SwiftUI switches to MainTabView
```

### All Endpoints

| Method | Path | Response |
|---|---|---|
| POST | `auth/send-otp` | `SendOtpResponse` |
| POST | `auth/verify-otp` | `TokenResponse` |
| GET | `users/me` | `UserProfileResponse` |
| GET | `users/me/wallet` | `WalletResponse` |
| GET | `users/me/vehicles/` | `[VehicleResponse]` |
| POST | `users/me/vehicles/` | `VehicleResponse` |
| GET | `users/me/vehicles/{id}/tyre-health` | `TyreHealthResponse` |
| GET | `users/me/addresses/` | `[AddressResponse]` |
| POST | `users/me/addresses/` | `AddressResponse` |
| DELETE | `users/me/addresses/{id}` | (no body) |
| GET | `services` | `[ServiceCatalogueResponse]` |
| POST | `bookings` | `BookingResponse` |
| GET | `bookings?page=&limit=` | `BookingListResponse` |
| GET | `bookings/active` | `BookingResponse?` (nil on 404) |
| GET | `bookings/{id}` | `BookingResponse` |
| POST | `bookings/{id}/cancel` | `BookingResponse` |
| GET | `bookings/{id}/track` | `MechanicTrackResponse` |
| GET | `shop/tyres` | `[TyreProductResponse]` |
| GET | `shop/tyres/search?size=` | `[TyreProductResponse]` |

### Important API Quirks

- All IDs are `Int` in the API response. They are kept as `Int` in DTOs and converted to `String` in `toDomain()` extension methods inside `APIRepository.swift`.
- `GET bookings/active` returns HTTP 404 when there is no active booking — `APIService.getActiveBooking()` catches `APIError.notFound` and returns `nil`.
- `send-otp` may return an `otp` field in the body in MVP/dev mode. In production this will be nil and the OTP arrives via SMS.
- There is no `refresh_token`. On 401, `APIClient` auto-calls `clearToken()` and the user is redirected to login via `AppStorage("isLoggedIn") = false`.
- Responses are direct JSON bodies — no `{ success, data, message }` wrapper.

---

## Domain Models (Models.swift)

| Model | Key Fields |
|---|---|
| `User` | id, name, phone, email?, walletBalance, referralCode, createdAt |
| `Vehicle` | id, nickname, make, model, year, registrationNumber, vehicleType, tyreSize, tyreHealth |
| `TyreHealth` | frontLeft, frontRight, rearLeft, rearRight (Int 0–100), lastCheckedAt |
| `Booking` | id, vehicle, service, mechanic?, scheduledAt, address, status, totalAmount, paymentMethod |
| `TyreService` | id, name, description, basePrice, estimatedDurationMinutes, serviceType, availableForVehicleTypes |
| `Tyre` | id, name, brand, size, price, originalPrice?, rating, reviewCount, warrantyKm, isAvailable |
| `Address` | id, label, line1, line2?, city, state?, pincode, isDefault |
| `Mechanic` | id, name, phone, rating, completedJobs, latitude, longitude, vehicleNumber, isVerified |

**Enums:** `VehicleType` (CAR, BIKE, SUV, TRUCK), `ServiceType` (PUNCTURE_REPAIR, WHEEL_BALANCING, TYRE_ROTATION, AIR_FILL, TYRE_REPLACEMENT, WHEEL_ALIGNMENT), `BookingStatus` (pending, confirmed, mechanic_assigned, mechanic_on_way, in_progress, completed, cancelled), `PaymentMethod` (cash, card, upi, wallet)

---

## Getting Started

### Prerequisites

- Xcode 15 or newer
- iOS 17.0+ simulator or physical device

### Setup

```bash
git clone https://github.com/Chaity243/TyreAdda_iOS.git
cd TyreAdda_iOS
open TyreWala.xcodeproj
```

Select a simulator (**iPhone 15 Pro** or newer recommended) and press **Run** (⌘R).

No external dependencies — the project uses only system frameworks (SwiftUI, Foundation, URLSession).

### Build via CLI

```bash
xcodebuild -project TyreWala.xcodeproj \
           -scheme TyreWala \
           -sdk iphonesimulator \
           -destination "platform=iOS Simulator,name=iPhone 16 Pro" \
           build
```

---

## Current Status

### Done
- [x] Full SwiftUI app with glass-morphism dark theme
- [x] All screens: Onboarding, Login, OTP, Home, Booking, Garage, Shop, Tracking, History, Profile, Address
- [x] `APIClient.swift` — URLSession async/await engine with Bearer auth + `APIError` enum
- [x] `APIModels.swift` — all request/response DTOs matching real API shape
- [x] `APIService.swift` — static async methods for every endpoint
- [x] `APIRepository.swift` — @MainActor ObservableObject with all @Published state + DTO→domain mappings
- [x] `TyreWalaApp.swift` — wired `APIRepository` as environment object
- [x] `LoginView` / `OtpView` — real OTP auth flow connected to live API
- [x] OTP hint shown on `OtpView` in MVP mode (amber text from API response)
- [x] `loadAll()` called on `MainTabView` appear to hydrate all app state

### High Priority TODO
- [ ] `HomeView` — use `api.bookings` for active booking card + `api.services` for service grid
- [ ] `GarageView` — use `api.vehicles` (currently uses `DemoDataSource`)
- [ ] `BookingView` — call `api.createBooking()` with selected vehicle/address/service
- [ ] `TyreShopView` — use `api.tyres` + filter by brand/size
- [ ] `HistoryView` — use `api.bookings` filtered by status

### Medium Priority TODO
- [ ] `TrackingView` — poll `APIService.trackMechanic(bookingId:)` every 10s
- [ ] `ProfileView` — display `api.currentUser` + manage addresses via API
- [ ] `AddAddressView` — call `api.addAddress()`
- [ ] Error state UI — show inline error messages from `api.errorMessage`
- [ ] Loading skeletons while `api.isLoading` is true
- [ ] Token persistence in Keychain instead of UserDefaults
- [ ] Unit tests for APIRepository mapping functions

### Known Issues
- Most views still read from `DemoDataSource.shared` — real API data is fetched but not yet displayed in all views.
- `OtpView` environment object injection: must be passed from `LoginView` via `NavigationDestination` — currently works because `LoginView` is the navigation root that holds `@EnvironmentObject var api`.
- `BookingView` uses static demo data for vehicle/service/address pickers.

---

## Coding Conventions

- **File naming:** `FeatureView.swift` + optional `FeatureViewModel.swift` for complex screens
- **DTO fields:** match API JSON exactly using `CodingKeys` (`snake_case`)
- **Domain fields:** `camelCase` Swift naming
- **Async:** all API calls use `async/await` inside `Task { }` blocks in view `.onAppear` or button actions
- **State:** `@Published` in `APIRepository`, read in views via `@EnvironmentObject var api`
- **Error handling:** set `api.errorMessage` — never crash on network errors

---

## For AI Assistants

If you are an AI resuming work on this project, read this section first.

### Project orientation
- Entry point: `TyreWalaApp.swift` — start here to understand routing
- All networking: `Network/` folder (4 files, read all of them first)
- All domain types: `Models/Models.swift`
- Real API base URL: `https://api.tyreadda.com/api/` (set in `APIClient.swift`)
- Token stored in `UserDefaults` key `"access_token"` via `APIClient.saveToken()`
- Login state: `AppStorage("isLoggedIn")` in `TyreWalaApp.swift` and `OtpView.swift`

### Most important files
1. `Network/APIClient.swift` — networking engine, error handling
2. `Network/APIModels.swift` — all DTOs (source of truth for API shape)
3. `Network/APIService.swift` — all endpoint calls
4. `Network/APIRepository.swift` — app state store + DTO→domain mapping
5. `Models/Models.swift` — domain models used by all views

### Patterns to follow
- All API calls go through `APIService` static methods → `APIClient.get/post/patch/delete`
- DTO→domain mapping lives in `extension XxxResponse { func toDomain() }` inside `APIRepository.swift`
- Views get data from `@EnvironmentObject var api: APIRepository` — never call `APIService` directly from a view
- To add a new endpoint: add static method to `APIService`, add `@Published` var + method to `APIRepository`, call from view

### How to wire a view to real API data
1. Add `@EnvironmentObject var api: APIRepository` to the view
2. Call the relevant `api.loadXxx()` in `.onAppear { Task { await api.loadXxx() } }`
3. Replace `DemoDataSource.shared.xxx` with `api.xxx` in the view body
4. Handle `api.isLoading` with a loading indicator
5. Handle `api.errorMessage` with an error view

---

## License

Private / Proprietary — TyreAdda © 2024
