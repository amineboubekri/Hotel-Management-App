# 🧪 Testing Guide - Hotel Management Flutter App

This guide walks you through running and testing the Hotel Management app on different platforms.

---

## 📋 Prerequisites Checklist

Before running the app, ensure you have:

- [ ] **Flutter SDK** installed (3.x stable)
- [ ] **Firebase project** created and configured
- [ ] **Firebase config files** in place:
  - [ ] `lib/firebase_options.dart` (generated via `flutterfire configure`)
  - [ ] `android/app/google-services.json` (for Android)
  - [ ] `ios/Runner/GoogleService-Info.plist` (for iOS, if testing on iOS)
- [ ] **Stripe test keys** (for payment testing)
- [ ] **Android Studio** or **VS Code** with Flutter extensions
- [ ] **Android emulator** or **physical device** (for Android testing)
- [ ] **Xcode** (for iOS testing, macOS only)

---

## 🚀 Quick Start - Running the App

### Step 1: Install Dependencies

```bash
cd C:\Users\aminb\OneDrive\Bureau\Studies\2025-2026\Flutter\Project_Flutter
flutter pub get
```

### Step 2: Configure Stripe (Required for Payments)

1. **Get your Stripe test keys:**
   - Go to [Stripe Dashboard](https://dashboard.stripe.com/test/apikeys)
   - Copy your **Publishable key** (starts with `pk_test_...`)

2. **Update `lib/main.dart`:**
   ```dart
   Stripe.publishableKey = 'pk_test_YOUR_ACTUAL_KEY_HERE';
   ```

### Step 3: Verify Firebase Configuration

Check that `lib/firebase_options.dart` exists and contains your Firebase project details.

If missing, run:
```bash
flutterfire configure
```

### Step 4: Run on Android

**Option A: Using Android Emulator**
```bash
# List available devices
flutter devices

# Start an emulator (if not already running)
# Then run:
flutter run
```

**Option B: Using Physical Android Device**
1. Enable **Developer Options** and **USB Debugging** on your phone
2. Connect via USB
3. Run:
```bash
flutter devices  # Verify device is detected
flutter run
```

### Step 5: Run on iOS (macOS only)

```bash
# Open iOS Simulator
open -a Simulator

# Run the app
flutter run
```

### Step 6: Run on Web (Optional)

```bash
flutter run -d chrome
```

---

## 🧪 Testing Each Feature Module

### 1. Authentication Module

**Test Flow:**
1. **Launch app** → Should show `AuthGateScreen` (checks if user is logged in)
2. **Sign In Screen:**
   - Tap "Sign In" or navigate to `/sign-in`
   - Enter email/password (create a test account first in Firebase Console)
   - Or test **Google Sign-In** button
3. **Expected Result:**
   - After successful login, should redirect to:
     - **Guest/Staff** → `/rooms` (Rooms Overview)
     - **Admin** → `/admin` (Admin Dashboard)

**Manual Test Accounts:**
- Create test users in Firebase Console → Authentication → Add user
- Or use the app's registration flow (if implemented)

---

### 2. Rooms Module

**Test Flow:**
1. **View Rooms:**
   - Navigate to `/rooms` (should be default for guests)
   - Should see a grid/list of rooms from Firestore
   - Each room card shows: image, name, type, price, capacity

2. **Create Test Room Data (Firebase Console):**
   - Go to Firestore → `rooms` collection
   - Add a document with:
     ```json
     {
       "name": "Deluxe Suite",
       "type": "suite",
       "pricePerNight": 150.0,
       "capacity": 2,
       "description": "Spacious suite with ocean view",
       "imageUrl": "https://example.com/image.jpg",
       "available": true,
       "amenities": ["WiFi", "TV", "Mini Bar"]
     }
     ```

3. **Reserve a Room:**
   - Tap on a room card
   - Should navigate to `/rooms/reserve/:roomId`
   - Fill in:
     - Check-in date
     - Check-out date
     - Number of guests
   - Tap "Create Reservation"
   - Should redirect to payment review screen

---

### 3. Reservations Module

**Test Flow:**
1. **View Reservation History:**
   - Navigate to `/rooms/history`
   - Should show list of user's reservations

2. **Create Reservation:**
   - From room detail → reservation form
   - Complete the form and submit
   - Should create a reservation with status `pendingPayment`

---

### 4. Payment Module (Stripe)

**⚠️ Requires Stripe Configuration:**

1. **Set up Stripe Cloud Function:**
   ```bash
   cd functions
   npm install
   firebase functions:config:set stripe.secret="sk_test_YOUR_SECRET_KEY"
   npm run build
   firebase deploy --only functions
   ```

2. **Test Payment Flow:**
   - After creating a reservation, you'll be redirected to `/payment-review`
   - Review payment details
   - Tap "Pay with Card"
   - Stripe PaymentSheet should appear
   - Use test card: `4242 4242 4242 4242`
     - Expiry: Any future date (e.g., `12/25`)
     - CVC: Any 3 digits (e.g., `123`)
     - ZIP: Any 5 digits (e.g., `12345`)
   - Confirm payment
   - Should redirect to `/payment-success`

3. **Verify Payment Record:**
   - Check Firestore → `payments` collection
   - Should see a document with:
     - `status: "success"`
     - `amount`, `currency`, `userId`
     - `relatedReservationId` linked to your reservation

---

### 5. Restaurant Module

**Test Flow:**
1. **View Menu:**
   - Navigate to `/restaurant`
   - Should show menu items grouped by category

2. **Create Test Menu Items (Firebase Console):**
   - Go to Firestore → `restaurant_menu` collection
   - Add documents:
     ```json
     {
       "name": "Caesar Salad",
       "description": "Fresh romaine lettuce with caesar dressing",
       "price": 12.99,
       "category": "Salads",
       "imageUrl": "https://example.com/salad.jpg",
       "available": true
     }
     ```

3. **Add to Cart (if implemented):**
   - Tap "Add" button on menu items
   - Cart should update

---

### 6. Services Module

**Test Flow:**
1. **View Services:**
   - Navigate to `/services`
   - Should see 4 service cards: Spa, Laundry, Taxi, Room Service

2. **Request a Service:**
   - Tap on a service card (e.g., "Spa")
   - Fill in service request form:
     - Room number
     - Notes/description
     - Optional: preferred date/time
   - Submit
   - Should create a document in Firestore → `service_requests`

3. **View Service Requests (Admin/Staff):**
   - Navigate to `/admin/service-requests`
   - Should see list of all service requests
   - Can update status (Pending → In Progress → Completed)

---

### 7. Admin Dashboard

**Test Flow:**
1. **Access Admin Dashboard:**
   - Must be logged in as a user with `role: "admin"` in Firestore
   - Navigate to `/admin`

2. **View KPIs:**
   - Should see cards showing:
     - Today's reservations
     - This week's reservations
     - This month's reservations
     - Revenue this month
     - Occupancy rate today
     - Payments today

3. **View Charts:**
   - Should see a line chart showing reservations over last 7 days

4. **Update User Role (Firebase Console):**
   - Go to Firestore → `users` collection
   - Find your user document (by `userId`)
   - Update field: `role: "admin"`

---

## 🔍 Debugging Tips

### Check Firebase Connection

```dart
// Add this temporarily in main.dart to verify Firebase init
print('Firebase initialized: ${Firebase.apps.isNotEmpty}');
```

### Check Authentication State

```dart
// In any screen, add:
final user = FirebaseAuth.instance.currentUser;
print('Current user: ${user?.email}');
```

### View Firestore Data

- Use Firebase Console → Firestore Database
- Check collections: `users`, `rooms`, `reservations`, `payments`, `service_requests`, `restaurant_menu`

### Check Stripe Logs

- Stripe Dashboard → Developers → Logs
- View API requests and responses

---

## 🐛 Common Issues & Solutions

### Issue: "No Firebase App '[DEFAULT]' has been created"

**Solution:**
- Ensure `Firebase.initializeApp()` is called in `main()` before `runApp()`
- Verify `firebase_options.dart` exists and is imported

### Issue: "Missing google-services.json"

**Solution:**
1. Download from Firebase Console → Project Settings → Your apps → Android
2. Place in `android/app/google-services.json`
3. Rebuild: `flutter clean && flutter pub get && flutter run`

### Issue: "Stripe PaymentSheet not showing"

**Solution:**
- Verify `Stripe.publishableKey` is set correctly in `main.dart`
- Check Stripe key starts with `pk_test_` (test mode)
- Ensure Cloud Function `createPaymentIntent` is deployed

### Issue: "Permission denied" in Firestore

**Solution:**
- Check Firestore Security Rules
- Ensure user is authenticated
- Verify rules allow read/write for the user's role

### Issue: "Google Sign-In fails"

**Solution:**
- For Android: Add SHA-1 fingerprint to Firebase Console
  ```bash
  keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android -keypass android
  ```
- Copy SHA-1 and add to Firebase Console → Project Settings → Your apps → Android

---

## 📱 Testing Checklist

Use this checklist to verify all features:

- [ ] **Authentication**
  - [ ] Email/password login works
  - [ ] Google Sign-In works (if configured)
  - [ ] User redirected to correct screen based on role

- [ ] **Rooms**
  - [ ] Rooms list displays correctly
  - [ ] Room details show all information
  - [ ] Reservation form works
  - [ ] Date picker functions correctly

- [ ] **Reservations**
  - [ ] Reservation created successfully
  - [ ] Reservation history displays
  - [ ] Reservation status updates correctly

- [ ] **Payments**
  - [ ] Payment review screen shows correct amount
  - [ ] Stripe PaymentSheet appears
  - [ ] Test card payment succeeds
  - [ ] Payment record saved to Firestore

- [ ] **Restaurant**
  - [ ] Menu displays items
  - [ ] Categories group correctly
  - [ ] Cart updates (if implemented)

- [ ] **Services**
  - [ ] Service request form submits
  - [ ] Service requests appear in admin view
  - [ ] Status updates work

- [ ] **Admin Dashboard**
  - [ ] KPIs display correctly
  - [ ] Charts render properly
  - [ ] Data refreshes on navigation

---

## 🎯 Next Steps

After basic testing:

1. **Add more test data** in Firestore for realistic scenarios
2. **Test edge cases:**
   - Empty states (no rooms, no reservations)
   - Error handling (network failures, invalid inputs)
   - Role-based permissions
3. **Performance testing:**
   - Large datasets
   - Slow network conditions
4. **UI/UX testing:**
   - Different screen sizes
   - Tablet layout
   - Dark mode (if implemented)

---

## 📞 Need Help?

- Check the main `README.md` for Firebase setup details
- Review Firebase Console logs
- Check Flutter DevTools for performance issues
- Review Stripe Dashboard for payment logs

Happy testing! 🚀

