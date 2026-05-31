import Foundation

// MARK: - Base URL

let API_BASE_URL = "https://api.tyreadda.com/api"

// MARK: - Auth

struct SendOtpRequest: Encodable {
    let phone_number: String
}

struct SendOtpResponse: Decodable {
    let message: String?
    let otp: String?         // MVP: OTP returned in response
}

struct VerifyOtpRequest: Encodable {
    let phone_number: String
    let otp: String
}

struct TokenResponse: Decodable {
    let access_token: String
    let token_type: String?
    let expires_in: Int?
}

// MARK: - User

struct UserProfileResponse: Decodable {
    let id: Int
    let email: String?
    let first_name: String?
    let last_name: String?
    let phone: String?
    let city: String?
    let state: String?
    let postal_code: String?
    let created_at: String?

    var fullName: String {
        [first_name, last_name].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
            .isEmpty ? (email ?? "User") :
        [first_name, last_name].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
    }
}

struct WalletResponse: Decodable {
    let balance: Double
    let transactions: [WalletTransactionResponse]?
}

struct WalletTransactionResponse: Decodable {
    let id: Int
    let amount: Double
    let type: String
    let description: String
    let created_at: String
}

// MARK: - Vehicles

struct VehicleResponse: Decodable {
    let id: Int
    let user_id: Int
    let make: String
    let model: String
    let year: Int
    let vehicle_type: String
    let registration_number: String?
    let tyre_size: String?
    let tyre_health_fl: Int?
    let tyre_health_fr: Int?
    let tyre_health_rl: Int?
    let tyre_health_rr: Int?
    let created_at: String?
}

struct VehicleCreateRequest: Encodable {
    let make: String
    let model: String
    let year: Int
    let vehicle_type: String
    let registration_number: String?
    let tyre_size: String?
}

struct TyreHealthResponse: Decodable {
    let front_left: Int
    let front_right: Int
    let rear_left: Int
    let rear_right: Int
}

// MARK: - Addresses

struct AddressResponse: Decodable {
    let id: Int
    let user_id: Int?
    let label: String
    let line1: String
    let line2: String?
    let city: String
    let state: String?
    let pincode: String
    let country: String?
    let is_default: Bool?
    let created_at: String?
}

struct AddressCreateRequest: Encodable {
    let label: String
    let line1: String
    let line2: String?
    let city: String
    let state: String?
    let pincode: String
    let country: String
    let is_default: Bool
}

// MARK: - Services

struct ServiceCatalogueResponse: Decodable {
    let id: Int
    let name: String
    let description: String?
    let service_type: String
    let base_price: Double
    let vehicle_types: [String]?
    let duration_minutes: Int?
}

// MARK: - Bookings

struct BookingCreateRequest: Encodable {
    let vehicle_id: Int?
    let service_id: Int?
    let service_type: String
    let scheduled_at: String
    let address_id: Int?
    let payment_method: String
    let notes: String?
}

struct BookingResponse: Decodable {
    let id: Int
    let booking_ref: String?
    let user_id: Int
    let vehicle_id: Int?
    let service_id: Int?
    let address_id: Int?
    let service_type: String
    let scheduled_at: String
    let status: String
    let payment_method: String
    let total_amount: Double
    let cancel_reason: String?
    let mechanic_name: String?
    let mechanic_rating: Double?
    let notes: String?
    let created_at: String
    let updated_at: String?
}

struct BookingListResponse: Decodable {
    let bookings: [BookingResponse]
    let total: Int
}

struct CancelBookingRequest: Encodable {
    let reason: String?
}

struct MechanicTrackResponse: Decodable {
    let name: String
    let rating: Double?
    let current_location: LocationResponse?
}

struct LocationResponse: Decodable {
    let lat: Double?
    let lng: Double?
    let latitude: Double?
    let longitude: Double?

    var resolvedLat: Double? { lat ?? latitude }
    var resolvedLng: Double? { lng ?? longitude }
}

// MARK: - Tyres / Shop

struct TyreProductResponse: Decodable {
    let id: Int
    let name: String
    let sku: String?
    let description: String?
    let brand_id: Int?
    let size: String
    let tyre_type: String?
    let pattern: String?
    let speed_rating: String?
    let load_index: Int?
    let price: Double
    let discounted_price: Double?
    let stock: Int?
    let warranty_months: Int?
    let image_url: String?
    let rating: Double?
    let review_count: Int?
    let is_active: Bool?
    let brand: BrandResponse?
}

struct BrandResponse: Decodable {
    let id: Int
    let name: String
    let logo_url: String?
}
