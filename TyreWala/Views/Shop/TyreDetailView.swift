import SwiftUI

struct TyreDetailView: View {
    let tyre: Tyre
    let onAddToCart: () -> Void

    @Environment(\.dismiss) var dismiss
    @State private var selectedQty = 1
    @State private var addedToCart = false

    var body: some View {
        ZStack {
            LinearGradient.appBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Hero image
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(LinearGradient(
                                colors: [Color(red: 0.08, green: 0.08, blue: 0.16), Color(red: 0.14, green: 0.1, blue: 0.22)],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(height: 220)
                        VStack(spacing: 8) {
                            Text("🛞").font(.system(size: 80))
                            Text(tyre.brand).font(.bodyMedium).foregroundColor(.textSecondary)
                        }

                        if tyre.isOnSale, let disc = tyre.discountPercent {
                            Text("\(disc)% OFF")
                                .font(.system(size: 12, weight: .black))
                                .foregroundColor(.white)
                                .padding(.horizontal, 10).padding(.vertical, 5)
                                .background(Capsule().fill(Color.errorRed))
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                                .padding(16)
                        }
                    }
                    .padding(.horizontal, 20)

                    // Title & price
                    VStack(alignment: .leading, spacing: 12) {
                        Text(tyre.name)
                            .font(.displayMedium).foregroundColor(.textPrimary)

                        HStack(spacing: 12) {
                            Text(tyre.price.rupeeString)
                                .font(.system(size: 28, weight: .bold)).foregroundColor(.primaryOrange)
                            if tyre.isOnSale, let orig = tyre.originalPrice {
                                Text(orig.rupeeString)
                                    .font(.titleMedium).foregroundColor(.textHint).strikethrough()
                            }
                        }

                        // Rating row
                        HStack(spacing: 6) {
                            ForEach(0..<5) { i in
                                Image(systemName: Double(i) < tyre.rating ? "star.fill" : "star")
                                    .font(.system(size: 14))
                                    .foregroundColor(.amberAccent)
                            }
                            Text("\(tyre.rating, specifier: "%.1f")  (\(tyre.reviewCount) reviews)")
                                .font(.bodyMedium).foregroundColor(.textSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)

                    // Specs grid
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Specifications")
                            .font(.titleMedium).foregroundColor(.textPrimary)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            SpecCell(label: "Size", value: tyre.size)
                            SpecCell(label: "Brand", value: tyre.brand)
                            SpecCell(label: "Warranty", value: tyre.warrantyKm)
                            SpecCell(label: "Type", value: tyre.tyreType)
                            SpecCell(label: "Load Index", value: tyre.loadIndex)
                            SpecCell(label: "Speed Rating", value: tyre.speedRating)
                        }
                    }
                    .padding(.horizontal, 20)

                    // Compatibility
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Compatible Vehicles")
                            .font(.titleMedium).foregroundColor(.textPrimary)

                        ForEach(tyre.compatibleVehicles, id: \.self) { v in
                            HStack(spacing: 10) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.greenAccent)
                                Text(v).font(.bodyMedium).foregroundColor(.textSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    // Features
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Key Features")
                            .font(.titleMedium).foregroundColor(.textPrimary)

                        ForEach(tyre.features, id: \.self) { feat in
                            HStack(spacing: 10) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(.primaryOrange)
                                Text(feat).font(.bodyMedium).foregroundColor(.textSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    // Quantity
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Quantity").font(.titleMedium).foregroundColor(.textPrimary)
                        HStack(spacing: 16) {
                            Button { if selectedQty > 1 { selectedQty -= 1 } } label: {
                                Image(systemName: "minus")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.primaryOrange)
                                    .frame(width: 36, height: 36)
                                    .background(Circle().fill(Color.glassSurface)
                                        .overlay(Circle().stroke(Color.glassBorder, lineWidth: 1)))
                            }
                            Text("\(selectedQty)")
                                .font(.titleMedium).fontWeight(.bold).foregroundColor(.textPrimary)
                                .frame(minWidth: 32)
                            Button { selectedQty += 1 } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 36, height: 36)
                                    .background(Circle().fill(Color.primaryOrange))
                            }
                            Spacer()
                            Text("Total: \((tyre.price * Double(selectedQty)).rupeeString)")
                                .font(.titleMedium).fontWeight(.bold).foregroundColor(.textPrimary)
                        }
                    }
                    .padding(.horizontal, 20)

                    // CTA
                    VStack(spacing: 12) {
                        Button {
                            withAnimation { addedToCart = true }
                            onAddToCart()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                addedToCart = false
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: addedToCart ? "checkmark" : "cart.badge.plus")
                                Text(addedToCart ? "Added to Cart!" : "Add to Cart")
                            }
                            .font(.bodyLarge).fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 16)
                            .background(RoundedRectangle(cornerRadius: 14)
                                .fill(addedToCart ? Color.greenAccent : Color.primaryOrange))
                        }
                        .animation(.spring(response: 0.3), value: addedToCart)

                        Button {} label: {
                            HStack(spacing: 10) {
                                Image(systemName: "bolt.fill")
                                Text("Buy Now & Book Fitting")
                            }
                            .font(.bodyLarge).fontWeight(.semibold)
                            .foregroundColor(.primaryOrange)
                            .frame(maxWidth: .infinity).padding(.vertical, 16)
                            .background(RoundedRectangle(cornerRadius: 14)
                                .fill(Color.glassSurface)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.primaryOrange, lineWidth: 1.5)))
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer(minLength: 40)
                }
                .padding(.top, 16)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(tyre.brand)
    }
}

struct SpecCell: View {
    let label: String
    let value: String

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 4) {
                Text(label).font(.labelSmall).foregroundColor(.textHint)
                Text(value).font(.bodyLarge).fontWeight(.semibold).foregroundColor(.textPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
        }
    }
}

#Preview {
    NavigationStack {
        TyreDetailView(tyre: DemoDataSource.shared.tyres[0]) {}
    }
}
