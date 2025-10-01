import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_localizations.dart';
import 'categories_tab.dart';
import 'products_tab.dart';
import 'addons_tab.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final tabs = [
      {'title': l10n.categories, 'icon': Icons.category},
      {'title': l10n.products, 'icon': Icons.inventory_2},
      {'title': l10n.addons, 'icon': Icons.add_circle_outline},
    ];

    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.admin),
        ),
        body: Row(
          children: [
            // Side navigation
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              labelType: NavigationRailLabelType.all,
              destinations: tabs.map((tab) {
                return NavigationRailDestination(
                  icon: Icon(tab['icon'] as IconData),
                  label: Text(tab['title'] as String),
                );
              }).toList(),
            ),

            const VerticalDivider(thickness: 1, width: 1),

            // Content
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: const [
                  CategoriesTab(),
                  ProductsTab(),
                  AddOnsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
