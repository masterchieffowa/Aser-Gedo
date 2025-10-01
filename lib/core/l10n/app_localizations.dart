import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  bool get isArabic => locale.languageCode == 'ar';

  // General
  String get appName => isArabic ? 'عصير جدو' : 'Aseer Gedo';
  String get search => isArabic ? 'بحث' : 'Search';
  String get save => isArabic ? 'حفظ' : 'Save';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get delete => isArabic ? 'حذف' : 'Delete';
  String get edit => isArabic ? 'تعديل' : 'Edit';
  String get add => isArabic ? 'إضافة' : 'Add';
  String get confirm => isArabic ? 'تأكيد' : 'Confirm';
  String get yes => isArabic ? 'نعم' : 'Yes';
  String get no => isArabic ? 'لا' : 'No';

  // Home Screen
  String get allCategories => isArabic ? 'كل الأقسام' : 'All Categories';
  String get cart => isArabic ? 'السلة' : 'Cart';
  String get emptyCart => isArabic ? 'السلة فارغة' : 'Cart is empty';
  String get checkout => isArabic ? 'إتمام الطلب' : 'Checkout';
  String get total => isArabic ? 'الإجمالي' : 'Total';

  // Product
  String get selectSize => isArabic ? 'اختر الحجم' : 'Select Size';
  String get addons => isArabic ? 'إضافات' : 'Add-ons';
  String get addToCart => isArabic ? 'أضف للسلة' : 'Add to Cart';
  String get quantity => isArabic ? 'الكمية' : 'Quantity';
  String get price => isArabic ? 'السعر' : 'Price';

  // Sizes
  String get small => isArabic ? 'صغير' : 'Small';
  String get medium => isArabic ? 'وسط' : 'Medium';
  String get large => isArabic ? 'كبير' : 'Large';

  // Checkout
  String get cashReceived => isArabic ? 'المبلغ المستلم' : 'Cash Received';
  String get change => isArabic ? 'الباقي' : 'Change';
  String get completeOrder => isArabic ? 'إنهاء الطلب' : 'Complete Order';
  String get orderCompleted =>
      isArabic ? 'تم إنهاء الطلب بنجاح' : 'Order completed successfully';
  String get insufficientCash =>
      isArabic ? 'المبلغ المستلم غير كافٍ' : 'Insufficient cash received';

  // Admin
  String get admin => isArabic ? 'الإدارة' : 'Admin';
  String get categories => isArabic ? 'الأقسام' : 'Categories';
  String get products => isArabic ? 'المنتجات' : 'Products';
  String get reports => isArabic ? 'التقارير' : 'Reports';
  String get settings => isArabic ? 'الإعدادات' : 'Settings';

  // Category
  String get categoryNameAr =>
      isArabic ? 'اسم القسم (عربي)' : 'Category Name (Arabic)';
  String get categoryNameEn =>
      isArabic ? 'اسم القسم (إنجليزي)' : 'Category Name (English)';
  String get addCategory => isArabic ? 'إضافة قسم' : 'Add Category';
  String get editCategory => isArabic ? 'تعديل قسم' : 'Edit Category';
  String get deleteCategory => isArabic ? 'حذف القسم' : 'Delete Category';
  String get deleteCategoryConfirm => isArabic
      ? 'هل أنت متأكد من حذف هذا القسم؟'
      : 'Are you sure you want to delete this category?';

  // Product
  String get productNameAr =>
      isArabic ? 'اسم المنتج (عربي)' : 'Product Name (Arabic)';
  String get productNameEn =>
      isArabic ? 'اسم المنتج (إنجليزي)' : 'Product Name (English)';
  String get category => isArabic ? 'القسم' : 'Category';
  String get priceSmall => isArabic ? 'سعر صغير' : 'Small Price';
  String get priceMedium => isArabic ? 'سعر وسط' : 'Medium Price';
  String get priceLarge => isArabic ? 'سعر كبير' : 'Large Price';
  String get productImage => isArabic ? 'صورة المنتج' : 'Product Image';
  String get uploadImage => isArabic ? 'رفع صورة' : 'Upload Image';
  String get addProduct => isArabic ? 'إضافة منتج' : 'Add Product';
  String get editProduct => isArabic ? 'تعديل منتج' : 'Edit Product';
  String get deleteProduct => isArabic ? 'حذف المنتج' : 'Delete Product';
  String get deleteProductConfirm => isArabic
      ? 'هل أنت متأكد من حذف هذا المنتج؟'
      : 'Are you sure you want to delete this product?';
  String get availableAddons =>
      isArabic ? 'الإضافات المتاحة' : 'Available Add-ons';

  // Add-on
  String get addonNameAr =>
      isArabic ? 'اسم الإضافة (عربي)' : 'Add-on Name (Arabic)';
  String get addonNameEn =>
      isArabic ? 'اسم الإضافة (إنجليزي)' : 'Add-on Name (English)';
  String get addonPrice => isArabic ? 'سعر الإضافة' : 'Add-on Price';
  String get addAddon => isArabic ? 'إضافة إضافة' : 'Add Add-on';
  String get editAddon => isArabic ? 'تعديل إضافة' : 'Edit Add-on';
  String get deleteAddon => isArabic ? 'حذف الإضافة' : 'Delete Add-on';
  String get deleteAddonConfirm => isArabic
      ? 'هل أنت متأكد من حذف هذه الإضافة؟'
      : 'Are you sure you want to delete this add-on?';

  // Reports
  String get dailyReport => isArabic ? 'تقرير يومي' : 'Daily Report';
  String get selectDate => isArabic ? 'اختر التاريخ' : 'Select Date';
  String get totalSales => isArabic ? 'إجمالي المبيعات' : 'Total Sales';
  String get orderCount => isArabic ? 'عدد الطلبات' : 'Order Count';
  String get exportToCSV => isArabic ? 'تصدير إلى CSV' : 'Export to CSV';
  String get noOrders => isArabic ? 'لا توجد طلبات' : 'No orders';
  String get orderDetails => isArabic ? 'تفاصيل الطلب' : 'Order Details';
  String get salesByCategory =>
      isArabic ? 'المبيعات حسب القسم' : 'Sales by Category';
  String get salesByProduct =>
      isArabic ? 'المبيعات حسب المنتج' : 'Sales by Product';

  // Settings
  String get language => isArabic ? 'اللغة' : 'Language';
  String get arabic => isArabic ? 'العربية' : 'Arabic';
  String get english => isArabic ? 'English' : 'English';

  // Validation
  String get fieldRequired =>
      isArabic ? 'هذا الحقل مطلوب' : 'This field is required';
  String get invalidNumber => isArabic ? 'رقم غير صحيح' : 'Invalid number';
  String get mustBePositive =>
      isArabic ? 'يجب أن يكون رقم موجب' : 'Must be a positive number';

  // Currency
  String currency(double amount) => isArabic
      ? '${amount.toStringAsFixed(2)} ج.م'
      : 'EGP ${amount.toStringAsFixed(2)}';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
