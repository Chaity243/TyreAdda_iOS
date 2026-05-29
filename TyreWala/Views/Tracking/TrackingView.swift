import SwiftUI

struct TrackingView: View {
    let bookingId: String

    @EnvironmentObject var data: DemoDataSource
    @State private var currentStepIndex = 1
    @State private var timer: Timer? = nil

    private var booking: Booking? { data.bookings.first { $0.id == bookingId } }

    private let steps: [(icon: String, title: String, subtitle: String)] = [
        ("checkmark.circle.fill", "Booking Confirmed", "Your booking has been confirmed"),
        ("wrench.fill", "Mechanic Assigned", "A mechanic is heading your way"),
        ("location.fill", "En Route", "Mechanic is on the way to your location"),
        ("person.fill.checkmark", "Arrived", "Mechanic has arrived at your location"),
        ("checkmark.seal.fill", "Service in Progress", "Your vehicle is being serviced"),
        ("star.fill", "Completed", "Service completed successfully"),
    ]

    var body: some View {
        ZStack {
            LinearGradient.appBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Map placeholder
                    mapCard

                    // Mechanic info
                    mechanicCard(data.mechanic)

                    // Progress tracker
                    progressCard

                    // Booking summary
                    if let booking = booking {
                        bookingSummaryCard(booking)
                    }

                    // Help button
                    Button {} label: {
                        HStack(spacing: 10) {
                            Image(systemName: "phone.fill")
                            Text("Contact Support")
                        }
                        .font(.bodyMedium).fontWeight(.semibold).foregroundColor(.primaryOrange)
                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 14)
                            .fill(Color.glassSurface)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.primaryOrange, lineWidth: 1)))
                    }
                    .padding(.horizontal, 20)

                    Spacer(minLength: 100)
                }
                .padding(.top, 16)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Track Service")
        .onAppear { startFakeProgress() }
        .onDisappear { timer?.invalidate() }
    }

    // MARK: - Map Card

    private var mapCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(LinearGradient(
                    colors: [Color(red: 0.06, green: 0.14, blue: 0.22), Color(red: 0.04, green: 0.10, blue: 0.18)],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(height: 200)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.tealAccent.opacity(0.3), lineWidth: 1))

            // Fake map dots
            ZStack {
                ForEach(0..<8, id: \.self) { i in
                    Circle()
                        .fill(Color.tealAccent.opacity(0.15))
                        .frame(width: CGFloat(20 + i * 15), height: CGFloat(20 + i * 15))
                }
                // Route line
                Rectangle()
                    .fill(Color.tealAccent.opacity(0.5))
                    .frame(width: 2, height: 80)
                    .rotationEffect(.degrees(30))
                // Mechanic pin
                VStack(spacing: 0) {
                    ZStack {
                        Circle().fill(Color.primaryOrange).frame(width: 36, height: 36)
                        Image(systemName: "wrench.fill").foregroundColor(.white).font(.system(size: 16))
                    }
                    Triangle().fill(Color.primaryOrange).frame(width: 12, height: 8)
                }
                .offset(x: -30, y: -10)
                // Destination pin
                VStack(spacing: 0) {
                    ZStack {
                        Circle().fill(Color.tealAccent).frame(width: 30, height: 30)
                        Image(systemName: "house.fill").foregroundColor(.white).font(.system(size: 13))
                    }
                    Triangle().fill(Color.tealAccent).frame(width: 10, height: 7)
                }
                .offset(x: 40, y: 20)
            }

            VStack {
                HStack {
                    Label("Live Tracking", systemImage: "dot.radiowaves.left.and.right")
                        .font(.labelSmall).fontWeight(.semibold).foregroundColor(.tealAccent)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Capsule().fill(Color.tealAccent.opacity(0.15))
                            .overlay(Capsule().stroke(Color.tealAccent.opacity(0.4), lineWidth: 1)))
                    Spacer()
                    Text("~12 min away")
                        .font(.labelSmall).foregroundColor(.textSecondary)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Capsule().fill(Color.glassSurface))
                }
                Spacer()
            }
            .padding(14)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Mechanic Card

    private func mechanicCard(_ mechanic: Mechanic) -> some View {
        GlassCard(elevated: true) {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(LinearGradient.orangePurple).frame(width: 56, height: 56)
                    Text(mechanic.name.prefix(1).uppercased())
                        .font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(mechanic.name)
                        .font(.bodyLarge).fontWeight(.semibold).foregroundColor(.textPrimary)
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill").font(.system(size: 11)).foregroundColor(.amberAccent)
                        Text("\(mechanic.rating, specifier: "%.1f")  ·  \(mechanic.completedJobs) jobs")
                            .font(.bodyMedium).foregroundColor(.textSecondary)
                    }
                    Text(mechanic.vehicleNumber)
                        .font(.labelSmall).foregroundColor(.textHint)
                }

                Spacer()

                VStack(spacing: 10) {
                    Button {} label: {
                        Image(systemName: "phone.fill")
                            .font(.system(size: 16)).foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Color.greenAccent))
                    }
                    Button {} label: {
                        Image(systemName: "message.fill")
                            .font(.system(size: 16)).foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Color.tealAccent))
                    }
                }
            }
            .padding(14)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Progress Card

    private var progressCard: some View {
        GlassCard(elevated: true) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Service Progress")
                    .font(.titleMedium).foregroundColor(.textPrimary)
                    .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 12)

                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 14) {
                        VStack(spacing: 0) {
                            ZStack {
                                Circle()
                                    .fill(stepColor(index).opacity(0.15))
                                    .frame(width: 36, height: 36)
                                Image(systemName: step.icon)
                                    .font(.system(size: 14))
                                    .foregroundColor(stepColor(index))
                            }
                            if index < steps.count - 1 {
                                Rectangle()
                                    .fill(index < currentStepIndex ? Color.greenAccent : Color.glassBorder)
                                    .frame(width: 2, height: 32)
                            }
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(step.title)
                                .font(.bodyLarge)
                                .fontWeight(index == currentStepIndex ? .semibold : .regular)
                                .foregroundColor(index <= currentStepIndex ? .textPrimary : .textHint)
                            Text(step.subtitle)
                                .font(.bodyMedium)
                                .foregroundColor(index == currentStepIndex ? .textSecondary : .textHint)
                        }
                        .padding(.top, 8)

                        Spacer()

                        if index < currentStepIndex {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.greenAccent)
                                .padding(.top, 8)
                        } else if index == currentStepIndex {
                            Text("In Progress")
                                .font(.labelSmall).fontWeight(.semibold)
                                .foregroundColor(.amberAccent)
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(Capsule().fill(Color.amberAccent.opacity(0.15)))
                                .padding(.top, 8)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, index < steps.count - 1 ? 0 : 14)
                }
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Booking Summary

    private func bookingSummaryCard(_ booking: Booking) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Booking Details")
                    .font(.titleMedium).foregroundColor(.textPrimary)

                summaryRow(label: "Service", value: booking.service.name)
                summaryRow(label: "Vehicle", value: booking.vehicle.nickname)
                summaryRow(label: "Scheduled", value: booking.scheduledAt.displayDateTime)
                Divider().background(Color.glassBorder)
                HStack {
                    Text("Total Amount").font(.bodyLarge).fontWeight(.semibold).foregroundColor(.textPrimary)
                    Spacer()
                    Text(booking.totalAmount.rupeeString)
                        .font(.titleMedium).fontWeight(.bold).foregroundColor(.primaryOrange)
                }
            }
            .padding(14)
        }
        .padding(.horizontal, 20)
    }

    private func summaryRow(label: String, value: String) -> some View {
        HStack {
            Text(label).font(.bodyMedium).foregroundColor(.textSecondary)
            Spacer()
            Text(value).font(.bodyMedium).foregroundColor(.textPrimary)
        }
    }

    private func stepColor(_ index: Int) -> Color {
        if index < currentStepIndex { return .greenAccent }
        if index == currentStepIndex { return .amberAccent }
        return Color.glassBorder
    }

    private func startFakeProgress() {
        guard currentStepIndex < steps.count - 1 else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { t in
            withAnimation(.spring(response: 0.5)) {
                if currentStepIndex < steps.count - 1 {
                    currentStepIndex += 1
                } else {
                    t.invalidate()
                }
            }
        }
    }
}

// MARK: - Triangle Shape

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    NavigationStack {
        TrackingView(bookingId: DemoDataSource.shared.bookings.first?.id ?? "")
            .environmentObject(DemoDataSource.shared)
    }
}
