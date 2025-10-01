import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../main.dart' show localeProvider;
import '../../providers/providers.dart';
import '../../widgets/product_grid.dart';
import '../../widgets/cart_panel.dart';
import '../../widgets/category_tabs.dart';
import '../admin/admin_screen.dart';
import '../reports/reports_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isArabic = l10n.isArabic;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.appName),
          actions: [
            // Language toggle
            IconButton(
              icon: const Icon(Icons.language),
              onPressed: () {
                final currentLocale = ref.read(localeProvider);
                ref.read(localeProvider.notifier).state =
                    currentLocale.languageCode == 'ar'
                        ? const Locale('en', '')
                        : const Locale('ar', '');
              },
              tooltip: l10n.language,
            ),

            // Admin button
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminScreen()),
                );
              },
              tooltip: l10n.admin,
            ),

            // Reports button
            IconButton(
              icon: const Icon(Icons.assessment),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportsScreen()),
                );
              },
              tooltip: l10n.reports,
            ),

            const SizedBox(width: 8),
          ],
        ),
        body: Row(
          children: [
            // Main content - Products
            Expanded(
              flex: 7,
              child: Column(
                children: [
                  // Category tabs
                  const CategoryTabs(),

                  // Product grid
                  const Expanded(
                    child: ProductGrid(),
                  ),
                ],
              ),
            ),

            // Right panel - Cart
            Container(
              width: 400,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(-2, 0),
                  ),
                ],
              ),
              child: const CartPanel(),
            ),
          ],
        ),
      ),
    );
  }
}
