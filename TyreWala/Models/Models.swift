import Foundation

// MARK: - User

struct User: Identifiable, Codable {
    let id: String
    var name: String
    let phone: String
    var email: String?
    var walletBalance: Double
    let referralCode: String
    let createdAt: Date
}

// MARK: - Vehicle

struct Vehicle: Identifiable, Codable, Hashable {
    let id: String
    var nickname: String
    let make: String
    let model: String
    let year: Int
    let registrationNumber: String
    let vehicleType: VehicleType
    let tyreSize: String
    var tyreHealth: TyreHealth
}

enum VehicleType: String, Codable, CaseIterable {
    case car = "CAR"
    case bike = "BIKE"
    case scooty = "SCOOTY"
    case suv = "SUV"
    case auto = "AUTO"

    var displayName: String {
        switch self {
        case .car: return "Car"
        case .bike: return "Bike"
        case .scooty: return "Scooty"
        case .suv: return "SUV"
        case .auto: return "Auto"
        }
    }

    var emoji: String {
        switch self {
        case .car, .suv: return "🚗"
        case .bike, .scooty: return "🏍️"
        case .auto: return "🛺"
        }
    }
}

struct TyreHealth: Codable, Hashable {
    var frontLeft: Int
    var frontRight: Int
    var rearLeft: Int
    var rearRight: Int
    let lastCheckedAt: Date

    var averageHealth: Int { (frontLeft + frontRight + rearLeft + rearRight) / 4 }
    var hasCriticalTyre: Bool { [frontLeft, frontRight, rearLeft, rearRight].contains { $0 < 20 } }
}

// MARK: - Address

struct Address: Identifiable, Codable {
    let id: String
    var label: String
    var line1: String
    var line2: String?
    var city: String
    var state: String
    var pincode: String
    var isDefault: Bool

    var fullAddress: String {
        var parts = [line1]
        if let l2 = line2, !l2.isEmpty { parts.append(l2) }
        parts.append("\(city), \(state) \(pincode)")
        return parts.joined(separator: ", ")
    }

    var labelEmoji: String {
        switch label.lowercased() {
        case "home": return "🏠"
        case "office", "work": return "🏢"
        case "parents": return "👪"
        case "partner": return "🏡"
        default: return "📍"
        }
    }
}

// MARK: - TyreService

struct TyreService: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let description: String
    let basePrice: Double
    let estimatedDurationMinutes: Int
    let serviceType: ServiceType
    let availableForVehicleTypes: [VehicleType]
}

enum ServiceType: String, Codable, CaseIterable, Hashable {
    case punctureRepair = "PUNCTURE_REPAIR"
    case airFill = "AIR_FILL"
    case nitrogenFill = "NITROGEN_FILL"
    case tyreRotation = "TYRE_ROTATION"
    case wheelBalancing = "WHEEL_BALANCING"
    case wheelAlignment = "WHEEL_ALIGNMENT"
    case tyreReplacement = "TYRE_REPLACEMENT"
    case healthInspection = "HEALTH_INSPECTION"
    case tpmsCheck = "TPMS_CHECK"
    case valveReplacement = "VALVE_REPLACEMENT"

    var displayName: String {
        switch self {
        case .punctureRepair: return "Puncture Repair"
        case .airFill: return "Air Fill"
        case .nitrogenFill: return "Nitrogen Fill"
        case .tyreRotation: return "Tyre Rotation"
        case .wheelBalancing: return "Wheel Balancing"
        case .wheelAlignment: return "Wheel Alignment"
        case .tyreReplacement: return "Tyre Replacement"
        case .healthInspection: return "Health Check"
        case .tpmsCheck: return "TPMS Check"
        case .valveReplacement: return "Valve Replacement"
        }
    }

    var emoji: String {
        switch self {
        case .punctureRepair: return "🔧"
        case .airFill: return "💨"
        case .nitrogenFill: return "🔵"
        case .tyreRotation: return "🔄"
        case .wheelBalancing: return "⚙️"
        case .wheelAlignment: return "🎯"
        case .tyreReplacement: return "🔩"
        case .healthInspection: return "🩺"
        case .tpmsCheck: return "📡"
        case .valveReplacement: return "🔌"
        }
    }
}

enum PaymentMethod: String, Codable, CaseIterable {
    case upi = "UPI"
    case card = "CARD"
    case wallet = "WALLET"
    case cash = "CASH"

    var displayName: String {
        switch self {
        case .upi: return "UPI"
        case .card: return "Card"
        case .wallet: return "Wallet"
        case .cash: return "Cash"
        }
    }

    var emoji: String {
        switch self {
        case .upi: return "📱"
        case .card: return "💳"
        case .wallet: return "👛"
        case .cash: return "💵"
        }
    }
}

// MARK: - Booking

struct Booking: Identifiable, Codable, Equatable {
    static func == (lhs: Booking, rhs: Booking) -> Bool { lhs.id == rhs.id && lhs.status == rhs.status }
    let id: String
    let vehicle: Vehicle
    let service: TyreService
    var mechanic: Mechanic?
    let scheduledAt: Date
    let address: Address
    var status: BookingStatus
    let totalAmount: Double
    let paymentMethod: PaymentMethod
    var notes: String?
    let createdAt: Date

    var isCancellable: Bool { status == .pending || status == .confirmed }
    var isTrackable: Bool { status == .mechanicAssigned || status == .mechanicOnWay || status == .inProgress }
}

enum BookingStatus: String, Codable {
    case pending = "PENDING"
    case confirmed = "CONFIRMED"
    case mechanicAssigned = "MECHANIC_ASSIGNED"
    case mechanicOnWay = "MECHANIC_ON_WAY"
    case inProgress = "IN_PROGRESS"
    case completed = "COMPLETED"
    case cancelled = "CANCELLED"

    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .confirmed: return "Confirmed"
        case .mechanicAssigned: return "Assigned"
        case .mechanicOnWay: return "On Way"
        case .inProgress: return "In Progress"
        case .completed: return "Completed"
        case .cancelled: return "Cancelled"
        }
    }
}

// MARK: - Mechanic

struct Mechanic: Identifiable, Codable {
    let id: String
    let name: String
    let phone: String
    let rating: Double
    let completedJobs: Int
    var latitude: Double
    var longitude: Double
    let vehicleNumber: String
    let isVerified: Bool
}

// MARK: - Tyre

struct Tyre: Identifiable, Codable, Hashable {
    static func == (lhs: Tyre, rhs: Tyre) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    let id: String
    let name: String
    let brand: String
    let size: String
    let price: Double
    let originalPrice: Double?
    let rating: Double
    let reviewCount: Int
    let warrantyKm: String
    let tyreType: String
    let loadIndex: String
    let speedRating: String
    let compatibleVehicles: [String]
    let features: [String]
    let isAvailable: Bool

    var discountPercent: Int? {
        guard let orig = originalPrice, orig > price else { return nil }
        return Int(((orig - price) / orig) * 100)
    }

    var isOnSale: Bool { originalPrice != nil && originalPrice! > price }
}
