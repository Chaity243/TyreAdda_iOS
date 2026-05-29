import SwiftUI

struct AddAddressView: View {
    @EnvironmentObject var data: DemoDataSource
    @Environment(\.dismiss) var dismiss

    @State private var label = "Home"
    @State private var line1 = ""
    @State private var line2 = ""
    @State private var city = ""
    @State private var state = ""
    @State private var pincode = ""
    @State private var isLoading = false
    @State private var error: String? = nil

    private let labels = ["Home", "Office", "Parents", "Partner", "Other"]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Add New Address")
                            .font(.displayMedium).foregroundColor(.textPrimary)
                            .padding(.top, 20)

                        // Label selector
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Address Label").font(.bodyMedium).foregroundColor(.textSecondary)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(labels, id: \.self) { lbl in
                                        Button { label = lbl } label: {
                                            HStack(spacing: 6) {
                                                Image(systemName: labelIcon(lbl))
                                                    .font(.system(size: 13))
                                                Text(lbl).font(.bodyMedium).fontWeight(.medium)
                                            }
                                            .foregroundColor(label == lbl ? .white : .textSecondary)
                                            .padding(.horizontal, 14).padding(.vertical, 8)
                                            .background(
                                                Capsule()
                                                    .fill(label == lbl ? Color.primaryOrange : Color.glassSurface)
                                                    .overlay(Capsule().stroke(label == lbl ? Color.primaryOrange : Color.glassBorder, lineWidth: 1))
                                            )
                                        }
                                    }
                                }
                            }
                        }

                        inputField("Street / Flat / Building", placeholder: "e.g. Flat 4B, Sunrise Apartments", text: $line1)
                        inputField("Landmark (optional)", placeholder: "e.g. Near Metro Station", text: $line2)

                        HStack(spacing: 12) {
                            inputField("City", placeholder: "New Delhi", text: $city)
                            inputField("State", placeholder: "Delhi", text: $state)
                        }

                        inputField("Pincode", placeholder: "110001", text: $pincode, keyboard: .numberPad)

                        if let err = error {
                            Text(err).font(.bodyMedium).foregroundColor(.errorRed)
                        }

                        GlassButton(title: "Save Address", isLoading: isLoading) { saveAddress() }

                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }.foregroundColor(.primaryOrange)
                }
            }
        }
    }

    @ViewBuilder
    func inputField(_ label: String, placeholder: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.bodyMedium).foregroundColor(.textSecondary)
            GlassTextField(placeholder: placeholder, text: text, keyboardType: keyboard)
        }
    }

    func labelIcon(_ lbl: String) -> String {
        switch lbl {
        case "Home": return "house.fill"
        case "Office", "Work": return "briefcase.fill"
        case "Parents": return "heart.fill"
        case "Partner": return "person.2.fill"
        default: return "mappin.fill"
        }
    }

    func saveAddress() {
        guard !line1.isEmpty && !city.isEmpty && !pincode.isEmpty else {
            error = "Please fill in street, city, and pincode"
            return
        }
        guard pincode.count == 6 else {
            error = "Pincode must be 6 digits"
            return
        }
        isLoading = true
        error = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            let addr = Address(
                id: UUID().uuidString,
                label: label,
                line1: line1,
                line2: line2.isEmpty ? nil : line2,
                city: city,
                state: state,
                pincode: pincode,
                isDefault: data.addresses.isEmpty
            )
            data.addAddress(addr)
            isLoading = false
            dismiss()
        }
    }
}

#Preview {
    AddAddressView().environmentObject(DemoDataSource.shared)
}
