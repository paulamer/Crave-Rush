# 🔥 CraveRush — Food Delivery App

<div align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" />
</div>

<br />

> **CraveRush** is a production-grade, Talabat-inspired food delivery Android application built with Flutter and Firebase. It features a dark-first UI with an orange accent palette, real-time order tracking, full authentication flow, cart management, and a clean architecture codebase.

---

## 📱 Screenshots & Features

| Splash | Home | Restaurant |
|--------|------|------------|
| Animated logo entry | Category chips + restaurant grid | Parallax banner + sticky tab menu |

| Cart | Checkout | Order Tracking |
|------|----------|----------------|
| Quantity controls + price breakdown | Address selector + payment method | Real-time status stepper |

---

## ✨ Feature List

### 🔐 Authentication
- Email & password login and registration with full inline validation
- Google Sign-In via Firebase
- Persistent auth state across app restarts
- Forgot password — Firebase email reset
- Human-readable error messages via SnackBar

### 🏠 Home Screen
- Auto-scrolling banner carousel with smooth page transitions
- Horizontal category filter chips (All, Pizza, Burgers, Sushi, Sandwiches, Chicken…)
- **Top Rated** horizontal restaurant scroll (only shown on "All" category)
- **All Restaurants** vertical grid with count
- Pull-to-refresh
- Shimmer skeleton loading states (no spinner)

### 🍽️ Restaurant Detail
- Full-width banner image with `SliverAppBar` parallax effect
- Restaurant info row: rating, reviews, delivery time, fee, open/closed badge
- Sticky `TabBar` for menu categories
- Menu items grouped by category with images, descriptions, and prices
- Hero animation on restaurant logo between Home and Detail

### 🛒 Item Detail & Cart
- `DraggableScrollableSheet` bottom sheet for item options
- Option groups (Size, Extras, Flavor, etc.) with live price calculation
- Quantity selector (+/–) with minimum of 1
- **Add to Cart** button — disabled until all required options are selected
- Single-restaurant cart enforcement — dialog prompt to clear if switching restaurant
- Cart badge on FloatingActionButton with item count

### 💳 Checkout
- Select from saved addresses or add a new one inline
- Cash on Delivery and Credit Card (UI-only) payment methods
- Full order summary with itemized list + fees
- Places order in Firestore → navigates to Order Confirmation
- Order Confirmation screen: animated success icon, order ID, estimated delivery time

### 📦 Order Tracking
- Real-time Firestore stream on the order document
- Visual 5-step status stepper: Placed → Confirmed → Preparing → Out for Delivery → Delivered
- Delivery address display

### 📋 Order History
- All past orders, newest first
- Per-order: restaurant name, date, total, status badge, item count
- **Reorder** button — re-adds all items from a previous order to cart
- **Track Order** deep-link per order

### 🔍 Search
- 300ms debounced search across restaurant names and menu items simultaneously
- Results split into **Restaurants** and **Dishes** sections with counts
- Empty state illustration when no results

### 👤 Profile
- Avatar display with initial fallback
- Edit name, phone, and avatar (picks from gallery, uploads to Firebase Storage)
- Saved Addresses — add, edit, delete with label icons (Home / Work / Other)
- Sign Out with confirmation dialog

---

## 🏗️ Architecture

CraveRush follows **Clean Architecture** with a granular, feature-based folder structure.

```
lib/
├── core/
│   ├── constants/        # app_colors, app_routes, app_router, app_strings
│   ├── errors/           # failure.dart, exceptions.dart
│   ├── theme/            # app_theme.dart, text_styles.dart
│   ├── utils/            # validators, formatters, extensions
│   └── widgets/          # Shared: app_shell, cached_image_widget,
│                         #         custom_button, shimmer_widgets, state_widgets
├── features/
│   ├── auth/
│   │   ├── data/         # auth_repository_impl, auth_remote_data_source
│   │   ├── domain/       # auth_repository (abstract), user_model, address_model
│   │   └── presentation/ # auth_provider, login_screen, register_screen, splash_screen
│   ├── home/
│   │   └── presentation/ # home_screen, banner_carousel, category_list,
│   │                     # restaurant_card, restaurant_provider
│   ├── restaurant/
│   │   ├── data/         # restaurant_repository_impl
│   │   ├── domain/       # restaurant_model, menu_item_model, restaurant_repository
│   │   └── presentation/ # restaurant_detail_screen, menu_item_card, item_detail_sheet
│   ├── cart/
│   │   ├── domain/       # cart_item_model
│   │   └── presentation/ # cart_provider, cart_screen
│   ├── checkout/
│   │   ├── data/         # order_repository_impl
│   │   ├── domain/       # order_model, order_repository
│   │   └── presentation/ # checkout_provider, checkout_screen,
│   │                     # address_form_sheet, order_confirmation_screen
│   ├── orders/
│   │   └── presentation/ # orders_provider, order_history_screen, order_tracking_screen
│   ├── search/
│   │   └── presentation/ # search_provider, search_screen
│   └── profile/
│       ├── data/         # profile_repository_impl
│       ├── domain/       # profile_repository
│       └── presentation/ # profile_provider, profile_screen,
│                         # edit_profile_screen, saved_addresses_screen
├── seed_data.dart
└── main.dart
```

### Design Principles
- ✅ No business logic in widgets — pure UI only
- ✅ All Firebase calls go through repository classes only
- ✅ Every Provider in its own file
- ✅ All strings centralized in `app_strings.dart`
- ✅ All colors, text styles, spacing in theme files
- ✅ Every async operation handles loading, success, and error states
- ✅ `const` constructors used everywhere possible
- ✅ No file exceeds 200 lines

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter (Dart) |
| Backend | Firebase (Auth, Firestore, Storage) |
| State Management | Provider (`ChangeNotifier`) |
| Navigation | go_router with auth guards |
| Architecture | Clean Architecture |
| Image Loading | cached_network_image + Shimmer |
| Fonts | Google Fonts — Outfit |

### Full Package List

```yaml
dependencies:
  firebase_core: ^2.27.0
  firebase_auth: ^4.17.0
  cloud_firestore: ^4.15.0
  firebase_storage: ^11.7.0
  google_sign_in: ^6.2.1
  provider: ^6.1.2
  go_router: ^13.2.1
  cached_network_image: ^3.3.1
  image_picker: ^1.0.7
  shimmer: ^3.0.0
  flutter_svg: ^2.0.10+1
  lottie: ^3.1.0
  google_fonts: ^6.2.1
  uuid: ^4.3.3
  intl: ^0.19.0
  equatable: ^2.0.5
  dartz: ^0.10.1
```

---

## 🔥 Firebase Structure

### Firestore Collections

```
users/{uid}
  ├── uid, name, email, phone, photoUrl, createdAt
  └── savedAddresses: [ { id, label, street, city, lat, lng } ]

restaurants/{restaurantId}
  ├── name, logoUrl, bannerUrl, cuisineType
  ├── rating, reviewCount, deliveryTime, deliveryFee, minimumOrder
  ├── isOpen, tags[]
  ├── categories/{categoryId}  →  name, sortOrder
  └── menuItems/{itemId}
        ├── name, description, price, imageUrl, categoryId, isAvailable
        └── options: [ { label, choices: [ { name, extraPrice } ] } ]

orders/{orderId}
  ├── userId, restaurantId, restaurantName
  ├── items: [ { menuItemId, name, unitPrice, quantity, imageUrl, selectedOptions } ]
  ├── totalPrice, deliveryFee, deliveryAddress
  ├── paymentMethod, status, createdAt, updatedAt
```

### Order Status Flow
```
placed → confirmed → preparing → out_for_delivery → delivered
```

### Firebase Storage Paths
```
/users/{uid}/avatar.jpg
/restaurants/{restaurantId}/logo.jpg
/restaurants/{restaurantId}/banner.jpg
/menu_items/{itemId}/image.jpg
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `>=3.0.0 <4.0.0`
- Android Studio or VS Code
- A Firebase project

### 1. Clone the Repository

```bash
git clone https://github.com/paulamer/Crave-Rush.git
cd Crave-Rush
```

### 2. Configure Firebase

1. Go to [Firebase Console](https://console.firebase.google.com) and create a project.
2. Add an **Android app** with your package name (e.g. `com.example.crave_rush`).
3. Download `google-services.json` and place it in `android/app/`.
4. Enable the following in Firebase Console:
   - **Authentication** → Email/Password + Google Sign-In
   - **Cloud Firestore** → Start in test mode
   - **Firebase Storage** → Start in test mode

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

```bash
flutter run
```

### 5. Seed Sample Data (First Run)

The app ships with a `SeedData` helper that populates Firestore with 6 restaurants, 20+ categories, and 35+ menu items. Call it once from a temporary button or a Dart script:

```dart
import 'package:crave_rush/seed_data.dart';

// Call this once (e.g. from a dev settings screen):
await SeedData().seedAll();
```

> ⚠️ Only run `seedAll()` once. Running it again on existing data will overwrite restaurants but add duplicate menu items.

---

## 📖 How to Use the App

### First Launch
1. Open the app — you'll see the **animated CraveRush splash screen**.
2. If you're not signed in, you'll land on the **Login screen**.
3. Register a new account with your name, email, phone, and password — or tap **Continue with Google**.

### Browsing Restaurants
1. From the **Home tab**, scroll through the top-rated restaurants or filter by cuisine using the category chips.
2. Tap any restaurant card to open its **detail page** — browse the menu by category using the sticky tab bar.

### Ordering Food
1. Tap a menu item to see its details. If it has options (size, extras), select them and adjust quantity.
2. Tap **Add to Cart** — the orange FAB in the bottom-right will appear with your item count.
3. Tap the **cart FAB** to review your order. Adjust quantities or remove items.
4. Tap **Proceed to Checkout**.

### Checkout
1. **Select a delivery address** — pick a saved address or add a new one (label it Home / Work / Other).
2. **Choose payment method** — Cash on Delivery or Credit Card.
3. Review the **Order Summary** and tap **Place Order**.
4. You'll see a success animation with your **Order ID** and estimated delivery time.

### Tracking Your Order
1. Tap **Track Order** from the confirmation screen or from **Order History**.
2. Watch the **5-step status stepper** update in real time as the restaurant processes your order.

### Search
1. Tap the **Search tab** and type a restaurant or dish name.
2. Results update with a 300ms debounce — split into **Restaurants** and **Dishes** sections.

### Profile & Addresses
1. Tap the **Profile tab** to view your details.
2. Tap the **edit icon** to update your name, phone, and profile photo.
3. Tap **Saved Addresses** to manage your delivery locations.
4. Tap **My Orders** to view your full order history and reorder past meals.

---

## 🎨 Design System

| Token | Value |
|-------|-------|
| Primary accent | `#FF6B00` (CraveRush orange) |
| Background | `#121212` |
| Card surface | `#1E1E1E` |
| Surface variant | `#2A2A2A` |
| Text primary | `#FFFFFF` |
| Text secondary | `#9E9E9E` |
| Success | `#4CAF50` |
| Error | `#F44336` |
| Warning | `#FFC107` |
| Font | Outfit (Google Fonts) |

---

## 🤝 Contributing

Pull requests are welcome. For major changes, please open an issue first.

1. Fork the repo
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License.

---

<div align="center">
  Built with ❤️ using Flutter & Firebase
</div>
