import SwiftUI

struct HomeView: View {
    @EnvironmentObject var data: DemoDataSource
    @State private var bookingServiceType: ServiceType? = nil
    @State private var showBooking = false
    @State private var showTracking = false
    @State private var trackingBookingId = ""

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "Good Morning," }
        if h < 17 { return "Good Afternoon," }
        return "Good Evening,"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.appBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Header card
                        headerCard

                        // SOS Banner
                        sosBanner

                        // Active booking
                        if let active = data.activeBooking {
                            activeBookingCard(active)
                        }

                        // Services grid
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Our Services")
                                .font(.titleMedium)
                                .foregroundColor(.textPrimary)
                                .padding(.horizontal, 20)

                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                                      spacing: 12) {
                                ForEach(data.services) { service in
                                    ServiceCard(service: service) {
                                        bookingServiceType = service.serviceType
                                        showBooking = true
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }

                        // Promo
                        promoCard

                        // Recent bookings
                        if !data.bookings.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Recent Bookings")
                                    .font(.titleMedium)
                                    .foregroundColor(.textPrimary)
                                    .padding(.horizontal, 20)

                                ForEach(data.bookings.prefix(3)) { booking in
                                    RecentBookingRow(booking: booking)
                                        .padding(.horizontal, 20)
                                }
                            }
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(.top, 16)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showBooking) {
                BookingView(preSelectedServiceType: bookingServiceType)
            }
            .navigationDestination(isPresented: $showTracking) {
                TrackingView(bookingId: trackingBookingId)
            }
        }
    }

    // MARK: - Subviews

    private var headerCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(LinearGradient(
                    colors: [Color.primaryOrange, Color.purpleAccent],
                    startPoint: .topLeading, endPoint: .bottomTrailing))

            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(greeting)
                        .font(.bodyLarge)
                        .foregroundColor(.white.opacity(0.85))
                    Text(data.currentUser.name.components(separatedBy: " ").first ?? "User")
                        .font(.displayMedium)
                        .foregroundColor(.white)

                    HStack(spacing: 6) {
                        Text("💰")
                        Text("\(data.currentUser.walletBalance.rupeeString) wallet")
                            .font(.bodyMedium)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.2)))
                }
                Spacer()
                VStack {
                    Button {} label: {
                        Image(systemName: "bell.fill")
                            .foregroundColor(.white).font(.title3)
                            .padding(10)
                            .background(Circle().fill(Color.white.opacity(0.2)))
                    }
                    Spacer()
                    Text("🏎️").font(.system(size: 40))
                }
            }
            .padding(20)
        }
        .frame(height: 130)
        .padding(.horizontal, 20)
    }

    private var sosBanner: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.errorRed)
                    .frame(width: 48, height: 48)
                Text("SOS")
                    .font(.system(size: 13, weight: .black))
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("Emergency Tyre Service")
                    .font(.bodyLarge).fontWeight(.semibold).foregroundColor(.textPrimary)
                Text("Mechanic at your door in 30 min")
                    .font(.bodyMedium).foregroundColor(.errorRed)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(.textHint)
        }
        .padding(16)
        .glassCard()
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.errorRed.opacity(0.4), lineWidth: 1))
        .padding(.horizontal, 20)
    }

    private func activeBookingCard(_ booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("ACTIVE BOOKING")
                    .font(.labelSmall).fontWeight(.bold).foregroundColor(.greenAccent)
                Spacer()
                StatusBadge(status: booking.status)
            }
            Text(booking.service.name)
                .font(.titleMedium).foregroundColor(.textPrimary)
            Text(booking.scheduledAt.displayDateTime)
                .font(.bodyMedium).foregroundColor(.textSecondary)
        }
        .padding(16)
        .glassCard(elevated: true)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.greenAccent.opacity(0.3), lineWidth: 1))
        .padding(.horizontal, 20)
        .onTapGesture {
            trackingBookingId = booking.id
            showTracking = true
        }
    }

    private var promoCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(LinearGradient(
                    colors: [Color(red: 0.06, green: 0.09, blue: 0.24),
                             Color(red: 0.11, green: 0.06, blue: 0.20)],
                    startPoint: .leading, endPoint: .trailing))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.purpleAccent.opacity(0.3), lineWidth: 1))

            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("🎉 First Booking Offer")
                        .font(.labelSmall).fontWeight(.bold).foregroundColor(.primaryOrange)
                    Text("₹100 OFF")
                        .font(.displayMedium).foregroundColor(.white)
                    Text("Use code WELCOME100")
                        .font(.bodyMedium).foregroundColor(.textSecondary)
                }
                Spacer()
                ZStack {
                    Circle().fill(Color.amberAccent.opacity(0.2)).frame(width: 60, height: 60)
                    Image(systemName: "tag.fill")
                        .font(.system(size: 28)).foregroundColor(.amberAccent)
                }
            }
            .padding(20)
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Service Card

struct ServiceCard: View {
    let service: TyreService
    let onTap: () -> Void

    private var cardColor: Color {
        switch service.serviceType {
        case .punctureRepair: return Color(red: 0.3, green: 0.1, blue: 0.05)
        case .airFill: return Color(red: 0.04, green: 0.17, blue: 0.3)
        case .wheelBalancing: return Color(red: 0.2, green: 0.15, blue: 0.05)
        case .wheelAlignment: return Color(red: 0.1, green: 0.25, blue: 0.12)
        case .tyreRotation: return Color(red: 0.25, green: 0.18, blue: 0.05)
        default: return Color(red: 0.2, green: 0.08, blue: 0.25)
        }
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 10) {
                Text(service.serviceType.emoji)
                    .font(.system(size: 32))
                    .frame(width: 56, height: 56)
                    .background(Circle().fill(Color.white.opacity(0.1)))

                Text(service.name)
                    .font(.labelSmall).fontWeight(.semibold)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)

                Text(service.basePrice.rupeeString)
                    .font(.bodyMedium).fontWeight(.bold)
                    .foregroundColor(.primaryOrange)
            }
            .padding(14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(cardColor)
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.1), lineWidth: 1))
            )
        }
    }
}

// MARK: - Recent Booking Row

struct RecentBookingRow: View {
    let booking: Booking

    var body: some View {
        HStack(spacing: 12) {
            Text(booking.service.serviceType.emoji)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Color.glassSurface))

            VStack(alignment: .leading, spacing: 4) {
                Text(booking.service.name)
                    .font(.bodyLarge).fontWeight(.semibold).foregroundColor(.textPrimary)
                Text(booking.scheduledAt.displayDate)
                    .font(.bodyMedium).foregroundColor(.textSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(booking.totalAmount.rupeeString)
                    .font(.bodyLarge).fontWeight(.bold).foregroundColor(.textPrimary)
                StatusBadge(status: booking.status)
            }
        }
        .padding(14)
        .glassCard()
    }
}

#Preview {
    HomeView().environmentObject(DemoDataSource.shared)
}
