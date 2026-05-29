import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            emoji: "🛞",
            title: "Tyre Services\nat Your Door",
            subtitle: "Book puncture repair, wheel balancing, alignment and more — all from the comfort of your home.",
            gradient: [Color.primaryOrange, Color(red: 0.9, green: 0.4, blue: 0.1)]
        ),
        OnboardingPage(
            emoji: "📍",
            title: "Track Your\nMechanic Live",
            subtitle: "Real-time tracking of your assigned mechanic. Know exactly when they'll arrive.",
            gradient: [Color.tealAccent, Color.purpleAccent]
        ),
        OnboardingPage(
            emoji: "🛒",
            title: "Premium Tyres\nAt Best Prices",
            subtitle: "Shop from top brands like MRF, CEAT, Apollo and Michelin with doorstep fitting.",
            gradient: [Color.purpleAccent, Color(red: 0.4, green: 0.1, blue: 0.8)]
        ),
    ]

    var body: some View {
        ZStack {
            LinearGradient.appBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    if currentPage < pages.count - 1 {
                        Button("Skip") { hasSeenOnboarding = true }
                            .font(.bodyMedium).foregroundColor(.textSecondary)
                            .padding(.horizontal, 20).padding(.top, 16)
                    }
                }

                // Pages
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        OnboardingPageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)

                // Dots
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(i == currentPage ? Color.primaryOrange : Color.glassBorder)
                            .frame(width: i == currentPage ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 32)

                // CTA
                Group {
                    if currentPage < pages.count - 1 {
                        Button {
                            withAnimation { currentPage += 1 }
                        } label: {
                            HStack(spacing: 8) {
                                Text("Next")
                                Image(systemName: "arrow.right")
                            }
                            .font(.bodyLarge).fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 16)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.primaryOrange))
                        }
                    } else {
                        Button {
                            hasSeenOnboarding = true
                        } label: {
                            Text("Get Started 🚀")
                                .font(.bodyLarge).fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity).padding(.vertical, 16)
                                .background(RoundedRectangle(cornerRadius: 14)
                                    .fill(LinearGradient.orangePurple))
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }
}

struct OnboardingPage {
    let emoji: String
    let title: String
    let subtitle: String
    let gradient: [Color]
}

struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            ZStack {
                ForEach([80, 120, 160], id: \.self) { size in
                    Circle()
                        .fill(page.gradient.first?.opacity(0.08) ?? Color.primaryOrange.opacity(0.08))
                        .frame(width: CGFloat(size), height: CGFloat(size))
                }
                ZStack {
                    RoundedRectangle(cornerRadius: 32)
                        .fill(LinearGradient(colors: page.gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 130, height: 130)
                    Text(page.emoji).font(.system(size: 64))
                }
                .shadow(color: page.gradient.first?.opacity(0.4) ?? .clear, radius: 20, y: 8)
            }

            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)

                Text(page.subtitle)
                    .font(.bodyLarge)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
            }
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    OnboardingView()
}
