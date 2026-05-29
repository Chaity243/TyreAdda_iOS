import SwiftUI

// MARK: - Glass Button

struct GlassButton: View {
    let title: String
    var isLoading: Bool = false
    var isOutline: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView().tint(.white).scaleEffect(0.9)
                } else {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                Group {
                    if isOutline {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.primaryOrange, lineWidth: 1.5)
                            .background(Color.primaryOrange.opacity(0.08)
                                .clipShape(RoundedRectangle(cornerRadius: 14)))
                    } else {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(LinearGradient(
                                colors: [Color.primaryOrange, Color(red: 1.0, green: 0.55, blue: 0.17)],
                                startPoint: .leading, endPoint: .trailing))
                    }
                }
            )
        }
        .disabled(isLoading)
        .opacity(isLoading ? 0.7 : 1)
    }
}

// MARK: - Glass Text Field

struct GlassTextField: View {
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false

    var body: some View {
        Group {
            if isSecure {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
                    .keyboardType(keyboardType)
            }
        }
        .foregroundColor(.textPrimary)
        .tint(.primaryOrange)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.glassSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.glassBorder, lineWidth: 1)
                )
        )
    }
}

// MARK: - Glass Card

struct GlassCard<Content: View>: View {
    var elevated: Bool = false
    @ViewBuilder let content: Content

    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.glassBorder, lineWidth: 1)
                    )
            )
            .shadow(color: elevated ? Color.black.opacity(0.25) : .clear,
                    radius: 8, x: 0, y: 4)
    }
}

// MARK: - Status Badge

struct StatusBadge: View {
    let status: BookingStatus

    var color: Color {
        switch status {
        case .pending: return .amberAccent
        case .confirmed: return .tealAccent
        case .mechanicAssigned, .mechanicOnWay: return .primaryOrange
        case .inProgress: return .purpleAccent
        case .completed: return .greenAccent
        case .cancelled: return .errorRed
        }
    }

    var body: some View {
        Text(status.displayName.uppercased())
            .font(.labelSmall)
            .fontWeight(.bold)
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.15))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(color.opacity(0.3), lineWidth: 1))
            )
    }
}

// MARK: - Loading Overlay

struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            ProgressView()
                .tint(.primaryOrange)
                .scaleEffect(1.5)
        }
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    var action: String? = nil
    var onAction: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.titleMedium)
                .foregroundColor(.textPrimary)
            Spacer()
            if let action, let onAction {
                Button(action: onAction) {
                    Text(action)
                        .font(.bodyMedium)
                        .foregroundColor(.primaryOrange)
                }
            }
        }
    }
}

// MARK: - Star Rating

struct StarRating: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: "star.fill")
                .font(.system(size: 11))
                .foregroundColor(.amberAccent)
            Text(String(format: "%.1f", rating))
                .font(.labelSmall)
                .foregroundColor(.amberAccent)
        }
    }
}

// MARK: - Price Tag

struct PriceTag: View {
    let amount: Double
    var originalAmount: Double? = nil
    var size: CGFloat = 16

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(amount.rupeeString)
                .font(.system(size: size, weight: .bold))
                .foregroundColor(.primaryOrange)
            if let original = originalAmount, original > amount {
                Text(original.rupeeString)
                    .font(.system(size: size - 3))
                    .foregroundColor(.textHint)
                    .strikethrough()
            }
        }
    }
}
