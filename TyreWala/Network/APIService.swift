import Foundation

// MARK: - APIService
// All API calls as static async methods, grouped by feature.

class APIService {

    private static let client = APIClient.shared

    // MARK: - Auth

    static func sendOtp(phone: String) async throws -> SendOtpResponse {
        return try await client.post("auth/send-otp", body: SendOtpRequest(phone_number: phone))
    }

    static func verifyOtp(phone: String, otp: String) async throws -> TokenResponse {
        return try await client.post("auth/verify-otp", body: VerifyOtpRequest(phone_number: phone, otp: otp))
    }

    // MARK: - User

    static func getProfile() async throws -> UserProfileResponse {
        return try await client.get("users/me")
    }

    static func getWallet() async throws -> WalletResponse {
        return try await client.get("users/me/wallet")
    }

    // MARK: - Vehicles

    static func getVehicles() async throws -> [VehicleResponse] {
        return try await client.get("users/me/vehicles/")
    }

    static func addVehicle(make: String, model: String, year: Int, vehicleType: String,
                           registrationNumber: String?, tyreSize: String?) async throws -> VehicleResponse {
        let req = VehicleCreateRequest(make: make, model: model, year: year, vehicle_type: vehicleType,
                                       registration_number: registrationNumber?.isEmpty == false ? registrationNumber : nil,
                                       tyre_size: tyreSize?.isEmpty == false ? tyreSize : nil)
        return try await client.post("users/me/vehicles/", body: req)
    }

    static func getTyreHealth(vehicleId: Int) async throws -> TyreHealthResponse {
        return try await client.get("users/me/vehicles/\(vehicleId)/tyre-health")
    }

    // MARK: - Addresses

    static func getAddresses() async throws -> [AddressResponse] {
        return try await client.get("users/me/addresses/")
    }

    static func addAddress(label: String, line1: String, line2: String?, city: String,
                           state: String?, pincode: String, isDefault: Bool) async throws -> AddressResponse {
        let req = AddressCreateRequest(label: label, line1: line1, line2: line2,
                                       city: city, state: state, pincode: pincode,
                                       country: "India", is_default: isDefault)
        return try await client.post("users/me/addresses/", body: req)
    }

    static func deleteAddress(id: Int) async throws {
        try await client.delete("users/me/addresses/\(id)")
    }

    // MARK: - Services

    static func getServices() async throws -> [ServiceCatalogueResponse] {
        return try await client.get("services")
    }

    // MARK: - Bookings

    static func createBooking(vehicleId: Int?, serviceType: String, scheduledAt: String,
                              addressId: Int?, paymentMethod: String, notes: String?) async throws -> BookingResponse {
        let req = BookingCreateRequest(vehicle_id: vehicleId, service_id: nil,
                                       service_type: serviceType, scheduled_at: scheduledAt,
                                       address_id: addressId, payment_method: paymentMethod, notes: notes)
        return try await client.post("bookings", body: req)
    }

    static func getBookings(page: Int = 1, limit: Int = 20) async throws -> BookingListResponse {
        return try await client.get("bookings?page=\(page)&limit=\(limit)")
    }

    static func getActiveBooking() async throws -> BookingResponse? {
        do {
            return try await client.get("bookings/active")
        } catch APIError.notFound {
            return nil
        }
    }

    static func getBooking(id: Int) async throws -> BookingResponse {
        return try await client.get("bookings/\(id)")
    }

    static func cancelBooking(id: Int, reason: String?) async throws -> BookingResponse {
        return try await client.post("bookings/\(id)/cancel", body: CancelBookingRequest(reason: reason))
    }

    static func trackMechanic(bookingId: Int) async throws -> MechanicTrackResponse {
        return try await client.get("bookings/\(bookingId)/track")
    }

    // MARK: - Tyre Shop

    static func getTyres(brand: String? = nil, size: String? = nil, search: String? = nil) async throws -> [TyreProductResponse] {
        var params: [String] = []
        if let b = brand { params.append("brand=\(b.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? b)") }
        if let s = size { params.append("size=\(s.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? s)") }
        if let q = search { params.append("search=\(q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? q)") }
        let query = params.isEmpty ? "" : "?\(params.joined(separator: "&"))"
        return try await client.get("shop/tyres\(query)")
    }

    static func searchCompatibleTyres(tyreSize: String) async throws -> [TyreProductResponse] {
        let encoded = tyreSize.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? tyreSize
        return try await client.get("shop/tyres/search?size=\(encoded)")
    }
}
