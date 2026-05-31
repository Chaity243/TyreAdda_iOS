import SwiftUI

struct LoginView: View {
    @State private var phoneNumber = ""
    @State private var isLoading = false
    @State private var navigateToOtp = false
    @State private var sessionToken = ""       // MVP: holds OTP returned by API
    @State private var errorMessage: String? = nil
    @FocusState private var isFocused: Bool
    @EnvironmentObject var api: APIRepository

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.appBackground.ignoresSafeArea()

                // Decorative circles
                Circle()
                    .fill(Color.primaryOrange.opacity(0.12))
                    .frame(width: 280, height: 280)
                    .blur(radius: 40)
                    .offset(x: 120, y: -200)

                Circle()
                    .fill(Color.purpleAccent.opacity(0.10))
                    .frame(width: 240, height: 240)
                    .blur(radius: 40)
                    .offset(x: -100, y: 300)

                VStack(spacing: 0) {
                    Spacer()

                    // Logo
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient.orangePurple)
                                .frame(width: 90, height: 90)
                            Image(systemName: "wrench.adjustable.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.white)
                        }

                        VStack(spacing: 6) {
                            Text("TyreWala")
                                .font(.displayLarge)
                                .foregroundColor(.primaryOrange)
                            Text("Your Mobile Tyre Expert")
                                .font(.bodyLarge)
                                .foregroundColor(.textSecondary)
                        }

                        HStack(spacing: 8) {
                            ForEach(["🏠 Home Service", "⚡ 30 Min", "⭐ 4.9 Rated"], id: \.self) { badge in
                                Text(badge)
                                    .font(.labelSmall)
                                    .foregroundColor(.textSecondary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(
                                        Capsule().stroke(Color.glassBorder, lineWidth: 1)
                                    )
                            }
                        }
                    }

                    Spacer()

                    // Login card
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Enter your mobile number")
                                .font(.titleMedium)
                                .foregroundColor(.textPrimary)
                            Text("We'll send you a one-time verification code")
                                .font(.bodyMedium)
                                .foregroundColor(.textSecondary)
                        }

                        // Phone field
                        HStack(spacing: 0) {
                            Text("+91")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.primaryOrange)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 14)
                                .background(
                                    UnevenRoundedRectangle(topLeadingRadius: 12, bottomLeadingRadius: 12)
                                        .fill(Color.glassSurface)
                                )

                            Rectangle().fill(Color.glassBorder).frame(width: 1).frame(height: 24)

                            TextField("10-digit mobile number", text: $phoneNumber)
                                .keyboardType(.numberPad)
                                .foregroundColor(.textPrimary)
                                .tint(.primaryOrange)
                                .focused($isFocused)
                                .onChange(of: phoneNumber) { _, v in
                                    if v.count > 10 { phoneNumber = String(v.prefix(10)) }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 14)
                                .background(
                                    UnevenRoundedRectangle(bottomTrailingRadius: 12, topTrailingRadius: 12)
                                        .fill(Color.glassSurface)
                                )
                        }
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(isFocused ? Color.primaryOrange : Color.glassBorder, lineWidth: 1)
                        )

                        GlassButton(title: "Send OTP", isLoading: isLoading) {
                            sendOtp()
                        }

                        Text("By continuing, you agree to our Terms of Service and Privacy Policy")
                            .font(.labelSmall)
                            .foregroundColor(.textHint)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(24)
                    .glassCard()
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .onAppear { isFocused = true }
            .navigationDestination(isPresented: $navigateToOtp) {
                OtpView(phoneNumber: phoneNumber, sessionToken: sessionToken)
            }
        }
    }

    private func sendOtp() {
        guard phoneNumber.count == 10 else { return }
        isLoading = true
        errorMessage = nil
        Task {
            let otp = await api.sendOtp(phone: phoneNumber)
            isLoading = false
            // In MVP the API returns the OTP in the response body
            sessionToken = otp ?? ""
            navigateToOtp = true
        }
    }
}

#Preview {
    LoginView()
}
