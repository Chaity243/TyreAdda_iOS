import SwiftUI

struct OtpView: View {
    let phoneNumber: String
    let sessionToken: String

    @AppStorage("isLoggedIn") private var isLoggedIn = false
    @EnvironmentObject var api: APIRepository
    @State private var otpDigits = Array(repeating: "", count: 6)
    @State private var isLoading = false
    @State private var resendCountdown = 60
    @State private var errorMessage: String? = nil
    @FocusState private var focusedIndex: Int?

    private var otp: String { otpDigits.joined() }

    var body: some View {
        ZStack {
            LinearGradient.appBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 32) {
                // Header
                VStack(alignment: .leading, spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(LinearGradient.orangePurple)
                            .frame(width: 64, height: 64)
                        Image(systemName: "lock.open.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                    }

                    Text("Verify OTP")
                        .font(.displayMedium)
                        .foregroundColor(.textPrimary)

                    Text("Enter the 6-digit code sent to")
                        .font(.bodyLarge)
                        .foregroundColor(.textSecondary)
                    Text("+91 \(phoneNumber)")
                        .font(.bodyLarge)
                        .foregroundColor(.primaryOrange)
                        .fontWeight(.semibold)
                }
                .padding(.top, 40)

                // OTP boxes
                HStack(spacing: 10) {
                    ForEach(0..<6, id: \.self) { i in
                        OtpBox(
                            digit: $otpDigits[i],
                            isFocused: focusedIndex == i,
                            onFocus: { focusedIndex = i },
                            onNext: {
                                if i < 5 { focusedIndex = i + 1 }
                                else { focusedIndex = nil; verifyOtp() }
                            },
                            onPrev: { if i > 0 { focusedIndex = i - 1 } }
                        )
                    }
                }

                if let error = errorMessage {
                    Text(error)
                        .font(.bodyMedium)
                        .foregroundColor(.errorRed)
                }

                // Hint (MVP: OTP shown in response; production: arrives via SMS)
                if !sessionToken.isEmpty {
                    Text("OTP: \(sessionToken)")
                        .font(.labelSmall)
                        .foregroundColor(.amberAccent)
                        .frame(maxWidth: .infinity)
                }

                GlassButton(title: "Verify OTP", isLoading: isLoading) { verifyOtp() }

                // Resend
                HStack {
                    Spacer()
                    if resendCountdown > 0 {
                        Text("Resend OTP in \(resendCountdown)s")
                            .font(.bodyMedium)
                            .foregroundColor(.textHint)
                    } else {
                        Button("Resend OTP") { resendCountdown = 60; startTimer() }
                            .font(.bodyMedium)
                            .foregroundColor(.primaryOrange)
                    }
                    Spacer()
                }

                Spacer()
            }
            .padding(.horizontal, 24)
        }
        .navigationBarBackButtonHidden(false)
        .onAppear {
            focusedIndex = 0
            startTimer()
        }
    }

    private func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if resendCountdown > 0 { resendCountdown -= 1 } else { timer.invalidate() }
        }
    }

    private func verifyOtp() {
        guard otp.count == 6 else { return }
        isLoading = true
        errorMessage = nil
        Task {
            let success = await api.verifyOtp(phone: phoneNumber, otp: otp)
            isLoading = false
            if success {
                isLoggedIn = true
            } else {
                errorMessage = api.errorMessage ?? "Verification failed. Please try again."
            }
        }
    }
}

struct OtpBox: View {
    @Binding var digit: String
    let isFocused: Bool
    let onFocus: () -> Void
    let onNext: () -> Void
    let onPrev: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        TextField("", text: $digit)
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .font(.system(size: 22, weight: .bold))
            .foregroundColor(.textPrimary)
            .tint(.primaryOrange)
            .frame(width: 46, height: 56)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.glassSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isFocused ? Color.primaryOrange : Color.glassBorder,
                                    lineWidth: isFocused ? 1.5 : 1)
                    )
            )
            .focused($focused)
            .onChange(of: focused) { _, v in if v { onFocus() } }
            .onChange(of: digit) { _, v in
                if v.count > 1 { digit = String(v.last ?? Character("")) }
                if !v.isEmpty { onNext() }
                if v.isEmpty { onPrev() }
            }
    }
}

#Preview {
    NavigationStack {
        OtpView(phoneNumber: "9876543210", sessionToken: "demo")
    }
}
