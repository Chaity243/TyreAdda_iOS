import SwiftUI

struct GarageView: View {
    @EnvironmentObject var data: DemoDataSource
    @State private var showAddVehicle = false
    @State private var showBooking = false
    @State private var selectedVehicleForBooking: Vehicle?

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.appBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("My Garage").font(.displayMedium).foregroundColor(.textPrimary)
                                Text("\(data.vehicles.count) vehicles registered")
                                    .font(.bodyMedium).foregroundColor(.textSecondary)
                            }
                            Spacer()
                            Button { showAddVehicle = true } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "plus")
                                    Text("Add Car")
                                }
                                .font(.bodyMedium).fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 14).padding(.vertical, 8)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Color.primaryOrange))
                            }
                        }
                        .padding(.horizontal, 20).padding(.top, 16)

                        ForEach(data.vehicles) { vehicle in
                            VehicleDetailCard(vehicle: vehicle) {
                                selectedVehicleForBooking = vehicle
                                showBooking = true
                            }
                            .padding(.horizontal, 20)
                        }

                        // Tyre Health Summary
                        Text("Tyre Health Overview")
                            .font(.titleMedium).foregroundColor(.textPrimary)
                            .padding(.horizontal, 20)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        ForEach(data.vehicles) { vehicle in
                            TyreHealthCard(vehicle: vehicle)
                                .padding(.horizontal, 20)
                        }

                        Spacer(minLength: 100)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddVehicle) { AddVehicleView() }
            .navigationDestination(isPresented: $showBooking) { BookingView() }
        }
    }
}

struct VehicleDetailCard: View {
    let vehicle: Vehicle
    let onBook: () -> Void

    var body: some View {
        GlassCard(elevated: true) {
            VStack(spacing: 0) {
                // Top gradient strip
                HStack {
                    Text(vehicle.vehicleType.emoji).font(.system(size: 32))
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(vehicle.registrationNumber)
                            .font(.system(size: 13, weight: .bold)).foregroundColor(.amberAccent)
                            .padding(.horizontal, 10).padding(.vertical, 4)
                            .background(RoundedRectangle(cornerRadius: 8)
                                .fill(Color.amberAccent.opacity(0.12))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.amberAccent.opacity(0.3), lineWidth: 1)))
                        Text("Avg. Health: \(vehicle.tyreHealth.averageHealth)%")
                            .font(.labelSmall).foregroundColor(healthColor(vehicle.tyreHealth.averageHealth))
                    }
                }
                .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 8)

                // Info
                VStack(alignment: .leading, spacing: 6) {
                    Text(vehicle.nickname)
                        .font(.titleMedium).foregroundColor(.textPrimary)
                    Text("\(vehicle.make) \(vehicle.model) · \(vehicle.year) · \(vehicle.tyreSize)")
                        .font(.bodyMedium).foregroundColor(.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16).padding(.bottom, 12)

                Divider().background(Color.glassBorder).padding(.horizontal, 16)

                // Book button
                Button(action: onBook) {
                    HStack {
                        Image(systemName: "wrench.and.screwdriver.fill")
                        Text("Book Service")
                    }
                    .font(.bodyMedium).fontWeight(.semibold).foregroundColor(.primaryOrange)
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                }
            }
        }
    }

    func healthColor(_ h: Int) -> Color {
        h >= 70 ? .greenAccent : h >= 40 ? .amberAccent : .errorRed
    }
}

struct TyreHealthCard: View {
    let vehicle: Vehicle

    var body: some View {
        GlassCard {
            VStack(spacing: 12) {
                HStack {
                    Text(vehicle.nickname).font(.bodyLarge).fontWeight(.semibold).foregroundColor(.textPrimary)
                    Spacer()
                    Text("Last checked: \(vehicle.tyreHealth.lastCheckedAt.displayDate)")
                        .font(.labelSmall).foregroundColor(.textHint)
                }

                // 4-wheel diagram
                VStack(spacing: 8) {
                    HStack(spacing: 40) {
                        TyreHealthDot(label: "FL", health: vehicle.tyreHealth.frontLeft)
                        TyreHealthDot(label: "FR", health: vehicle.tyreHealth.frontRight)
                    }
                    // Car body placeholder
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.glassSurface)
                        .frame(width: 60, height: 28)
                        .overlay(Text("🚗").font(.system(size: 18)))
                    HStack(spacing: 40) {
                        TyreHealthDot(label: "RL", health: vehicle.tyreHealth.rearLeft)
                        TyreHealthDot(label: "RR", health: vehicle.tyreHealth.rearRight)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(16)
        }
    }
}

struct TyreHealthDot: View {
    let label: String
    let health: Int

    var color: Color { health >= 70 ? .greenAccent : health >= 40 ? .amberAccent : .errorRed }

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 48, height: 48)
                Circle().stroke(color, lineWidth: 2).frame(width: 48, height: 48)
                Text("\(health)%").font(.system(size: 12, weight: .bold)).foregroundColor(color)
            }
            Text(label).font(.labelSmall).foregroundColor(.textSecondary)
        }
    }
}

// MARK: - Add Vehicle View

struct AddVehicleView: View {
    @EnvironmentObject var data: DemoDataSource
    @Environment(\.dismiss) var dismiss

    @State private var nickname = ""
    @State private var make = ""
    @State private var model = ""
    @State private var year = ""
    @State private var regNumber = ""
    @State private var selectedType: VehicleType = .car
    @State private var tyreSize = ""
    @State private var isLoading = false
    @State private var error: String? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Add New Vehicle")
                            .font(.displayMedium).foregroundColor(.textPrimary)
                            .padding(.top, 20)

                        // Vehicle Type selector
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Vehicle Type").font(.bodyMedium).foregroundColor(.textSecondary)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(VehicleType.allCases, id: \.self) { type in
                                        Button {
                                            selectedType = type
                                        } label: {
                                            VStack(spacing: 6) {
                                                Text(type.emoji).font(.title2)
                                                Text(type.displayName).font(.labelSmall)
                                                    .foregroundColor(selectedType == type ? .primaryOrange : .textSecondary)
                                            }
                                            .frame(width: 70, height: 70)
                                            .background(
                                                RoundedRectangle(cornerRadius: 14)
                                                    .fill(selectedType == type ? Color.primaryOrange.opacity(0.15) : Color.glassSurface)
                                                    .overlay(RoundedRectangle(cornerRadius: 14)
                                                        .stroke(selectedType == type ? Color.primaryOrange : Color.glassBorder, lineWidth: 1))
                                            )
                                        }
                                    }
                                }
                            }
                        }

                        inputField("Nickname", placeholder: "e.g. My Honda City", text: $nickname)
                        HStack(spacing: 12) {
                            inputField("Make", placeholder: "Honda", text: $make)
                            inputField("Model", placeholder: "City", text: $model)
                        }
                        HStack(spacing: 12) {
                            inputField("Year", placeholder: "2021", text: $year, keyboard: .numberPad)
                            inputField("Tyre Size", placeholder: "185/65 R15", text: $tyreSize)
                        }
                        inputField("Registration Number", placeholder: "DL 3C AX 1234", text: $regNumber)

                        if let err = error {
                            Text(err).font(.bodyMedium).foregroundColor(.errorRed)
                        }

                        GlassButton(title: "Add Vehicle", isLoading: isLoading) { addVehicle() }
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }.foregroundColor(.primaryOrange)
                }
            }
        }
    }

    @ViewBuilder
    func inputField(_ label: String, placeholder: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.bodyMedium).foregroundColor(.textSecondary)
            GlassTextField(placeholder: placeholder, text: text, keyboardType: keyboard)
        }
    }

    func addVehicle() {
        guard !nickname.isEmpty && !make.isEmpty && !model.isEmpty && !regNumber.isEmpty else {
            error = "Please fill in all required fields"
            return
        }
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            isLoading = false
            dismiss()
        }
    }
}

#Preview {
    GarageView().environmentObject(DemoDataSource.shared)
}
