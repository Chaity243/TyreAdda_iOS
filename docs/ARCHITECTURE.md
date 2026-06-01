# Architecture — TyreAdda iOS

## Overview

TyreAdda iOS uses **SwiftUI + MVVM** with a centralised **ObservableObject** (`APIRepository`) as the app's single state store, injected as an environment object.

```
┌──────────────────────────────────────────────────┐
│  View Layer  (SwiftUI Composables)                │
│  ─ Feature views, components, navigation         │
│  ─ Read from @EnvironmentObject APIRepository    │
└──────────────────────────┬───────────────────────┘
                           │ Task { await api.loadXxx() }
┌──────────────────────────▼───────────────────────┐
│  APIRepository  (@MainActor ObservableObject)     │
│  ─ @Published state: vehicles, bookings, etc.    │
│  ─ DTO → Domain model mapping                    │
└──────────────────────────┬───────────────────────┘
                           │ async throws
┌──────────────────────────▼───────────────────────┐
│  APIService  (static async methods)              │
│  ─ One method per API endpoint                   │
└──────────────────────────┬───────────────────────┘
                           │ async throws
┌──────────────────────────▼───────────────────────┐
│  APIClient  (URLSession engine)                  │
│  ─ Bearer token injection                        │
│  ─ JSON decoding                                 │
│  ─ APIError mapping                              │
└──────────────────────────────────────────────────┘
```

## Data flow

```
User taps button
    │
    ▼
SwiftUI View
    │ Task { await api.createBooking(...) }
    ▼
APIRepository.createBooking(...)    ← @MainActor ensures main thread
    │ try await APIService.createBooking(...)
    ▼
APIService.createBooking(...)       ← static async method
    │ try await client.post("bookings", body: req)
    ▼
APIClient.post(...)                 ← URLSession.data(for:)
    │ decodes BookingResponse
    ▼
APIRepository receives BookingResponse
    │ bookings.insert(dto.toDomain(), at: 0)
    ▼
@Published var bookings updated     ← triggers SwiftUI re-render
    ▼
View re-renders with new booking
```

## Routing (TyreWalaApp.swift)

```swift
Group {
    if !hasSeenOnboarding {
        OnboardingView()
    } else if !isLoggedIn {
        LoginView().environmentObject(api)
    } else {
        MainTabView()
            .environmentObject(demo)
            .environmentObject(api)
            .task { await api.loadAll() }
    }
}
```

Both `hasSeenOnboarding` and `isLoggedIn` are `@AppStorage` — they persist to `UserDefaults` and are shared across the entire app.

## APIClient

`APIClient.swift` — URLSession wrapper with 4 methods:

```swift
func get<T: Decodable>(_ path: String) async throws -> T
func post<B: Encodable, T: Decodable>(_ path: String, body: B) async throws -> T
func patch<B: Encodable, T: Decodable>(_ path: String, body: B) async throws -> T
func delete(_ path: String) async throws
```

Each method:
1. Builds `URLRequest` with `baseURL + path`
2. Sets `Content-Type: application/json`
3. Injects `Authorization: Bearer <token>` from `UserDefaults["access_token"]`
4. Calls `URLSession.shared.data(for: request)`
5. Checks HTTP status code → throws `APIError` on 4xx/5xx
6. Decodes JSON into `T` using `JSONDecoder`

**APIError enum:**
```swift
enum APIError: Error {
    case noInternet
    case unauthorized      // 401 → auto-calls clearToken()
    case notFound          // 404
    case serverError(Int)  // other 4xx/5xx
    case decodingError     // JSON decode failure
    case unknown
}
```

## APIRepository

`APIRepository.swift` is annotated `@MainActor` so all `@Published` mutations happen on the main thread, making SwiftUI state updates safe.

```swift
@MainActor
class APIRepository: ObservableObject {
    static let shared = APIRepository()

    @Published var currentUser: User?
    @Published var vehicles: [Vehicle] = []
    @Published var bookings: [Booking] = []
    @Published var services: [TyreService] = []
    @Published var tyres: [Tyre] = []
    @Published var addresses: [Address] = []
    @Published var walletBalance: Double = 0.0
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
}
```

DTO → Domain mapping lives as extension methods at the bottom of this file:
```swift
extension VehicleResponse {
    func toDomain() -> Vehicle { ... }
}
```

## Models.swift

All domain models are pure Swift `struct` with no network dependencies. They are used by all views. The domain model fields intentionally differ from DTO fields:
- IDs: `Int` in DTOs → `String` in domain (`.description`)
- Nested objects: `BookingResponse` has only IDs; `Booking` domain model has embedded `Vehicle`, `TyreService`, `Address` (populated from separate API calls or set to stubs)

## DemoDataSource

`Data/DemoDataSource.swift` — provides static hardcoded data for:
- Xcode Previews
- Screens not yet wired to real API

Views currently using `DemoDataSource` should be migrated to use `APIRepository` (see `CLAUDE.md` for the list).

## Navigation

Handled by SwiftUI's native `NavigationStack` + `TabView`:

```swift
// App root — conditional routing
TyreWalaApp: hasSeenOnboarding → isLoggedIn → MainTabView

// Tab navigation
MainTabView: Home | Book | Garage | Shop | Profile tabs

// Push navigation
NavigationStack { ... }
    .navigationDestination(isPresented: $showDetail) { DetailView() }
```

## Token Storage

- `APIClient.saveToken(_ token: String)` → `UserDefaults.standard.set(token, forKey: "access_token")`
- `APIClient.clearToken()` → removes key from UserDefaults
- **TODO:** Replace UserDefaults with Keychain for production security

## Concurrency

All API calls use Swift's structured concurrency (`async/await`). Views call API methods inside `Task { }` blocks:

```swift
.onAppear {
    Task { await api.loadVehicles() }
}
```

`loadAll()` uses `withTaskGroup` to fire all data loads in parallel:
```swift
func loadAll() async {
    await withTaskGroup(of: Void.self) { group in
        group.addTask { await self.loadProfile() }
        group.addTask { await self.loadVehicles() }
        // ...
    }
}
```
