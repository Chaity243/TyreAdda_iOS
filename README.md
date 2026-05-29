# TyreAdda iOS

A production-ready iOS application for **TyreAdda** — India's on-demand home tyre service platform. Book puncture repairs, wheel balancing, air fills, and more, all at your doorstep.

## Features

- **OTP Authentication** — Phone-number based login with smooth onboarding
- **Garage** — Add and manage multiple vehicles with per-wheel tyre health visualisation
- **Book a Service** — Schedule 6+ tyre services at home with date/time picker and address selection
- **Tyre Shop** — Browse tyres from MRF, CEAT, Apollo, Bridgestone, Michelin and more with brand/size filters
- **Live Tracking** — Real-time mechanic status progression with animated map card
- **Booking History** — Active + past bookings with cancel support
- **Wallet** — In-app wallet balance display
- **Profile** — Edit profile, manage saved addresses, refer & earn
- **Glass-morphism UI** — Dark mode only, consistent with the Android app

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Swift 5.9 |
| UI | SwiftUI |
| Architecture | MVVM + ObservableObject |
| State | @Published, @StateObject, @EnvironmentObject |
| Networking | URLSession (async/await) |
| Auth Storage | UserDefaults / Keychain |
| Navigation | NavigationStack + TabView |
| Minimum iOS | 17.0 |

## Architecture

```
TyreWala/
├── Models/
│   └── Models.swift            # All domain models (User, Vehicle, Booking, ...)
├── Data/
│   └── DemoDataSource.swift    # Demo data layer (API integration in progress)
├── Views/
│   ├── Auth/                   # LoginView, OtpView
│   ├── Onboarding/             # OnboardingView
│   ├── Main/                   # MainTabView (root tab container)
│   ├── Home/                   # HomeView
│   ├── Booking/                # BookingView, BookingViewModel
│   ├── Tracking/               # TrackingView
│   ├── Garage/                 # GarageView, AddVehicleView
│   ├── Shop/                   # TyreShopView, TyreDetailView
│   ├── Profile/                # ProfileView
│   └── Address/                # AddAddressView
├── Components/
│   ├── GlassCard.swift
│   ├── GlassButton.swift
│   └── GlassTextField.swift
├── Theme/
│   └── AppTheme.swift          # Colours, gradients, typography constants
└── TyreWalaApp.swift           # @main entry point, navigation state
```

## API

The app connects to the **TyreAdda REST API** at `https://api.tyreadda.com/api/`.

Authentication uses JWT Bearer tokens returned after OTP verification.

## Getting Started

### Prerequisites

- Xcode 15 or newer
- iOS 17.0+ simulator or device

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/Chaity243/TyreAdda_iOS.git
   cd TyreAdda_iOS
   ```

2. Open in Xcode:
   ```bash
   open TyreWala.xcodeproj
   ```

3. Select a simulator (iPhone 15 Pro or newer recommended) and press **Run** (⌘R).

### Build via CLI

```bash
xcodebuild -project TyreWala.xcodeproj \
           -scheme TyreWala \
           -sdk iphonesimulator \
           -destination "platform=iOS Simulator,name=iPhone 16 Pro" \
           build
```

## Android Companion

The Android version of this app is at:
[github.com/sudhanshu-tyreadda/TyreAdda_Android](https://github.com/sudhanshu-tyreadda/TyreAdda_Android)

Both apps share the same backend API and design language.

## Project Status

> Active development — API integration in progress.

## License

Private / Proprietary — TyreAdda © 2024
