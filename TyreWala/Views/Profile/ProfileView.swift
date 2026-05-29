import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var data: DemoDataSource
    @State private var showEditProfile = false
    @State private var showAddAddress = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.appBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Header
                        profileHeader

                        // Stats row
                        statsRow

                        // Saved Addresses
                        addressSection

                        // Menu items
                        menuSection

                        Spacer(minLength: 100)
                    }
                    .padding(.top, 16)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showEditProfile) {
                EditProfileView()
            }
            .sheet(isPresented: $showAddAddress) {
                AddAddressView()
            }
        }
    }

    // MARK: - Profile Header

    private var profileHeader: some View {
        GlassCard(elevated: true) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(LinearGradient.orangePurple)
                        .frame(width: 72, height: 72)
                    Text(data.currentUser.name.prefix(1).uppercased())
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(data.currentUser.name)
                        .font(.titleMedium).fontWeight(.bold).foregroundColor(.textPrimary)
                    Text(data.currentUser.phone)
                        .font(.bodyMedium).foregroundColor(.textSecondary)
                    if let email = data.currentUser.email {
                        Text(email)
                            .font(.bodyMedium).foregroundColor(.textHint)
                    }
                }

                Spacer()

                Button { showEditProfile = true } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primaryOrange)
                        .padding(10)
                        .background(Circle().fill(Color.primaryOrange.opacity(0.12)))
                }
            }
            .padding(16)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatCard(value: "\(data.bookings.count)", label: "Bookings", color: .primaryOrange)
            StatCard(value: "\(data.vehicles.count)", label: "Vehicles", color: .tealAccent)
            StatCard(value: data.currentUser.walletBalance.rupeeString, label: "Wallet", color: .greenAccent)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Address Section

    private var addressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Saved Addresses")
                    .font(.titleMedium).foregroundColor(.textPrimary)
                Spacer()
                Button { showAddAddress = true } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text("Add")
                    }
                    .font(.bodyMedium).fontWeight(.semibold)
                    .foregroundColor(.primaryOrange)
                }
            }
            .padding(.horizontal, 20)

            if data.addresses.isEmpty {
                GlassCard {
                    HStack {
                        Image(systemName: "mappin.slash").foregroundColor(.textHint)
                        Text("No saved addresses").font(.bodyMedium).foregroundColor(.textHint)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 20)
            } else {
                ForEach(data.addresses) { address in
                    AddressRow(address: address)
                        .padding(.horizontal, 20)
                }
            }
        }
    }

    // MARK: - Menu Section

    private var menuSection: some View {
        VStack(spacing: 2) {
            MenuGroup {
                MenuItem(icon: "bell.fill", iconColor: .purpleAccent, title: "Notifications", subtitle: "Manage alerts")
                MenuItem(icon: "shield.fill", iconColor: .tealAccent, title: "Privacy & Security", subtitle: "Account protection")
                MenuItem(icon: "questionmark.circle.fill", iconColor: .amberAccent, title: "Help & Support", subtitle: "FAQs and contact")
                MenuItem(icon: "star.fill", iconColor: .primaryOrange, title: "Rate the App", subtitle: "Share your feedback")
                MenuItem(icon: "square.and.arrow.up.fill", iconColor: .greenAccent, title: "Share App", subtitle: "Invite friends")
            }

            MenuGroup {
                MenuItem(icon: "rectangle.portrait.and.arrow.right.fill", iconColor: .errorRed, title: "Sign Out", subtitle: nil, destructive: true)
            }
            .padding(.top, 8)
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Sub-components

struct StatCard: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        GlassCard {
            VStack(spacing: 6) {
                Text(value)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(color)
                Text(label)
                    .font(.labelSmall)
                    .foregroundColor(.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
    }
}

struct AddressRow: View {
    let address: Address

    var icon: String {
        switch address.label.lowercased() {
        case "home": return "house.fill"
        case "office", "work": return "briefcase.fill"
        default: return "mappin.fill"
        }
    }

    var body: some View {
        GlassCard {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(.primaryOrange)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color.primaryOrange.opacity(0.12)))

                VStack(alignment: .leading, spacing: 3) {
                    Text(address.label)
                        .font(.bodyLarge).fontWeight(.semibold).foregroundColor(.textPrimary)
                    Text(address.fullAddress)
                        .font(.bodyMedium).foregroundColor(.textSecondary)
                        .lineLimit(2)
                }
                Spacer()
            }
            .padding(12)
        }
    }
}

struct MenuGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        GlassCard(elevated: true) {
            VStack(spacing: 0) {
                content
            }
        }
    }
}

struct MenuItem: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String?
    var destructive: Bool = false

    var body: some View {
        Button {} label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundColor(destructive ? .errorRed : iconColor)
                    .frame(width: 36, height: 36)
                    .background(RoundedRectangle(cornerRadius: 10)
                        .fill((destructive ? Color.errorRed : iconColor).opacity(0.12)))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.bodyLarge)
                        .foregroundColor(destructive ? .errorRed : .textPrimary)
                    if let sub = subtitle {
                        Text(sub).font(.bodyMedium).foregroundColor(.textHint)
                    }
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.textHint)
            }
            .padding(.horizontal, 14).padding(.vertical, 12)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.glassBorder)
                .frame(height: 0.5)
                .padding(.leading, 64)
        }
    }
}

// MARK: - Edit Profile View

struct EditProfileView: View {
    @EnvironmentObject var data: DemoDataSource
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var email = ""
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.appBackground.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 24) {
                    // Avatar
                    HStack {
                        Spacer()
                        ZStack {
                            Circle()
                                .fill(LinearGradient.orangePurple)
                                .frame(width: 90, height: 90)
                            Text(name.prefix(1).uppercased())
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.white)

                            Circle()
                                .fill(Color.primaryOrange)
                                .frame(width: 28, height: 28)
                                .overlay(Image(systemName: "camera.fill").font(.system(size: 12)).foregroundColor(.white))
                                .offset(x: 28, y: 28)
                        }
                        Spacer()
                    }
                    .padding(.top, 20)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Full Name").font(.bodyMedium).foregroundColor(.textSecondary)
                        GlassTextField(placeholder: "Your name", text: $name)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Email Address").font(.bodyMedium).foregroundColor(.textSecondary)
                        GlassTextField(placeholder: "you@email.com", text: $email, keyboardType: .emailAddress)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Phone Number").font(.bodyMedium).foregroundColor(.textSecondary)
                        GlassTextField(placeholder: data.currentUser.phone, text: .constant(data.currentUser.phone))
                            .disabled(true)
                            .opacity(0.6)
                    }

                    GlassButton(title: "Save Changes", isLoading: isLoading) { saveProfile() }

                    Spacer()
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }.foregroundColor(.primaryOrange)
                }
            }
        }
        .onAppear {
            name = data.currentUser.name
            email = data.currentUser.email ?? ""
        }
    }

    func saveProfile() {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            data.updateUser(name: name, email: email.isEmpty ? nil : email)
            isLoading = false
            dismiss()
        }
    }
}

#Preview {
    ProfileView().environmentObject(DemoDataSource.shared)
}
