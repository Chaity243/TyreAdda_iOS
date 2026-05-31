import Foundation
import Combine

// MARK: - APIRepository
// Converts API DTOs to domain models (Models.swift) and publishes them.
// Views can switch between DemoDataSource and APIRepository at runtime.

@MainActor
class APIRepository: ObservableObject {
    static let shared = APIRepository()
    private init() {}

    @Published var currentUser: User? = nil
    @Published var vehicles: [Vehicle] = []
    @Published var addresses: [Address] = []
    @Published var bookings: [Booking] = []
    @Published var services: [TyreService] = []
    @Published var tyres: [Tyre] = []
    @Published var walletBalance: Double = 0.0
    @Published var isLoading = false
    @Published var errorMessage: String? = nil

    // MARK: - Auth

    func sendOtp(phone: String) async -> String? {
        do {
            let resp = try await APIService.sendOtp(phone: phone)
            return resp.otp  // nil in production (SMS); non-nil in MVP mode
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    func verifyOtp(phone: String, otp: String) async -> Bool {
        do {
            let token = try await APIService.verifyOtp(phone: phone, otp: otp)
            APIClient.shared.saveToken(token.access_token)
            await loadProfile()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func signOut() {
        APIClient.shared.clearToken()
        currentUser = nil
        vehicles = []
        addresses = []
        bookings = []
        UserDefaults.standard.set(false, forKey: "isLoggedIn")
    }

    // MARK: - Profile

    func loadProfile() async {
        do {
            let dto = try await APIService.getProfile()
            currentUser = dto.toDomain()
            UserDefaults.standard.set(dto.id.description, forKey: "user_id")
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadWallet() async {
        do {
            let resp = try await APIService.getWallet()
            walletBalance = resp.balance
        } catch { }
    }

    // MARK: - Vehicles

    func loadVehicles() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let dtos = try await APIService.getVehicles()
            vehicles = dtos.map { $0.toDomain() }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addVehicle(make: String, model: String, year: Int, vehicleType: VehicleType,
                    registrationNumber: String, tyreSize: String) async -> Bool {
        do {
            let dto = try await APIService.addVehicle(make: make, model: model, year: year,
                                                       vehicleType: vehicleType.rawValue,
                                                       registrationNumber: registrationNumber,
                                                       tyreSize: tyreSize)
            vehicles.insert(dto.toDomain(), at: 0)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Addresses

    func loadAddresses() async {
        do {
            let dtos = try await APIService.getAddresses()
            addresses = dtos.map { $0.toDomain() }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addAddress(label: String, line1: String, line2: String?, city: String,
                    state: String?, pincode: String, isDefault: Bool) async -> Bool {
        do {
            let dto = try await APIService.addAddress(label: label, line1: line1, line2: line2,
                                                       city: city, state: state, pincode: pincode,
                                                       isDefault: isDefault)
            addresses.insert(dto.toDomain(), at: 0)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Services

    func loadServices() async {
        do {
            let dtos = try await APIService.getServices()
            services = dtos.map { $0.toDomain() }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Bookings

    func loadBookings() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let resp = try await APIService.getBookings()
            bookings = resp.bookings.map { $0.toDomain() }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func createBooking(vehicleId: String?, serviceType: ServiceType, scheduledAt: Date,
                       addressId: String?, paymentMethod: PaymentMethod, notes: String?) async -> Bool {
        let iso = ISO8601DateFormatter().string(from: scheduledAt)
        do {
            let dto = try await APIService.createBooking(
                vehicleId: vehicleId.flatMap { Int($0) },
                serviceType: serviceType.rawValue,
                scheduledAt: iso,
                addressId: addressId.flatMap { Int($0) },
                paymentMethod: paymentMethod.rawValue,
                notes: notes
            )
            bookings.insert(dto.toDomain(), at: 0)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func cancelBooking(id: String, reason: String?) async -> Bool {
        guard let intId = Int(id) else { return false }
        do {
            let dto = try await APIService.cancelBooking(id: intId, reason: reason)
            if let idx = bookings.firstIndex(where: { $0.id == id }) {
                bookings[idx] = dto.toDomain()
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Tyres

    func loadTyres(brand: String? = nil, size: String? = nil) async {
        do {
            let dtos = try await APIService.getTyres(brand: brand, size: size)
            tyres = dtos.map { $0.toDomain() }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Load everything on app launch

    func loadAll() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.loadProfile() }
            group.addTask { await self.loadVehicles() }
            group.addTask { await self.loadAddresses() }
            group.addTask { await self.loadBookings() }
            group.addTask { await self.loadServices() }
            group.addTask { await self.loadWallet() }
        }
    }
}

// MARK: - DTO → Domain mappings

extension UserProfileResponse {
    func toDomain() -> User {
        User(
            id: id.description,
            name: fullName,
            phone: phone ?? "",
            email: email,
            walletBalance: 0,
            referralCode: "",
            createdAt: ISO8601DateFormatter().date(from: created_at ?? "") ?? Date()
        )
    }
}

extension VehicleResponse {
    func toDomain() -> Vehicle {
        Vehicle(
            id: id.description,
            nickname: "\(year) \(make) \(model)",
            make: make,
            model: model,
            year: year,
            registrationNumber: registration_number ?? "",
            vehicleType: VehicleType(rawValue: vehicle_type.uppercased()) ?? .car,
            tyreSize: tyre_size ?? "",
            tyreHealth: TyreHealth(
                frontLeft: tyre_health_fl ?? 80,
                frontRight: tyre_health_fr ?? 80,
                rearLeft: tyre_health_rl ?? 80,
                rearRight: tyre_health_rr ?? 80,
                lastCheckedAt: ISO8601DateFormatter().date(from: created_at ?? "") ?? Date()
            )
        )
    }
}

extension AddressResponse {
    func toDomain() -> Address {
        Address(
            id: id.description,
            label: label,
            line1: line1,
            line2: line2,
            city: city,
            state: state,
            pincode: pincode,
            isDefault: is_default ?? false
        )
    }
}

extension ServiceCatalogueResponse {
    func toDomain() -> TyreService {
        TyreService(
            id: id.description,
            name: name,
            description: description ?? "",
            basePrice: base_price,
            estimatedDurationMinutes: duration_minutes ?? 30,
            serviceType: ServiceType(rawValue: service_type.uppercased()) ?? .punctureRepair,
            availableForVehicleTypes: (vehicle_types ?? [])
                .compactMap { VehicleType(rawValue: $0.uppercased()) }
        )
    }
}

extension BookingResponse {
    func toDomain() -> Booking {
        let iso = ISO8601DateFormatter()
        return Booking(
            id: id.description,
            vehicle: Vehicle(id: vehicle_id?.description ?? "", nickname: "Vehicle",
                             make: "", model: "", year: 0, registrationNumber: "",
                             vehicleType: .car, tyreSize: "",
                             tyreHealth: TyreHealth(frontLeft: 80, frontRight: 80,
                                                    rearLeft: 80, rearRight: 80,
                                                    lastCheckedAt: Date())),
            service: TyreService(id: service_id?.description ?? "",
                                  name: ServiceType(rawValue: service_type.uppercased())?.displayName ?? service_type,
                                  description: "",
                                  basePrice: total_amount,
                                  estimatedDurationMinutes: 30,
                                  serviceType: ServiceType(rawValue: service_type.uppercased()) ?? .punctureRepair,
                                  availableForVehicleTypes: VehicleType.allCases),
            mechanic: mechanic_name.map { name in
                Mechanic(id: "m", name: name, phone: "",
                         rating: mechanic_rating ?? 0,
                         completedJobs: 0, latitude: 0, longitude: 0,
                         vehicleNumber: "", isVerified: true)
            },
            scheduledAt: iso.date(from: scheduled_at) ?? Date(),
            address: Address(id: address_id?.description ?? "", label: "Address",
                             line1: "", line2: nil, city: "", state: nil, pincode: "", isDefault: false),
            status: BookingStatus(rawValue: status.uppercased().replacingOccurrences(of: " ", with: "_")) ?? .pending,
            totalAmount: total_amount,
            paymentMethod: PaymentMethod(rawValue: payment_method.uppercased()) ?? .cash,
            notes: notes,
            createdAt: iso.date(from: created_at) ?? Date()
        )
    }
}

extension TyreProductResponse {
    func toDomain() -> Tyre {
        Tyre(
            id: id.description,
            name: name,
            brand: brand?.name ?? "Unknown",
            size: size,
            price: discounted_price ?? price,
            originalPrice: discounted_price != nil ? price : nil,
            rating: rating ?? 0,
            reviewCount: review_count ?? 0,
            warrantyKm: "\((warranty_months ?? 0) * 2000) km",
            tyreType: tyre_type ?? "Tubeless Radial",
            loadIndex: "\(load_index ?? 0)",
            speedRating: speed_rating ?? "",
            compatibleVehicles: [],
            features: [
                tyre_type.map { "Type: \($0)" },
                speed_rating.map { "Speed: \($0)" },
                warranty_months.map { "Warranty: \($0) months" }
            ].compactMap { $0 },
            isAvailable: (is_active ?? true) && (stock ?? 1) > 0
        )
    }
}
