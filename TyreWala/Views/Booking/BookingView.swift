import SwiftUI

// MARK: - Booking Step

enum BookingStep: Int, CaseIterable {
    case vehicle = 0, service, schedule, address, confirm, payment

    var title: String {
        switch self {
        case .vehicle: return "Select Vehicle"
        case .service: return "Select Services"
        case .schedule: return "Schedule"
        case .address: return "Service Address"
        case .confirm: return "Review Booking"
        case .payment: return "Payment"
        }
    }
}

// MARK: - Booking View Model

@MainActor
class BookingViewModel: ObservableObject {
    @Published var currentStep: BookingStep = .vehicle
    @Published var selectedVehicles: [Vehicle] = []
    @Published var selectedServices: [TyreService] = []
    @Published var selectedDate: Date
    @Published var selectedTime: Date
    @Published var addresses: [Address]
    @Published var selectedAddress: Address?
    @Published var selectedPaymentMethod: PaymentMethod = .upi
    @Published var upiId = ""
    @Published var cardNumber = ""
    @Published var cardHolderName = ""
    @Published var cardExpiry = ""
    @Published var cardCvv = ""
    @Published var notes = ""
    @Published var isLoading = false
    @Published var error: String? = nil
    @Published var bookingCreated: Booking? = nil

    let data: DemoDataSource

    init(data: DemoDataSource, preSelectedServiceType: ServiceType? = nil) {
        self.data = data
        addresses = data.addresses
        selectedAddress = data.addresses.first
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        selectedDate = Calendar.current.startOfDay(for: tomorrow)
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: tomorrow)
        comps.hour = 10; comps.minute = 0
        selectedTime = Calendar.current.date(from: comps) ?? tomorrow

        if let type = preSelectedServiceType,
           let svc = data.services.first(where: { $0.serviceType == type }) {
            selectedServices = [svc]
        }
    }

    var totalAmount: Double {
        selectedServices.reduce(0) { $0 + $1.basePrice } * Double(max(selectedVehicles.count, 1))
    }

    func toggleVehicle(_ vehicle: Vehicle) {
        if let idx = selectedVehicles.firstIndex(where: { $0.id == vehicle.id }) {
            selectedVehicles.remove(at: idx)
        } else {
            selectedVehicles.append(vehicle)
        }
        error = nil
    }

    func toggleService(_ service: TyreService) {
        if let idx = selectedServices.firstIndex(where: { $0.id == service.id }) {
            selectedServices.remove(at: idx)
        } else {
            selectedServices.append(service)
        }
        error = nil
    }

    func nextStep() {
        error = nil
        switch currentStep {
        case .vehicle:
            guard !selectedVehicles.isEmpty else { error = "Please select at least one vehicle"; return }
        case .service:
            guard !selectedServices.isEmpty else { error = "Please select at least one service"; return }
        case .address:
            guard selectedAddress != nil else { error = "Please select an address"; return }
        default: break
        }
        if currentStep.rawValue < BookingStep.payment.rawValue {
            currentStep = BookingStep(rawValue: currentStep.rawValue + 1) ?? .payment
        }
    }

    func prevStep() {
        if currentStep.rawValue > 0 {
            currentStep = BookingStep(rawValue: currentStep.rawValue - 1) ?? .vehicle
        }
    }

    func reloadAddresses() {
        addresses = data.addresses
    }

    func confirmBooking() {
        guard !selectedVehicles.isEmpty, !selectedServices.isEmpty,
              let address = selectedAddress else { return }

        // Validate payment
        switch selectedPaymentMethod {
        case .upi:
            guard !upiId.isEmpty else { error = "Please enter your UPI ID"; return }
        case .card:
            if cardNumber.count < 16 { error = "Please enter a valid card number"; return }
            if cardHolderName.isEmpty { error = "Please enter the card holder name"; return }
            if cardExpiry.count < 5 { error = "Please enter card expiry (MM/YY)"; return }
            if cardCvv.count < 3 { error = "Please enter the CVV"; return }
        default: break
        }

        isLoading = true
        error = nil

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            guard let self else { return }
            let booking = Booking(
                id: "bkg_\(UUID().uuidString.prefix(8))",
                vehicle: selectedVehicles[0],
                service: selectedServices[0],
                mechanic: nil,
                scheduledAt: combinedDateTime,
                address: address,
                status: .pending,
                totalAmount: totalAmount,
                paymentMethod: selectedPaymentMethod,
                notes: notes.isEmpty ? nil : notes,
                createdAt: Date()
            )
            data.addBooking(booking)
            isLoading = false
            bookingCreated = booking
        }
    }

    var combinedDateTime: Date {
        let dc = Calendar.current.dateComponents([.hour, .minute], from: selectedTime)
        var dd = Calendar.current.dateComponents([.year, .month, .day], from: selectedDate)
        dd.hour = dc.hour; dd.minute = dc.minute
        return Calendar.current.date(from: dd) ?? selectedDate
    }
}

// MARK: - Main Booking View

struct BookingView: View {
    let preSelectedServiceType: ServiceType?
    @EnvironmentObject var data: DemoDataSource
    @StateObject private var vm: BookingViewModel = BookingViewModel(data: DemoDataSource.shared)
    @Environment(\.dismiss) var dismiss
    @State private var showAddAddress = false
    @State private var showTracking = false

    init(preSelectedServiceType: ServiceType? = nil) {
        self.preSelectedServiceType = preSelectedServiceType
    }

    var body: some View {
        ZStack {
            LinearGradient.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Navbar
                HStack {
                    Button { vm.currentStep.rawValue > 0 ? vm.prevStep() : dismiss() } label: {
                        Image(systemName: "arrow.left")
                            .foregroundColor(.textPrimary).font(.title3)
                            .padding(10).background(Circle().fill(Color.glassSurface))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(vm.currentStep.title)
                            .font(.titleMedium).foregroundColor(.textPrimary)
                        Text("Step \(vm.currentStep.rawValue + 1) of 6")
                            .font(.labelSmall).foregroundColor(.textHint)
                    }
                    .padding(.leading, 8)
                    Spacer()
                }
                .padding(.horizontal, 16).padding(.vertical, 12)

                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle().fill(Color.glassSurface).frame(height: 3)
                        Rectangle().fill(Color.primaryOrange)
                            .frame(width: geo.size.width * CGFloat(vm.currentStep.rawValue + 1) / 6, height: 3)
                            .animation(.easeInOut, value: vm.currentStep)
                    }
                }
                .frame(height: 3)

                // Step content
                Group {
                    switch vm.currentStep {
                    case .vehicle:
                        VehicleSelectionStep(vm: vm)
                    case .service:
                        ServiceSelectionStep(vm: vm)
                    case .schedule:
                        ScheduleStep(vm: vm)
                    case .address:
                        AddressStep(vm: vm, onAddNew: { showAddAddress = true })
                    case .confirm:
                        ConfirmStep(vm: vm)
                    case .payment:
                        PaymentStep(vm: vm)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Error
                if let err = vm.error {
                    Text(err).font(.bodyMedium).foregroundColor(.errorRed)
                        .padding(.horizontal, 20).padding(.top, 4)
                }

                // CTA
                let ctaTitle: String = {
                    switch vm.currentStep {
                    case .payment: return "Pay \(vm.totalAmount.rupeeString)"
                    case .confirm: return "Review & Pay"
                    default: return "Continue"
                    }
                }()

                GlassButton(title: ctaTitle, isLoading: vm.isLoading) {
                    if vm.currentStep == .payment {
                        vm.confirmBooking()
                    } else {
                        vm.nextStep()
                    }
                }
                .padding(.horizontal, 20).padding(.vertical, 16)
            }

            if vm.isLoading { LoadingOverlay() }
        }
        .navigationBarHidden(true)
        .onAppear {
            // Re-init vm with data and preSelected
            vm.reloadAddresses()
            if let type = preSelectedServiceType,
               let svc = data.services.first(where: { $0.serviceType == type }),
               vm.selectedServices.isEmpty {
                vm.selectedServices = [svc]
            }
        }
        .onChange(of: vm.bookingCreated) { _, booking in
            if booking != nil { showTracking = true }
        }
        .sheet(isPresented: $showAddAddress, onDismiss: { vm.reloadAddresses() }) {
            AddAddressView()
        }
        .navigationDestination(isPresented: $showTracking) {
            if let b = vm.bookingCreated {
                TrackingView(bookingId: b.id)
            }
        }
    }
}

// MARK: - Step 1: Vehicle Selection

struct VehicleSelectionStep: View {
    @ObservedObject var vm: BookingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                if !vm.selectedVehicles.isEmpty {
                    HStack {
                        Text("\(vm.selectedVehicles.count) vehicle\(vm.selectedVehicles.count > 1 ? "s" : "") selected")
                            .font(.bodyMedium).fontWeight(.semibold).foregroundColor(.primaryOrange)
                        Spacer()
                        Text(vm.selectedVehicles.map { $0.nickname.components(separatedBy: " ").last ?? "" }.joined(separator: ", "))
                            .font(.bodyMedium).foregroundColor(.primaryOrange)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.primaryOrange.opacity(0.12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.primaryOrange.opacity(0.3), lineWidth: 1))
                    )
                }

                ForEach(vm.data.vehicles) { vehicle in
                    VehicleCard(vehicle: vehicle,
                                isSelected: vm.selectedVehicles.contains { $0.id == vehicle.id }) {
                        vm.toggleVehicle(vehicle)
                    }
                }
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 20)
        }
    }
}

struct VehicleCard: View {
    let vehicle: Vehicle
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 0) {
                Rectangle()
                    .fill(isSelected ?
                          LinearGradient(colors: [.primaryOrange, .purpleAccent], startPoint: .top, endPoint: .bottom) :
                          LinearGradient(colors: [.glassSurface, .glassSurface], startPoint: .top, endPoint: .bottom))
                    .frame(width: 4)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 16, bottomLeadingRadius: 16))

                HStack(spacing: 12) {
                    Text(vehicle.vehicleType.emoji)
                        .font(.title)
                        .frame(width: 48, height: 48)
                        .background(RoundedRectangle(cornerRadius: 12)
                            .fill(isSelected ? Color.primaryOrange.opacity(0.15) : Color.glassSurface))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(vehicle.nickname)
                            .font(.bodyLarge).fontWeight(.semibold).foregroundColor(.textPrimary)
                        Text("\(vehicle.make) \(vehicle.model) · \(vehicle.year)")
                            .font(.bodyMedium).foregroundColor(.textSecondary)
                        Text(vehicle.registrationNumber)
                            .font(.labelSmall).fontWeight(.bold).foregroundColor(.amberAccent)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(RoundedRectangle(cornerRadius: 6)
                                .fill(Color.amberAccent.opacity(0.12))
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.amberAccent.opacity(0.3), lineWidth: 1)))
                    }

                    Spacer()

                    ZStack {
                        Circle()
                            .fill(isSelected ? Color.primaryOrange : Color.clear)
                            .frame(width: 26, height: 26)
                        Circle()
                            .stroke(isSelected ? Color.primaryOrange : Color.glassBorder, lineWidth: 2)
                            .frame(width: 26, height: 26)
                        if isSelected {
                            Text("✓").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                        }
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 14)
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient.cardGradient)
                    .overlay(RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? Color.primaryOrange.copy(alpha: 0.5) : Color.glassBorder, lineWidth: isSelected ? 1.5 : 1))
            )
        }
    }
}

// MARK: - Step 2: Service Selection

struct ServiceSelectionStep: View {
    @ObservedObject var vm: BookingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                if !vm.selectedServices.isEmpty {
                    HStack {
                        Text("\(vm.selectedServices.count) service\(vm.selectedServices.count > 1 ? "s" : "") selected")
                            .font(.bodyMedium).fontWeight(.semibold).foregroundColor(.primaryOrange)
                        Spacer()
                        Text(vm.selectedServices.reduce(0) { $0 + $1.basePrice }.rupeeString)
                            .font(.titleMedium).fontWeight(.bold).foregroundColor(.primaryOrange)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.primaryOrange.opacity(0.12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.primaryOrange.opacity(0.3), lineWidth: 1))
                    )
                }

                ForEach(vm.data.services) { service in
                    ServiceSelectionCard(
                        service: service,
                        isSelected: vm.selectedServices.contains { $0.id == service.id }) {
                        vm.toggleService(service)
                    }
                }
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 20)
        }
    }
}

struct ServiceSelectionCard: View {
    let service: TyreService
    let isSelected: Bool
    let onTap: () -> Void

    private var accentColor: Color {
        switch service.serviceType {
        case .punctureRepair: return .primaryOrange
        case .airFill: return Color(red: 0.16, green: 0.71, blue: 0.96)
        case .wheelBalancing: return .purpleAccent
        case .wheelAlignment: return .greenAccent
        case .tyreRotation: return .amberAccent
        default: return .tealAccent
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 0) {
                Rectangle()
                    .fill(LinearGradient(colors: [accentColor, accentColor.opacity(0.4)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: 4)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 16, bottomLeadingRadius: 16))

                HStack(spacing: 12) {
                    Text(service.serviceType.emoji)
                        .font(.title)
                        .frame(width: 52, height: 52)
                        .background(RoundedRectangle(cornerRadius: 12)
                            .fill(accentColor.opacity(0.12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(accentColor.opacity(0.25), lineWidth: 1)))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(service.name)
                            .font(.bodyLarge).fontWeight(.semibold).foregroundColor(.textPrimary)
                        Text(service.description).font(.bodyMedium).foregroundColor(.textSecondary).lineLimit(2)
                        HStack(spacing: 8) {
                            Text(service.basePrice.rupeeString)
                                .font(.bodyLarge).fontWeight(.bold).foregroundColor(accentColor)
                            Text("~\(service.estimatedDurationMinutes) min")
                                .font(.labelSmall).foregroundColor(.textHint)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(RoundedRectangle(cornerRadius: 6).fill(Color.glassSurface))
                        }
                    }
                    Spacer()
                    ZStack {
                        Circle().fill(isSelected ? accentColor : Color.clear).frame(width: 26, height: 26)
                        Circle().stroke(isSelected ? accentColor : Color.glassBorder, lineWidth: 2).frame(width: 26, height: 26)
                        if isSelected { Text("✓").font(.system(size: 13, weight: .bold)).foregroundColor(.white) }
                    }
                }
                .padding(.horizontal, 14).padding(.vertical, 14)
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? AnyShapeStyle(accentColor.opacity(0.07)) : AnyShapeStyle(LinearGradient.cardGradient))
                    .overlay(RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? accentColor.opacity(0.5) : Color.glassBorder, lineWidth: isSelected ? 1.5 : 1))
            )
        }
    }
}

// MARK: - Step 3: Schedule

struct ScheduleStep: View {
    @ObservedObject var vm: BookingViewModel

    private let today = Date()
    private let timeSlots: [Date] = {
        var slots: [Date] = []
        var comps = DateComponents()
        comps.hour = 8; comps.minute = 0
        for h in stride(from: 8, through: 20, by: 1) {
            comps.hour = h
            if let d = Calendar.current.date(from: comps) { slots.append(d) }
        }
        return slots
    }()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Selected date display
                GlassCard(elevated: true) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Selected Date").font(.bodyMedium).foregroundColor(.textSecondary)
                        Text(vm.selectedDate.displayDate)
                            .font(.displayMedium).foregroundColor(.primaryOrange)
                    }
                    .padding(16)
                }

                // 7-day picker
                Text("Choose Date").font(.bodyMedium).foregroundColor(.textSecondary)
                HStack(spacing: 8) {
                    ForEach(0..<7, id: \.self) { offset in
                        let date = Calendar.current.date(byAdding: .day, value: offset + 1, to: today)!
                        let isSelected = Calendar.current.isDate(date, inSameDayAs: vm.selectedDate)
                        Button {
                            vm.selectedDate = Calendar.current.startOfDay(for: date)
                        } label: {
                            VStack(spacing: 4) {
                                Text(date.dayOfWeek)
                                    .font(.system(size: 10)).foregroundColor(isSelected ? .white : .textHint)
                                Text(date.dayOfMonth)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(isSelected ? .white : .textPrimary)
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(isSelected ? Color.primaryOrange : Color.glassSurface)
                                    .overlay(RoundedRectangle(cornerRadius: 12)
                                        .stroke(isSelected ? Color.primaryOrange : Color.glassBorder, lineWidth: 1))
                            )
                        }
                    }
                }

                // Time slots
                Text("Choose Time Slot").font(.bodyMedium).foregroundColor(.textSecondary)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 8) {
                    ForEach(timeSlots, id: \.self) { slot in
                        let isSelected = Calendar.current.component(.hour, from: slot) ==
                                         Calendar.current.component(.hour, from: vm.selectedTime)
                        Button { vm.selectedTime = slot } label: {
                            Text(slot.displayTime)
                                .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                                .foregroundColor(isSelected ? .white : .textPrimary)
                                .frame(maxWidth: .infinity).padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(isSelected ? Color.primaryOrange : Color.glassSurface)
                                        .overlay(RoundedRectangle(cornerRadius: 10)
                                            .stroke(isSelected ? Color.primaryOrange : Color.glassBorder, lineWidth: 1))
                                )
                        }
                    }
                }
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 20)
        }
    }
}

// MARK: - Step 4: Address

struct AddressStep: View {
    @ObservedObject var vm: BookingViewModel
    let onAddNew: () -> Void

    private let addressColors: [Color] = [.primaryOrange, .tealAccent, .purpleAccent, .amberAccent]

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                HStack {
                    Text("\(vm.addresses.count) saved address\(vm.addresses.count != 1 ? "es" : "")")
                        .font(.bodyMedium).foregroundColor(.textSecondary)
                    Spacer()
                    Button(action: onAddNew) {
                        HStack(spacing: 4) {
                            Text("+").font(.system(size: 16, weight: .bold))
                            Text("Add New").font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.primaryOrange))
                    }
                }

                ForEach(Array(vm.addresses.enumerated()), id: \.element.id) { idx, address in
                    let isSelected = address.id == vm.selectedAddress?.id
                    let color = addressColors[idx % addressColors.count]
                    AddressCard(address: address, isSelected: isSelected, color: color) {
                        vm.selectedAddress = address
                        vm.error = nil
                    }
                }
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 20)
        }
    }
}

struct AddressCard: View {
    let address: Address
    let isSelected: Bool
    let color: Color
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 0) {
                Rectangle()
                    .fill(LinearGradient(colors: [color, color.opacity(0.3)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 4)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 16, bottomLeadingRadius: 16))

                HStack(spacing: 12) {
                    Text(address.labelEmoji)
                        .font(.title2)
                        .frame(width: 44, height: 44)
                        .background(RoundedRectangle(cornerRadius: 12).fill(color.opacity(0.12)))

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 8) {
                            Text(address.label)
                                .font(.bodyMedium).fontWeight(.bold).foregroundColor(color)
                            if isSelected {
                                Text("Selected")
                                    .font(.labelSmall).fontWeight(.semibold).foregroundColor(color)
                                    .padding(.horizontal, 6).padding(.vertical, 2)
                                    .background(RoundedRectangle(cornerRadius: 6).fill(color.opacity(0.15)))
                            }
                        }
                        Text(address.fullAddress)
                            .font(.bodyMedium).foregroundColor(.textPrimary)
                    }
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(color).font(.title3)
                    }
                }
                .padding(.horizontal, 14).padding(.vertical, 14)
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient.cardGradient)
                    .overlay(RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? color.opacity(0.5) : Color.glassBorder, lineWidth: isSelected ? 1.5 : 1))
            )
        }
    }
}

// MARK: - Step 5: Confirm

struct ConfirmStep: View {
    @ObservedObject var vm: BookingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Summary card
                GlassCard(elevated: true) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Booking Summary")
                            .font(.titleMedium).foregroundColor(.textPrimary)
                        Divider().background(Color.glassBorder)
                        SummaryRow(label: "Vehicles",
                                   value: vm.selectedVehicles.map { "\($0.make) \($0.model)" }.joined(separator: ", "))
                        SummaryRow(label: "Date & Time",
                                   value: vm.combinedDateTime.displayDateTime)
                        if let addr = vm.selectedAddress {
                            SummaryRow(label: "Address", value: addr.fullAddress)
                        }
                    }
                    .padding(16)
                }

                // Services
                GlassCard(elevated: true) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Services").font(.titleMedium).foregroundColor(.textPrimary)
                        Divider().background(Color.glassBorder)
                        ForEach(vm.selectedServices) { svc in
                            HStack {
                                Text(svc.serviceType.emoji)
                                Text(svc.name).font(.bodyLarge).foregroundColor(.textPrimary)
                                Spacer()
                                Text(svc.basePrice.rupeeString)
                                    .font(.bodyLarge).fontWeight(.bold).foregroundColor(.primaryOrange)
                            }
                        }
                        Divider().background(Color.glassBorder)
                        HStack {
                            Text("Total").font(.titleMedium).foregroundColor(.textPrimary)
                            Spacer()
                            Text(vm.totalAmount.rupeeString)
                                .font(.titleMedium).fontWeight(.bold).foregroundColor(.primaryOrange)
                        }
                    }
                    .padding(16)
                }

                // Notes
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes for Mechanic (optional)")
                        .font(.bodyMedium).foregroundColor(.textSecondary)
                    GlassTextField(placeholder: "e.g. Please call before arriving...", text: $vm.notes)
                }
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 20)
        }
    }

    var combinedDateTime: Date {
        let dc = Calendar.current.dateComponents([.hour, .minute], from: vm.selectedTime)
        var dd = Calendar.current.dateComponents([.year, .month, .day], from: vm.selectedDate)
        dd.hour = dc.hour; dd.minute = dc.minute
        return Calendar.current.date(from: dd) ?? vm.selectedDate
    }
}

struct SummaryRow: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.labelSmall).foregroundColor(.textSecondary)
            Text(value).font(.bodyLarge).foregroundColor(.textPrimary)
        }
    }
}

// MARK: - Step 6: Payment

struct PaymentStep: View {
    @ObservedObject var vm: BookingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Amount card
                GlassCard(elevated: true) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Total Amount").font(.bodyMedium).foregroundColor(.textSecondary)
                            Text(vm.totalAmount.rupeeString)
                                .font(.displayMedium).fontWeight(.bold).foregroundColor(.primaryOrange)
                        }
                        Spacer()
                        Text("🔒").font(.title)
                        Text("Secure Payment").font(.labelSmall).foregroundColor(.textHint)
                    }
                    .padding(16)
                }

                // Method tabs
                HStack(spacing: 0) {
                    ForEach(PaymentMethod.allCases, id: \.self) { method in
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                vm.selectedPaymentMethod = method
                            }
                        } label: {
                            VStack(spacing: 4) {
                                Text(method.emoji).font(.title3)
                                Text(method.displayName).font(.labelSmall)
                                    .foregroundColor(vm.selectedPaymentMethod == method ? .primaryOrange : .textHint)
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(
                                vm.selectedPaymentMethod == method ?
                                    Color.primaryOrange.opacity(0.12) : Color.clear
                            )
                        }
                    }
                }
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.glassSurface))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.glassBorder, lineWidth: 1))

                // Method-specific UI
                Group {
                    switch vm.selectedPaymentMethod {
                    case .upi: UpiPaymentView(vm: vm)
                    case .card: CardPaymentView(vm: vm)
                    case .wallet: WalletPaymentView()
                    case .cash: CashPaymentView()
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
                .animation(.easeInOut(duration: 0.25), value: vm.selectedPaymentMethod)
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 20)
        }
    }
}

struct UpiPaymentView: View {
    @ObservedObject var vm: BookingViewModel
    var body: some View {
        GlassCard {
            VStack(spacing: 16) {
                // QR placeholder
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.glassSurface)
                    .overlay(
                        VStack(spacing: 8) {
                            Image(systemName: "qrcode").font(.system(size: 60)).foregroundColor(.textSecondary)
                            Text("Scan to Pay").font(.bodyMedium).foregroundColor(.textHint)
                        }
                    )
                    .frame(height: 150)
                Text("OR").font(.bodyMedium).foregroundColor(.textHint)
                GlassTextField(placeholder: "Enter UPI ID (e.g. rahul@upi)", text: $vm.upiId)
            }
            .padding(16)
        }
    }
}

struct CardPaymentView: View {
    @ObservedObject var vm: BookingViewModel
    var body: some View {
        VStack(spacing: 12) {
            // Card preview
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(
                        colors: [Color(red: 0.1, green: 0.1, blue: 0.3), Color(red: 0.05, green: 0.05, blue: 0.2)],
                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(height: 160)
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "creditcard.fill").foregroundColor(.white.opacity(0.7)).font(.title2)
                        Spacer()
                        Text("VISA").font(.system(size: 18, weight: .black, design: .rounded)).foregroundColor(.white.opacity(0.8))
                    }
                    Text(vm.cardNumber.isEmpty ? "•••• •••• •••• ••••" :
                         vm.cardNumber.chunked(by: 4).joined(separator: " "))
                        .font(.system(size: 18, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white)
                    HStack {
                        Text(vm.cardHolderName.isEmpty ? "CARD HOLDER" : vm.cardHolderName.uppercased())
                            .font(.system(size: 12, weight: .medium)).foregroundColor(.white.opacity(0.8))
                        Spacer()
                        Text(vm.cardExpiry.isEmpty ? "MM/YY" : vm.cardExpiry)
                            .font(.system(size: 12, weight: .medium)).foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(20)
            }
            GlassTextField(placeholder: "Card Number (16 digits)", text: $vm.cardNumber)
                .onChange(of: vm.cardNumber) { _, v in vm.cardNumber = String(v.filter(\.isNumber).prefix(16)) }
            GlassTextField(placeholder: "Card Holder Name", text: $vm.cardHolderName)
            HStack(spacing: 12) {
                GlassTextField(placeholder: "MM/YY", text: $vm.cardExpiry)
                GlassTextField(placeholder: "CVV", text: $vm.cardCvv, isSecure: true)
                    .onChange(of: vm.cardCvv) { _, v in vm.cardCvv = String(v.filter(\.isNumber).prefix(3)) }
            }
        }
    }
}

struct WalletPaymentView: View {
    @EnvironmentObject var data: DemoDataSource
    var body: some View {
        GlassCard {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "wallet.pass.fill").foregroundColor(.purpleAccent).font(.title2)
                    Text("TyreWala Wallet").font(.titleMedium).foregroundColor(.textPrimary)
                    Spacer()
                }
                HStack {
                    Text("Available Balance").font(.bodyMedium).foregroundColor(.textSecondary)
                    Spacer()
                    Text(data.currentUser.walletBalance.rupeeString)
                        .font(.titleMedium).fontWeight(.bold).foregroundColor(.greenAccent)
                }
                Divider().background(Color.glassBorder)
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.greenAccent)
                    Text("Sufficient balance available").font(.bodyMedium).foregroundColor(.greenAccent)
                }
            }
            .padding(16)
        }
    }
}

struct CashPaymentView: View {
    var body: some View {
        GlassCard {
            VStack(spacing: 12) {
                Text("💵").font(.system(size: 48))
                Text("Pay with Cash").font(.titleMedium).foregroundColor(.textPrimary)
                Text("Pay the mechanic directly when the service is completed. Please keep exact change ready.")
                    .font(.bodyMedium).foregroundColor(.textSecondary).multilineTextAlignment(.center)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Extensions

extension Color {
    func copy(alpha: Double) -> Color { self.opacity(alpha) }
}

extension String {
    func chunked(by size: Int) -> [String] {
        stride(from: 0, to: count, by: size).map {
            let start = index(startIndex, offsetBy: $0)
            let end = index(start, offsetBy: min(size, count - $0))
            return String(self[start..<end])
        }
    }
}


#Preview {
    NavigationStack {
        BookingView()
    }.environmentObject(DemoDataSource.shared)
}
