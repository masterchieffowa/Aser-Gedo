# Aser Gedo - Fruit Juice Shop Cashier System

A complete Flutter desktop cashier (POS) application for fruit juice shops with bilingual support (Arabic/English), SQLite database, and comprehensive admin features.

## 🎯 Features

### Core Features

- ✅ **Product Management**: Categories, products with multiple sizes (S/M/L), and optional add-ons
- ✅ **Touch-Optimized UI**: Large buttons and clear spacing for touchscreen displays
- ✅ **Shopping Cart**: Add multiple items, adjust quantities, view totals in real-time
- ✅ **Cash Checkout**: Cash payment with change calculation
- ✅ **Bilingual Support**: Arabic (default) and English with RTL support
- ✅ **Image Support**: Upload and display product images with fallback placeholders

### Admin Features

- ✅ **Category CRUD**: Create, read, update, and delete categories
- ✅ **Product CRUD**: Full product management with image upload
- ✅ **Add-on CRUD**: Manage optional product add-ons with pricing
- ✅ **Daily Reports**: View sales by date with order details
- ✅ **CSV Export**: Export daily reports to CSV format

## 📁 Complete Project Structure

```
kasheir/
├── lib/
│   ├── main.dart                           # App entry point
│   ├── core/
│   │   ├── database/
│   │   │   └── database_helper.dart        # SQLite database setup
│   │   ├── l10n/
│   │   │   └── app_localizations.dart      # Arabic/English localization
│   │   └── theme/
│   │       └── app_theme.dart              # Material Design theme
│   ├── data/
│   │   └── repositories/
│   │       └── repositories.dart           # Database repositories
│   ├── domain/
│   │   └── models/
│   │       └── models.dart                 # Data models
│   ├── presentation/
│   │   ├── providers/
│   │   │   └── providers.dart              # Riverpod state management
│   │   ├── screens/
│   │   │   ├── home/
│   │   │   │   └── home_screen.dart        # Main POS screen
│   │   │   ├── admin/
│   │   │   │   ├── admin_screen.dart       # Admin dashboard
│   │   │   │   ├── categories_tab.dart     # Category management
│   │   │   │   ├── products_tab.dart       # Product management
│   │   │   │   └── addons_tab.dart         # Add-on management
│   │   │   └── reports/
│   │   │       └── reports_screen.dart     # Daily reports & CSV export
│   │   └── widgets/
│   │       ├── category_tabs.dart          # Category filter tabs
│   │       ├── product_grid.dart           # Product grid display
│   │       ├── product_dialog.dart         # Product selection dialog
│   │       ├── cart_panel.dart             # Shopping cart sidebar
│   │       └── checkout_dialog.dart        # Checkout & payment dialog
│   └── pubspec.yaml                        # Dependencies
├── assets/
│   ├── images/                             # App images
│   └── placeholders/                       # Placeholder images
└── fonts/                                  # Cairo font for Arabic support
    ├── Cairo-Regular.ttf
    └── Cairo-Bold.ttf
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Windows, macOS, or Linux desktop environment
- Visual Studio Code or Android Studio

### Installation Steps

1. **Create Flutter Project**

```bash
flutter create kasheir
cd kasheir
```

2. **Replace pubspec.yaml**
   Copy the provided `pubspec.yaml` content

3. **Create Directory Structure**

```bash
mkdir -p lib/core/database lib/core/l10n lib/core/theme
mkdir -p lib/data/repositories
mkdir -p lib/domain/models
mkdir -p lib/presentation/providers
mkdir -p lib/presentation/screens/home lib/presentation/screens/admin lib/presentation/screens/reports
mkdir -p lib/presentation/widgets
mkdir -p assets/images assets/placeholders fonts
```

4. **Add All Source Files**
   Copy all the provided Dart files to their respective locations according to the structure above.

5. **Download Cairo Font**

- Download Cairo font from [Google Fonts](https://fonts.google.com/specimen/Cairo)
- Place `Cairo-Regular.ttf` and `Cairo-Bold.ttf` in the `fonts/` directory

6. **Get Dependencies**

```bash
flutter pub get
```

7. **Enable Desktop Support** (if not already enabled)

```bash
flutter config --enable-windows-desktop
flutter config --enable-macos-desktop
flutter config --enable-linux-desktop
```

### Running the Application

```bash
# For Windows
flutter run -d windows

# For macOS
flutter run -d macos

# For Linux
flutter run -d linux
```

## 📦 Building Release Version

### Windows

```bash
flutter build windows --release
```

The executable will be in: `build/windows/runner/Release/kasheir.exe`

### macOS

```bash
flutter build macos --release
```

The app will be in: `build/macos/Build/Products/Release/kasheir.app`

### Linux

```bash
flutter build linux --release
```

The executable will be in: `build/linux/x64/release/bundle/kasheir`

## 🗄️ Database Schema

### Tables

**categories**

- id (TEXT, PRIMARY KEY)
- name_ar (TEXT)
- name_en (TEXT)
- created_at (TEXT)

**addons**

- id (TEXT, PRIMARY KEY)
- name_ar (TEXT)
- name_en (TEXT)
- price (REAL)
- created_at (TEXT)

**products**

- id (TEXT, PRIMARY KEY)
- name_ar (TEXT)
- name_en (TEXT)
- category_id (TEXT, FK)
- price_small (REAL)
- price_medium (REAL)
- price_large (REAL)
- image_path (TEXT, nullable)
- created_at (TEXT)

**product_addons** (junction table)

- product_id (TEXT, FK)
- addon_id (TEXT, FK)

**orders**

- id (TEXT, PRIMARY KEY)
- total (REAL)
- cash_received (REAL)
- change_amount (REAL)
- created_at (TEXT)

**order_items**

- id (TEXT, PRIMARY KEY)
- order_id (TEXT, FK)
- product_id (TEXT)
- product_name_ar (TEXT)
- product_name_en (TEXT)
- size (TEXT)
- quantity (INTEGER)
- unit_price (REAL)
- total_price (REAL)

**order_item_addons**

- id (TEXT, PRIMARY KEY)
- order_item_id (TEXT, FK)
- addon_name_ar (TEXT)
- addon_name_en (TEXT)
- price (REAL)

## 🎨 UI Screenshots & Usage

### Main Screen (POS)

- Left: Product grid filtered by category
- Right: Shopping cart with checkout button
- Top: Language toggle, Admin, and Reports buttons

### Product Selection

1. Click on a product card
2. Select size (S/M/L)
3. Select optional add-ons
4. Adjust quantity
5. Click "Add to Cart"

### Checkout Flow

1. Review cart items
2. Click "Checkout"
3. Enter cash received
4. System calculates change
5. Click "Complete Order"

### Admin Panel

**Categories Tab**: Add/Edit/Delete categories (bilingual names)
**Products Tab**: Manage products with:

- Bilingual names
- Category assignment
- Three price points (S/M/L)
- Image upload
- Available add-ons selection

**Add-ons Tab**: Manage add-ons with bilingual names and prices

### Reports Screen

- Select date (navigate day by day)
- View daily summary (total sales, order count)
- Expand orders to see item details
- Export to CSV for external analysis

## 🔧 Configuration

### Default Data

The database is initialized with sample data:

- 4 default categories (عصاير, مهلبية, شيكولاتات, فرايحي)
- 2 default add-ons (مكسرات, شيكولاتا)
- 2 sample products (عصير برتقال, عصير فراولة)

### Image Storage

Product images are stored in: `Documents/kasheir/images/`

### Database Location

SQLite database is stored in: `Documents/kasheir/kasheir.db`

## 🌐 Localization

The app supports:

- **Arabic (ar)**: Default language, RTL layout
- **English (en)**: LTR layout

Toggle language from the top bar (globe icon).

## 📱 Touch Screen Optimization

- Minimum button size: 56x56 pixels
- Large text for readability
- Clear spacing between interactive elements
- No small dropdowns or tiny controls

## 🔒 Future Enhancements

Potential features for future versions:

- Multi-user authentication
- Cloud sync for multi-branch support
- Printer integration (thermal receipt printers)
- Barcode scanner support
- Analytics dashboard
- Inventory management
- Customer loyalty program

## 🐛 Troubleshooting

### Database not initializing

- Delete the database file and restart the app
- Location: `Documents/kasheir/kasheir.db`

### Images not displaying

- Check file permissions in `Documents/kasheir/images/`
- Ensure image paths are valid

### Build errors

```bash
flutter clean
flutter pub get
flutter build windows --release
```

## 📄 License

This project is provided as-is for educational and commercial use.

## 👨‍💻 Development

Built with:

- Flutter 3.x
- Riverpod for state management
- SQLite (sqflite_common_ffi) for local storage
- Material Design 3

## 📞 Support

For issues or questions:

1. Check the troubleshooting section
2. Review the code comments
3. Ensure all dependencies are correctly installed

---

**Made with ❤️ for fruit juice shop owners**
