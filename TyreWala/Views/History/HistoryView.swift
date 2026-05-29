import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var data: DemoDataSource
    @State private var selectedFilter: BookingStatus? = nil

    private var filters: [BookingStatus?] = [nil, .completed, .cancelled, .pending, .confirmed]

    private var filtered: [Booking] {
        guard let f = selectedFilter else { return data.bookings }
        return data.bookings.filter { $0.status == f }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.appBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Text("Booking History")
                            .font(.displayMedium).foregroundColor(.textPrimary)
                        Spacer()
                        Text("\(data.bookings.count) total")
                            .font(.bodyMedium).foregroundColor(.textSecondary)
                    }
                    .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 12)

                    // Filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(title: "All", isSelected: selectedFilter == nil) {
                                selectedFilter = nil
                            }
                            ForEach([BookingStatus.completed, .pending, .confirmed, .cancelled], id: \.self) { status in
                                FilterChip(title: status.displayName, isSelected: selectedFilter == status) {
                                    selectedFilter = selectedFilter == status ? nil : status
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 12)

                    if filtered.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Text("🔍").font(.system(size: 60))
                            Text("No bookings found").font(.titleMedium).foregroundColor(.textPrimary)
                            Text("Your booking history will appear here")
                                .font(.bodyMedium).foregroundColor(.textSecondary)
                        }
                        Spacer()
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 12) {
                                ForEach(filtered) { booking in
                                    BookingHistoryCard(booking: booking)
                                        .padding(.horizontal, 20)
                                }
                                Spacer(minLength: 100)
                            }
                            .padding(.top, 4)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(title)
                .font(.bodyMedium).fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .textSecondary)
                .padding(.horizontal, 14).padding(.vertical, 7)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.primaryOrange : Color.glassSurface)
                        .overlay(Capsule().stroke(isSelected ? Color.primaryOrange : Color.glassBorder, lineWidth: 1))
                )
        }
    }
}

struct BookingHistoryCard: View {
    let booking: Booking

    private var statusColor: Color {
        switch booking.status {
        case .completed: return .greenAccent
        case .cancelled: return .errorRed
        case .pending: return .amberAccent
        case .confirmed: return .tealAccent
        default: return .primaryOrange
        }
    }

    var body: some View {
        GlassCard(elevated: true) {
            VStack(spacing: 0) {
                // Top row
                HStack(spacing: 12) {
                    Text(booking.service.serviceType.emoji)
                        .font(.title2)
                        .frame(width: 48, height: 48)
                        .background(Circle().fill(Color.glassSurface))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(booking.service.name)
                            .font(.bodyLarge).fontWeight(.semibold).foregroundColor(.textPrimary)
                        Text(booking.vehicle.nickname)
                            .font(.bodyMedium).foregroundColor(.textSecondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(booking.totalAmount.rupeeString)
                            .font(.titleMedium).fontWeight(.bold).foregroundColor(.textPrimary)
                        StatusBadge(status: booking.status)
                    }
                }
                .padding(14)

                Divider().background(Color.glassBorder).padding(.horizontal, 14)

                // Bottom row
                HStack {
                    Label(booking.scheduledAt.displayDateTime, systemImage: "calendar")
                        .font(.bodyMedium).foregroundColor(.textHint)
                    Spacer()
                    if booking.status == .completed {
                        Button("Rate Service") {}
                            .font(.bodyMedium).fontWeight(.medium).foregroundColor(.primaryOrange)
                    }
                    if booking.isCancellable {
                        Button("Cancel") {}
                            .font(.bodyMedium).fontWeight(.medium).foregroundColor(.errorRed)
                    }
                }
                .padding(.horizontal, 14).padding(.vertical, 10)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(statusColor.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview {
    HistoryView().environmentObject(DemoDataSource.shared)
}
