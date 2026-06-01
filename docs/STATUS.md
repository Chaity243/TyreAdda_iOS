# Development Status — TyreAdda iOS

Last updated: 2024

## Completed

### Infrastructure
- [x] SwiftUI project targeting iOS 17.0+
- [x] Dark glass-morphism theme (`AppTheme.swift` — colors, gradients, typography)
- [x] Custom glass component library: `GlassCard`, `GlassButton`, `GlassTextField`, `GlassComponents`
- [x] Tab navigation (`MainTabView`) with 5 tabs
- [x] `NavigationStack`-based push navigation in all screens
- [x] `@AppStorage` persistence for `isLoggedIn` and `hasSeenOnboarding`

### Network Layer (fully implemented)
- [x] `APIClient.swift` — URLSession engine with Bearer auth, JSON decoding, `APIError` enum
- [x] `APIModels.swift` — all Codable DTOs for every endpoint (request + response)
- [x] `APIService.swift` — static async method for every API endpoint
- [x] `APIRepository.swift` — @MainActor ObservableObject, all @Published state, DTO→domain mapping, `loadAll()`

### Authentication
- [x] `LoginView` wired to `api.sendOtp(phone:)` — real API call
- [x] `OtpView` wired to `api.verifyOtp(phone:otp:)` — real API call
- [x] OTP hint displayed in amber (from API response, MVP mode)
- [x] Token saved on login, cleared on sign out
- [x] `isLoggedIn` flag switches view from auth to MainTabView
- [x] `loadAll()` called on MainTabView appear

### Screens (UI complete, most not yet connected to real API)
- [x] OnboardingView — 3-page onboarding, sets `hasSeenOnboarding`
- [x] LoginView — phone entry, OTP send
- [x] OtpView — 6-box OTP entry, countdown timer, resend
- [x] MainTabView — tab container
- [x] HomeView — active booking card, service grid, quick actions
- [x] BookingView — service picker, date/time, vehicle + address selectors
- [x] GarageView — vehicle cards with tyre health rings, add vehicle
- [x] TyreShopView — tyre cards with brand/size filter
- [x] TyreDetailView — tyre specs, add to cart button
- [x] TrackingView — mechanic status card with progress steps
- [x] HistoryView — active + past bookings list
- [x] ProfileView — user info, addresses, wallet, sign out
- [x] AddAddressView — address form

---

## In Progress / TODO

### High Priority

| Task | File | Notes |
|---|---|---|
| Wire `GarageView` to `api.vehicles` | `Views/Garage/GarageView.swift` | Replace `DemoDataSource` vehicle list |
| Wire `AddVehicleView` form to `api.addVehicle()` | `Views/Garage/GarageView.swift` | Form already built, needs API call |
| Wire `HomeView` to real data | `Views/Home/HomeView.swift` | Active booking + service list |
| Wire `BookingView` to `api.createBooking()` | `Views/Booking/BookingView.swift` | Full flow needed |
| Wire vehicle/address/service pickers in BookingView | `Views/Booking/BookingView.swift` | Use `api.vehicles`, `api.addresses`, `api.services` |
| Wire `HistoryView` to `api.bookings` | `Views/History/HistoryView.swift` | Filter by status |

### Medium Priority

| Task | File | Notes |
|---|---|---|
| Wire `TyreShopView` to `api.tyres` | `Views/Shop/TyreShopView.swift` | Brand/size filter via `api.loadTyres(brand:size:)` |
| Wire `ProfileView` to `api.currentUser` | `Views/Profile/ProfileView.swift` | Name, phone, email, wallet balance |
| Wire address management in ProfileView | `Views/Profile/ProfileView.swift` | List + delete via `api.addresses` |
| Wire `AddAddressView` to `api.addAddress()` | `Views/Address/AddAddressView.swift` | |
| Add polling to `TrackingView` | `Views/Tracking/TrackingView.swift` | `Timer` every 10s → `APIService.trackMechanic()` |
| Show `api.isLoading` loading states | All wired views | `ProgressView` while loading |
| Show `api.errorMessage` error states | All wired views | Alert or inline error text |

### Low Priority / Nice to have

| Task | Notes |
|---|---|
| Move token from UserDefaults to Keychain | Security improvement for production |
| Unit tests for APIRepository mapping funcs | Test each `toDomain()` extension |
| UI tests for auth flow | XCTest UI test |
| Cancel booking in BookingView/HistoryView | `api.cancelBooking(id:reason:)` |
| Tyre detail "Add to Cart" flow | Currently button only, no cart implementation |
| Live mechanic map in TrackingView | MapKit view with mechanic location pin |
| Razorpay / payment gateway integration | iOS Razorpay SDK |
| Push notifications | UNUserNotificationCenter + APN |

---

## Known Issues

1. **Most screens show DemoDataSource data** — The API layer is fully implemented but views are not yet reading from `APIRepository`. The `DemoDataSource` is still the primary data source in GarageView, HomeView, BookingView, TyreShopView, HistoryView, and ProfileView.

2. **BookingView has hardcoded demo vehicle/address** — The booking form currently uses static demo data for vehicle and address pickers. These need to be replaced with `api.vehicles` and `api.addresses`.

3. **OtpView @EnvironmentObject** — The `api` environment object must be passed through `NavigationDestination`. If you see a crash about missing environment object, check that `LoginView`'s parent provides `.environmentObject(api)`. Currently `TyreWalaApp.swift` provides it.

4. **No error UI** — Most views do not show `api.errorMessage`. Network errors are swallowed silently.

5. **No loading UI in most screens** — `api.isLoading` is published but most views don't observe it.

---

## File Change History (major changes)

| File | What changed |
|---|---|
| `Network/APIModels.swift` | New file — all DTOs matching real API |
| `Network/APIClient.swift` | New file — URLSession engine with typed error handling |
| `Network/APIService.swift` | New file — static endpoint methods |
| `Network/APIRepository.swift` | New file — @MainActor state store + DTO→domain mapping |
| `TyreWalaApp.swift` | Added `api` StateObject; wired environmentObject to Login + MainTab |
| `Views/Auth/LoginView.swift` | Added `@EnvironmentObject api`; wired sendOtp to real API |
| `Views/Auth/OtpView.swift` | Added `@EnvironmentObject api`; wired verifyOtp to real API; OTP hint in amber |
| `TyreWala.xcodeproj/project.pbxproj` | Added Network group with 4 new source files |
