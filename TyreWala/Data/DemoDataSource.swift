import Foundation
import Combine

class DemoDataSource: ObservableObject {
    static let shared = DemoDataSource()

    @Published var currentUser: User
    @Published var addresses: [Address]
    @Published var bookings: [Booking]

    let vehicles: [Vehicle]
    let services: [TyreService]
    let tyres: [Tyre]
    let mechanic: Mechanic

    private init() {
        currentUser = User(
            id: "usr_rahul_001",
            name: "Rahul Sharma",
            phone: "9876543210",
            email: "rahul.sharma@gmail.com",
            walletBalance: 450.0,
            referralCode: "RAHUL100",
            createdAt: Calendar.current.date(byAdding: .month, value: -4, to: Date()) ?? Date()
        )

        addresses = [
            Address(id: "addr_home", label: "Home",
                    line1: "B-204, DDA Flats, Sector 10, Dwarka", line2: "Near Metro Station",
                    city: "New Delhi", state: "Delhi", pincode: "110075", isDefault: true),
            Address(id: "addr_office", label: "Office",
                    line1: "Tower B, Unitech Cyber Park, Sector 39", line2: nil,
                    city: "Gurugram", state: "Haryana", pincode: "122001", isDefault: false),
            Address(id: "addr_parents", label: "Parents",
                    line1: "A-45, Rajouri Garden", line2: nil,
                    city: "New Delhi", state: "Delhi", pincode: "110027", isDefault: false),
        ]

        let city = Vehicle(
            id: "veh_city_001", nickname: "My Honda City",
            make: "Honda", model: "City", year: 2021,
            registrationNumber: "DL 3C AX 7234", vehicleType: .car,
            tyreSize: "185/65 R15",
            tyreHealth: TyreHealth(frontLeft: 85, frontRight: 82, rearLeft: 78, rearRight: 80,
                                   lastCheckedAt: Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()))
        let activa = Vehicle(
            id: "veh_activa_002", nickname: "Wife's Activa",
            make: "Honda", model: "Activa 6G", year: 2022,
            registrationNumber: "DL 4S BK 9012", vehicleType: .scooty,
            tyreSize: "90/90-10",
            tyreHealth: TyreHealth(frontLeft: 70, frontRight: 68, rearLeft: 65, rearRight: 67,
                                   lastCheckedAt: Calendar.current.date(byAdding: .day, value: -14, to: Date()) ?? Date()))
        vehicles = [city, activa]

        mechanic = Mechanic(
            id: "mech_suresh_001", name: "Suresh Kumar",
            phone: "9988776655", rating: 4.8, completedJobs: 1284,
            latitude: 28.5850, longitude: 77.0530,
            vehicleNumber: "DL 4C AA 1234", isVerified: true
        )

        services = [
            TyreService(id: "svc_001", name: "Puncture Repair",
                        description: "Fast tubeless puncture fix at your doorstep",
                        basePrice: 299, estimatedDurationMinutes: 30,
                        serviceType: .punctureRepair, availableForVehicleTypes: VehicleType.allCases),
            TyreService(id: "svc_002", name: "Air Fill",
                        description: "Correct PSI air filling for all four tyres",
                        basePrice: 49, estimatedDurationMinutes: 15,
                        serviceType: .airFill, availableForVehicleTypes: VehicleType.allCases),
            TyreService(id: "svc_003", name: "Wheel Balancing",
                        description: "Eliminate vibration & uneven wear on all wheels",
                        basePrice: 599, estimatedDurationMinutes: 45,
                        serviceType: .wheelBalancing, availableForVehicleTypes: [.car, .suv]),
            TyreService(id: "svc_004", name: "Wheel Alignment",
                        description: "Precision laser alignment for better handling & mileage",
                        basePrice: 799, estimatedDurationMinutes: 60,
                        serviceType: .wheelAlignment, availableForVehicleTypes: [.car, .suv]),
            TyreService(id: "svc_005", name: "Tyre Rotation",
                        description: "Swap tyre positions for even tread wear",
                        basePrice: 399, estimatedDurationMinutes: 45,
                        serviceType: .tyreRotation, availableForVehicleTypes: [.car, .suv]),
            TyreService(id: "svc_006", name: "Health Check",
                        description: "Comprehensive 4-point tyre health inspection",
                        basePrice: 149, estimatedDurationMinutes: 20,
                        serviceType: .healthInspection, availableForVehicleTypes: VehicleType.allCases),
        ]

        tyres = [
            Tyre(id: "tyr_001", name: "ZLO Tubeless", brand: "MRF", size: "185/65 R15",
                 price: 4680, originalPrice: 5200, rating: 4.3, reviewCount: 1248,
                 warrantyKm: "40,000 km", tyreType: "Tubeless Radial", loadIndex: "88H", speedRating: "H (210 km/h)",
                 compatibleVehicles: ["Honda City", "Maruti Swift", "Hyundai i20"],
                 features: ["Excellent wet grip", "Low rolling resistance", "Fuel efficient"], isAvailable: true),
            Tyre(id: "tyr_002", name: "Milaze X3", brand: "CEAT", size: "185/65 R15",
                 price: 4800, originalPrice: nil, rating: 4.1, reviewCount: 876,
                 warrantyKm: "35,000 km", tyreType: "Tubeless Radial", loadIndex: "88H", speedRating: "H (210 km/h)",
                 compatibleVehicles: ["Honda City ZX", "Maruti Ciaz", "Toyota Glanza"],
                 features: ["Superior cornering", "Noise reduction", "All-season"], isAvailable: true),
            Tyre(id: "tyr_003", name: "Amazer 4G Life", brand: "Apollo", size: "165/80 R14",
                 price: 3780, originalPrice: 4200, rating: 4.5, reviewCount: 2103,
                 warrantyKm: "45,000 km", tyreType: "Tubeless Radial", loadIndex: "85H", speedRating: "H (210 km/h)",
                 compatibleVehicles: ["Maruti Swift", "Wagon R", "Hyundai i10"],
                 features: ["5-rib pattern", "Wide grooves", "Budget-friendly"], isAvailable: true),
            Tyre(id: "tyr_004", name: "Turanza T005", brand: "Bridgestone", size: "195/60 R15",
                 price: 5850, originalPrice: 6500, rating: 4.6, reviewCount: 543,
                 warrantyKm: "50,000 km", tyreType: "Tubeless Radial", loadIndex: "88V", speedRating: "V (240 km/h)",
                 compatibleVehicles: ["Honda Civic", "Hyundai Elantra", "Skoda Rapid"],
                 features: ["Premium wet performance", "Silica compound", "Quiet ride"], isAvailable: true),
            Tyre(id: "tyr_005", name: "Energy XM2+", brand: "Michelin", size: "185/65 R15",
                 price: 6480, originalPrice: 7200, rating: 4.8, reviewCount: 445,
                 warrantyKm: "60,000 km", tyreType: "Tubeless Radial", loadIndex: "88H", speedRating: "H (210 km/h)",
                 compatibleVehicles: ["Hyundai Creta", "Kia Seltos", "MG Hector"],
                 features: ["Safety when worn", "Exceptional braking", "Fuel saving"], isAvailable: true),
            Tyre(id: "tyr_006", name: "Vectra", brand: "JK Tyre", size: "90/90-10",
                 price: 1620, originalPrice: 1800, rating: 4.0, reviewCount: 567,
                 warrantyKm: "30,000 km", tyreType: "Tube Type", loadIndex: "50J", speedRating: "J (100 km/h)",
                 compatibleVehicles: ["Honda Activa", "TVS Jupiter", "Hero Pleasure"],
                 features: ["Affordable pricing", "Good city performance", "Durable sidewalls"], isAvailable: true),
        ]

        let homeAddr = Address(id: "addr_home", label: "Home",
                    line1: "B-204, DDA Flats, Sector 10, Dwarka", line2: "Near Metro Station",
                    city: "New Delhi", state: "Delhi", pincode: "110075", isDefault: true)
        let past  = Calendar.current.date(byAdding: .day, value: -5, to: Date()) ?? Date()
        let past2 = Calendar.current.date(byAdding: .day, value: -12, to: Date()) ?? Date()
        let future = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()

        bookings = [
            Booking(id: "bkg_active_001",
                    vehicle: city, service: services[2], mechanic: mechanic,
                    scheduledAt: Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date(),
                    address: homeAddr, status: .mechanicOnWay, totalAmount: 599,
                    paymentMethod: .upi, notes: nil,
                    createdAt: Calendar.current.date(byAdding: .hour, value: -1, to: Date()) ?? Date()),
            Booking(id: "bkg_comp_001",
                    vehicle: city, service: services[0], mechanic: mechanic,
                    scheduledAt: past, address: homeAddr, status: .completed,
                    totalAmount: 299, paymentMethod: .cash, notes: nil, createdAt: past),
            Booking(id: "bkg_comp_002",
                    vehicle: activa, service: services[1], mechanic: nil,
                    scheduledAt: past2, address: homeAddr, status: .completed,
                    totalAmount: 49, paymentMethod: .upi, notes: nil, createdAt: past2),
            Booking(id: "bkg_pend_001",
                    vehicle: city, service: services[3], mechanic: nil,
                    scheduledAt: future, address: homeAddr, status: .confirmed,
                    totalAmount: 799, paymentMethod: .card,
                    notes: "Please call before arriving", createdAt: Date()),
        ]
    }

    // MARK: - Mutations

    func updateUser(name: String, email: String?) {
        currentUser.name = name
        currentUser.email = email
    }

    func addAddress(_ address: Address) {
        addresses.append(address)
    }

    func addBooking(_ booking: Booking) {
        bookings.insert(booking, at: 0)
    }

    var activeBooking: Booking? {
        bookings.first { $0.isTrackable }
    }
}
