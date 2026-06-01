# TyreAdda iOS — AI Assistant Guide

This file tells AI assistants (Claude, Copilot, etc.) everything needed to continue development on this project without prior context.

## What this project is

TyreAdda iOS is a SwiftUI app for on-demand home tyre services (puncture repair, wheel balancing, tyre replacement, etc.) in India. Users book a mechanic who comes to their location.

- **Language:** Swift 5.9
- **UI:** SwiftUI (dark glass-morphism theme, iOS 17+)
- **Architecture:** MVVM with `@EnvironmentObject` for shared state
- **API base:** `https://api.tyreadda.com/api/`
- **Project file:** `TyreWala.xcodeproj`

## Current state (as of last update)

**What works end-to-end:**
- Full UI for all screens (Onboarding, Auth, Home, Garage, Booking, Shop, Tracking, History, Profile)
- Complete networking layer (`APIClient`, `APIService`, `APIRepository`) connected to live API
- OTP authentication flow is fully wired to real API
- `loadAll()` fetches all data on login

**What is NOT done yet:**
1. Most views still display `DemoDataSource` data instead of `APIRepository` data
2. `BookingView` does not call `api.createBooking()` yet
3. `TrackingView` does not poll the track endpoint
4. `ProfileView` does not display live user/wallet data
5. Addresses are not managed through the API in `ProfileView`

## Project structure (quick reference)

```
TyreWala/
├── TyreWalaApp.swift           ← @main, routing (Onboarding → Login → MainTab)
├── Models/Models.swift         ← all domain models (pure Swift structs)
├── Data/DemoDataSource.swift   ← static demo data for previews/fallback
├── Network/
│   ├── APIClient.swift         ← URLSession engine, Bearer auth, APIError enum
│   ├── APIModels.swift         ← all Codable request/response DTOs
│   ├── APIService.swift        ← static async methods, one per endpoint
│   └── APIRepository.swift     ← @MainActor ObservableObject, app state + DTO→domain
├── Theme/AppTheme.swift        ← Color, gradients, typography
└── Views/                      ← feature views (see project structure in README)
```

## Critical files to read first

1. `Network/APIClient.swift` — understand `APIError`, token management, get/post/patch/delete
2. `Network/APIModels.swift` — all DTOs (source of truth for API shape)
3. `Network/APIService.swift` — every endpoint as a static method
4. `Network/APIRepository.swift` — `@Published` state + DTO→domain extension methods
5. `TyreWalaApp.swift` — routing logic and environment object injection

## Key patterns

### Calling the API from a view
```swift
struct MyView: View {
    @EnvironmentObject var api: APIRepository

    var body: some View {
        List(api.vehicles) { vehicle in ... }
        .onAppear {
            Task { await api.loadVehicles() }
        }
    }
}
```

### Adding a new API method
1. Add DTO to `APIModels.swift` (Codable struct with snake_case CodingKeys if needed)
2. Add static method to `APIService.swift`:
   ```swift
   static func doSomething(id: Int) async throws -> SomeResponse {
       return try await client.get("endpoint/\(id)")
   }
   ```
3. Add `@Published` var and method to `APIRepository.swift`:
   ```swift
   @Published var things: [Thing] = []

   func loadThings() async {
       do {
           let dtos = try await APIService.doSomething(id: 1)
           things = dtos.map { $0.toDomain() }
       } catch {
           errorMessage = error.localizedDescription
       }
   }
   ```
4. Call from view: `Task { await api.loadThings() }`

### DTO → Domain mapping
All mappings live as extension methods at the bottom of `APIRepository.swift`:
```swift
extension VehicleResponse {
    func toDomain() -> Vehicle {
        Vehicle(id: id.description, ...)   // Int → String
    }
}
```

### Error handling pattern
```swift
if let error = api.errorMessage {
    Text(error).foregroundColor(.errorRed)
}
```

### Loading indicator
```swift
if api.isLoading {
    ProgressView()
} else {
    // content
}
```

## API facts (do not change these)

- Base URL: `https://api.tyreadda.com/api/` — set in `APIClient.swift`
- Auth: Bearer token from `UserDefaults["access_token"]` — injected in every request
- All IDs are `Int` in JSON — convert to `String` via `.description` in `toDomain()`
- `GET bookings/active` returns 404 when no active booking — catch `APIError.notFound`, return `nil`
- `send-otp` may return `otp` field in body (dev/MVP mode) — nil in production (SMS)
- No `refresh_token` — 401 auto-clears token, user must re-login
- No `{success, data, message}` wrapper — direct JSON bodies

## How to wire a view to real API data (step by step)

1. Add `@EnvironmentObject var api: APIRepository` to the view struct
2. Remove `@StateObject var demo = DemoDataSource.shared` or any local demo usage
3. Replace `demo.vehicles` → `api.vehicles`, `demo.bookings` → `api.bookings`, etc.
4. Add `.onAppear { Task { await api.loadVehicles() } }` (or whichever load method)
5. Wrap content in `if api.isLoading { ProgressView() } else { ... }`
6. Show errors: `if let error = api.errorMessage { Text(error) }`

**Views that need this treatment (in priority order):**
1. `GarageView` — use `api.vehicles` + `api.addVehicle()`
2. `HomeView` — use `api.bookings` for active booking + `api.services` for service grid
3. `BookingView` — use `api.vehicles`, `api.addresses`, `api.services`; call `api.createBooking()`
4. `TyreShopView` — use `api.tyres` + `api.loadTyres(brand:size:)`
5. `HistoryView` — use `api.bookings`
6. `ProfileView` — use `api.currentUser` + `api.walletBalance`

## Login / auth flow details

1. `LoginView` — user enters 10-digit phone number, taps "Send OTP"
   - calls `api.sendOtp(phone:)` async
   - `sessionToken` = OTP from response body (non-empty in dev mode)
   - navigates to `OtpView(phoneNumber:sessionToken:)`

2. `OtpView` — user enters 6 digits
   - calls `api.verifyOtp(phone:otp:)` async
   - on success: `isLoggedIn = true` → `TyreWalaApp` switches to `MainTabView`
   - on failure: shows `api.errorMessage`

3. `TyreWalaApp` — on `MainTabView` appear: `await api.loadAll()` fetches everything concurrently

4. Sign out: `api.signOut()` clears token + resets state → `isLoggedIn = false`

## Token management

- Saved: `APIClient.shared.saveToken(token)` → `UserDefaults["access_token"]`
- Read: `APIClient.shared.isLoggedIn` → `UserDefaults["access_token"] != nil`
- Cleared: `APIClient.shared.clearToken()` (called on sign out and on 401)
- **TODO:** Move to Keychain for production security

## Glass-morphism theme (AppTheme.swift)

Key named colors: `primaryOrange`, `purpleAccent`, `textPrimary`, `textSecondary`, `textHint`, `glassSurface`, `glassBorder`, `errorRed`, `amberAccent`

Key modifiers: `.glassCard()` (background + border + corner radius), `LinearGradient.appBackground`, `LinearGradient.orangePurple`

## Next concrete tasks (in priority order)

1. **Wire `GarageView`** to `api.vehicles`:
   - Replace `DemoDataSource` vehicle list with `api.vehicles`
   - Add `AddVehicleView` form → `api.addVehicle(make:model:year:vehicleType:registrationNumber:tyreSize:)`

2. **Wire `BookingView`** to real data + booking creation:
   - Use `api.vehicles` for vehicle picker
   - Use `api.addresses` for address picker
   - Use `api.services` for service picker
   - On confirm: `api.createBooking(vehicleId:serviceType:scheduledAt:addressId:paymentMethod:notes:)`

3. **Wire `HomeView`** to real data:
   - Active booking card from `api.bookings.first { $0.status == .inProgress || $0.status == .confirmed }`
   - Service grid from `api.services`

4. **Add polling to `TrackingView`**:
   - `Timer.scheduledTimer(withTimeInterval: 10, repeats: true)` calling `APIService.trackMechanic(bookingId:)`
   - Update displayed mechanic location

5. **Move token to Keychain** (security improvement):
   - Create `KeychainHelper` wrapper
   - Replace `UserDefaults["access_token"]` in `APIClient.swift`
