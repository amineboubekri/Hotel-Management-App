# 🏨 Hotel Management Flutter App

A complete production-ready Flutter mobile application for Hotel Management with room reservations, restaurant ordering, user accounts, admin management, analytics, and Stripe payments.

## 🚀 Quick Start

### Prerequisites

- Flutter SDK 3.x (latest stable)
- Firebase project configured
- Stripe account (for payments)

### Installation

1. **Clone and install dependencies:**
   ```bash
   cd Project_Flutter
   flutter pub get
   ```

2. **Configure Firebase:**
   - Run `flutterfire configure` to generate `firebase_options.dart`
   - Ensure `android/app/google-services.json` exists (download from Firebase Console)
   - For iOS: Add `GoogleService-Info.plist` to Xcode project

3. **Configure Stripe:**
   - Get your Stripe test publishable key from [Stripe Dashboard](https://dashboard.stripe.com/test/apikeys)
   - Update `lib/main.dart`:
     ```dart
     Stripe.publishableKey = 'pk_test_YOUR_KEY_HERE';
     ```

4. **Deploy Cloud Functions (for payments):**
   ```bash
   cd functions
   npm install
   firebase functions:config:set stripe.secret="sk_test_YOUR_SECRET_KEY"
   npm run build
   firebase deploy --only functions
   ```

### Run the App

**Android:**
```bash
flutter run
```

**iOS (macOS only):**
```bash
flutter run
```

**Web:**
```bash
flutter run -d chrome
```

## 📖 Documentation

- **[Firebase Setup Guide](README.md#firebase-configuration)** - Complete Firebase configuration instructions
- **[Testing Guide](TESTING_GUIDE.md)** - Step-by-step testing instructions for all features

## 🏗️ Architecture

- **State Management:** Riverpod
- **Navigation:** GoRouter
- **Backend:** Firebase (Auth, Firestore, Storage, Functions, Messaging)
- **Payments:** Stripe
- **Architecture:** Clean Architecture (Domain, Data, Presentation layers)

## 📱 Features

- ✅ Authentication (Email/Password, Google Sign-In)
- ✅ Room Management & Reservations
- ✅ Restaurant Menu & Ordering
- ✅ Hotel Services (Spa, Laundry, Taxi, Room Service)
- ✅ Stripe Payment Integration
- ✅ Admin Dashboard with Analytics
- ✅ Role-based Access Control (Guest, Staff, Admin)

## 🧪 Testing

See [TESTING_GUIDE.md](TESTING_GUIDE.md) for detailed testing instructions.

## 📝 License

This project is for educational purposes.

