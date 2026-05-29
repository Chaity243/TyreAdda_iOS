import SwiftUI

struct TyreShopView: View {
    @EnvironmentObject var data: DemoDataSource
    @State private var searchText = ""
    @State private var selectedBrand: String? = nil
    @State private var selectedSize: String? = nil
    @State private var selectedTyre: Tyre? = nil
    @State private var cartCount = 0

    private var brands: [String] { Array(Set(data.tyres.map(\.brand))).sorted() }
    private var sizes: [String] { Array(Set(data.tyres.map(\.size))).sorted() }

    private var filtered: [Tyre] {
        data.tyres.filter { tyre in
            let matchSearch = searchText.isEmpty ||
                tyre.name.localizedCaseInsensitiveContains(searchText) ||
                tyre.brand.localizedCaseInsensitiveContains(searchText)
            let matchBrand = selectedBrand == nil || tyre.brand == selectedBrand
            let matchSize = selectedSize == nil || tyre.size == selectedSize
            return matchSearch && matchBrand && matchSize
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.appBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Tyre Shop").font(.displayMedium).foregroundColor(.textPrimary)
                            Text("\(filtered.count) tyres available")
                                .font(.bodyMedium).foregroundColor(.textSecondary)
                        }
                        Spacer()
                        if cartCount > 0 {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: "cart.fill")
                                    .font(.title3).foregroundColor(.primaryOrange)
                                Text("\(cartCount)")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 16, height: 16)
                                    .background(Circle().fill(Color.errorRed))
                                    .offset(x: 6, y: -6)
                            }
                            .padding(10)
                            .background(Circle().fill(Color.glassSurface))
                        }
                    }
                    .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 12)

                    // Search bar
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundColor(.textHint)
                        TextField("Search tyres...", text: $searchText)
                            .font(.bodyMedium).foregroundColor(.textPrimary)
                            .tint(.primaryOrange)
                        if !searchText.isEmpty {
                            Button { searchText = "" } label: {
                                Image(systemName: "xmark.circle.fill").foregroundColor(.textHint)
                            }
                        }
                    }
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.glassSurface)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.glassBorder, lineWidth: 1)))
                    .padding(.horizontal, 20).padding(.bottom, 10)

                    // Brand filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(title: "All Brands", isSelected: selectedBrand == nil) {
                                selectedBrand = nil
                            }
                            ForEach(brands, id: \.self) { brand in
                                FilterChip(title: brand, isSelected: selectedBrand == brand) {
                                    selectedBrand = selectedBrand == brand ? nil : brand
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 8)

                    // Size filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(title: "All Sizes", isSelected: selectedSize == nil) {
                                selectedSize = nil
                            }
                            ForEach(sizes, id: \.self) { sz in
                                FilterChip(title: sz, isSelected: selectedSize == sz) {
                                    selectedSize = selectedSize == sz ? nil : sz
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 12)

                    // Grid
                    if filtered.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Text("🔍").font(.system(size: 60))
                            Text("No tyres found").font(.titleMedium).foregroundColor(.textPrimary)
                            Text("Try different filters").font(.bodyMedium).foregroundColor(.textSecondary)
                        }
                        Spacer()
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                                ForEach(filtered) { tyre in
                                    TyreCard(tyre: tyre) {
                                        selectedTyre = tyre
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 100)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(item: $selectedTyre) { tyre in
                TyreDetailView(tyre: tyre) { cartCount += 1 }
            }
        }
    }
}

// MARK: - Tyre Card

struct TyreCard: View {
    let tyre: Tyre
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            GlassCard(elevated: true) {
                VStack(alignment: .leading, spacing: 0) {
                    // Tyre image placeholder
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(LinearGradient(colors: [Color(red: 0.08, green: 0.08, blue: 0.12), Color(red: 0.12, green: 0.1, blue: 0.18)],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(height: 100)
                        VStack(spacing: 4) {
                            Text("🛞").font(.system(size: 42))
                            Text(tyre.brand).font(.labelSmall).foregroundColor(.textHint)
                        }

                        if tyre.isOnSale {
                            Text("SALE")
                                .font(.system(size: 9, weight: .black))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6).padding(.vertical, 3)
                                .background(Capsule().fill(Color.errorRed))
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                                .padding(8)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    VStack(alignment: .leading, spacing: 6) {
                        Text(tyre.name)
                            .font(.bodyMedium).fontWeight(.semibold).foregroundColor(.textPrimary)
                            .lineLimit(2)
                            .frame(minHeight: 36, alignment: .topLeading)

                        Text(tyre.size)
                            .font(.labelSmall).foregroundColor(.textSecondary)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Capsule().fill(Color.glassSurface))

                        HStack(spacing: 4) {
                            Text(tyre.price.rupeeString)
                                .font(.titleMedium).fontWeight(.bold).foregroundColor(.primaryOrange)
                            if tyre.isOnSale, let orig = tyre.originalPrice {
                                Text(orig.rupeeString)
                                    .font(.labelSmall).foregroundColor(.textHint)
                                    .strikethrough()
                            }
                        }

                        // Star rating
                        HStack(spacing: 2) {
                            ForEach(0..<5) { i in
                                Image(systemName: Double(i) < tyre.rating ? "star.fill" : "star")
                                    .font(.system(size: 10))
                                    .foregroundColor(.amberAccent)
                            }
                            Text("(\(tyre.reviewCount))").font(.labelSmall).foregroundColor(.textHint)
                        }
                    }
                    .padding(10)
                }
            }
        }
    }
}

#Preview {
    TyreShopView().environmentObject(DemoDataSource.shared)
}
