# API Reference — TyreAdda iOS

**Base URL:** `https://api.tyreadda.com/api/`
**Auth:** `Authorization: Bearer <access_token>` on all endpoints except auth
**Client:** `Network/APIClient.swift` — handles auth injection, decoding, error mapping

---

## Authentication

### Send OTP
```
APIService.sendOtp(phone: "9876543210")
POST auth/send-otp
{ "phone_number": "9876543210" }

→ SendOtpResponse { message, otp? }
// otp field is non-nil in dev/MVP mode; nil in production (arrives via SMS)
```

### Verify OTP
```
APIService.verifyOtp(phone: "9876543210", otp: "123456")
POST auth/verify-otp
{ "phone_number": "9876543210", "otp": "123456" }

→ TokenResponse { access_token, token_type, expires_in }
// access_token saved via APIClient.saveToken()
```

---

## User

### Get Profile
```
APIService.getProfile()
GET users/me
→ UserProfileResponse { id:Int, email, first_name, last_name, phone, city, state, postal_code, created_at }

Computed: fullName = "\(first_name ?? "") \(last_name ?? "")".trimmingCharacters(in: .whitespaces)
```

### Get Wallet
```
APIService.getWallet()
GET users/me/wallet
→ WalletResponse { balance: Double }
```

---

## Vehicles

### List Vehicles
```
APIService.getVehicles()
GET users/me/vehicles/
→ [VehicleResponse]
```

### Add Vehicle
```
APIService.addVehicle(make:model:year:vehicleType:registrationNumber:tyreSize:)
POST users/me/vehicles/
{
  "make": "Maruti", "model": "Swift", "year": 2022,
  "vehicle_type": "car", "registration_number": "MH01AB1234", "tyre_size": "185/65 R15"
}
→ VehicleResponse
```

### Get Tyre Health
```
APIService.getTyreHealth(vehicleId: 5)
GET users/me/vehicles/5/tyre-health
→ TyreHealthResponse { front_left, front_right, rear_left, rear_right }
```

---

## Addresses

### List Addresses
```
APIService.getAddresses()
GET users/me/addresses/
→ [AddressResponse]
```

### Add Address
```
APIService.addAddress(label:line1:line2:city:state:pincode:isDefault:)
POST users/me/addresses/
→ AddressResponse
```

### Delete Address
```
APIService.deleteAddress(id: 3)
DELETE users/me/addresses/3
→ (no response body)
```

---

## Services

### List Service Catalogue
```
APIService.getServices()
GET services
→ [ServiceCatalogueResponse { id, name, description?, service_type, base_price, vehicle_types?, duration_minutes? }]
```

---

## Bookings

### Create Booking
```
APIService.createBooking(vehicleId:serviceType:scheduledAt:addressId:paymentMethod:notes:)
POST bookings
{
  "vehicle_id": 5, "service_type": "PUNCTURE_REPAIR",
  "scheduled_at": "2024-02-01T10:00:00Z",
  "address_id": 3, "payment_method": "CASH", "notes": null
}
→ BookingResponse
```

### List Bookings
```
APIService.getBookings(page:limit:)
GET bookings?page=1&limit=20
→ BookingListResponse { bookings: [BookingResponse], total: Int }
```

### Get Active Booking
```
APIService.getActiveBooking()
GET bookings/active
→ BookingResponse?    // nil if no active booking (404 handled gracefully)
```

### Cancel Booking
```
APIService.cancelBooking(id: 101, reason: "Changed plans")
POST bookings/101/cancel
→ BookingResponse (status = "CANCELLED")
```

### Track Mechanic
```
APIService.trackMechanic(bookingId: 101)
GET bookings/101/track
→ MechanicTrackResponse { name, rating, current_location: LocationResponse? }
```

---

## Tyre Shop

### List Tyres
```
APIService.getTyres(brand: "MRF", size: "185/65 R15")
GET shop/tyres?brand=MRF&size=185%2F65+R15
→ [TyreProductResponse]
```

### Search by Tyre Size
```
APIService.searchCompatibleTyres(tyreSize: "185/65 R15")
GET shop/tyres/search?size=185%2F65+R15
→ [TyreProductResponse]
```

---

## DTO → Domain Mapping (APIRepository.swift)

All mappings live as `extension XxxResponse { func toDomain() -> DomainType }` at the bottom of `APIRepository.swift`.

Key conversion: all `id: Int` fields → `id.description` (String) in domain models.

| DTO | Domain Model | Key transformations |
|---|---|---|
| `UserProfileResponse` | `User` | `fullName` computed, `id.description` |
| `VehicleResponse` | `Vehicle` | `id.description`, flat tyre health fields → `TyreHealth` |
| `AddressResponse` | `Address` | `id.description`, `is_default → isDefault` |
| `ServiceCatalogueResponse` | `TyreService` | `id.description`, `ServiceType` enum from string |
| `BookingResponse` | `Booking` | `id.description`, embedded stub Vehicle/Address/TyreService |
| `TyreProductResponse` | `Tyre` | `id.description`, `brand?.name`, `discounted_price` |

---

## Error Handling (APIClient.swift)

```swift
enum APIError: Error {
    case noInternet        // URLError.notConnectedToInternet
    case unauthorized      // HTTP 401 → APIClient.clearToken() called automatically
    case notFound          // HTTP 404
    case serverError(Int)  // HTTP 4xx/5xx other
    case decodingError     // JSONDecoder failure
    case unknown
}
```

In `APIRepository`, errors are caught and set on `errorMessage: String?`:
```swift
} catch {
    errorMessage = error.localizedDescription
}
```
