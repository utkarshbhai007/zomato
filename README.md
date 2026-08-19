# Multi-Vendor Food Delivery Platform (Flutter + Firebase)

Complete multi-vendor food delivery ecosystem connecting Customers, Restaurants, Delivery Riders, and Platform Administrators built using **Flutter/Dart**, **Firebase**, **Razorpay**, and **Google Maps Platform** as specified in the PRD.

---

## 🌐 Pushing to GitHub / GitLab

To push this repository to your GitHub or GitLab remote server:

```bash
# 1. Create a new empty repository on GitHub / GitLab (without adding README or license)
# 2. Add your remote repository URL:
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git

# 3. Rename branch to main (if required) and push:
git branch -M main
git push -u origin main
```

---

## 🏗️ Monorepo Architecture

```
main-zomato/
├── packages/
│   ├── core/           # Constants, formatters (paise minor units), result wrappers, validators, exceptions
│   ├── models/         # Data models (UserModel, RestaurantModel, MenuItemModel, OrderModel, CouponModel, etc.)
│   ├── ui/             # Zomato brand design system, typography, AppTheme, reusable widgets
│   └── firebase/       # Shared repositories (AuthRepository, RestaurantRepository, OrderRepository)
├── apps/
│   ├── customer/       # Customer Mobile & Web App (Discovery, Cart, Checkout with Razorpay, Live Order Tracking)
│   ├── restaurant/     # Restaurant Partner App (Store Open/Close, Live Order acceptance, Menu availability toggle)
│   ├── rider/          # Rider Partner App (Duty Online/Offline, Delivery Job workflow, Payout earnings)
│   ├── admin/          # Admin Web Dashboard (GMV & Commission KPIs, Merchant Approvals, Coupon Manager, Settings)
│   └── web/            # Customer Web Ordering Platform (Responsive multi-column food marketplace)
├── functions/          # TypeScript Firebase Cloud Functions (createOrder, createRazorpayOrder, verifyRazorpayPayment, updateOrderStatus)
├── scripts/            # Firestore seed data generator script (`seed_data.dart`)
├── firestore.rules     # Database security rules enforcing role-based permissions
├── storage.rules       # Cloud Storage security rules for KYC & restaurant media
└── firestore.indexes.json # Composite database query indexes
```

---

## 🚀 Running the Apps

Run any of the 5 app surfaces in Google Chrome:

```bash
# 1. Customer App
cd apps/customer
flutter run -d chrome

# 2. Restaurant Partner App
cd apps/restaurant
flutter run -d chrome

# 3. Rider Partner App
cd apps/rider
flutter run -d chrome

# 4. Admin Web Dashboard
cd apps/admin
flutter run -d chrome

# 5. Customer Web Platform
cd apps/web
flutter run -d chrome
```

---

## 🧪 Running Automated Tests

Run unit tests across all packages:

```bash
# Shared Packages Tests
cd packages/core && dart test
cd packages/models && dart test
cd packages/firebase && flutter test

# App Surfaces Widget Tests
cd apps/customer && flutter test
cd apps/restaurant && flutter test
cd apps/rider && flutter test
cd apps/admin && flutter test
cd apps/web && flutter test
```

---

## ⚡ Firebase Emulators & Seed Data

1. Start Firebase Suite Emulators:
```bash
firebase emulators:start
```

2. Run the Seed Data Generator:
```bash
cd scripts
dart run seed_data.dart
```

---

## 🔑 Key Features Implemented

- **Server-Authoritative Pricing (PRD 7.2)**: Cloud Functions validate menu prices, add-ons, coupons, delivery fees, and taxes in integer minor units (paise).
- **Order State Machine (PRD Section 18)**: Enforces `placed` → `accepted` → `preparing` → `ready_for_pickup` → `rider_assigned` → `picked_up` → `on_the_way` → `delivered`.
- **Payment Verification (PRD Section 20)**: Server-side Razorpay order creation and signature validation.
- **Role-Based Rules (PRD Section 16)**: `firestore.rules` prevents client-side direct mutation of order totals or payment statuses.
