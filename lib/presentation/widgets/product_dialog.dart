import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/l10n/app_localizations.dart';
import '../../domain/models/models.dart';
import '../providers/providers.dart';

class ProductDialog extends ConsumerStatefulWidget {
  final Product product;

  const ProductDialog({Key? key, required this.product}) : super(key: key);

  @override
  ConsumerState<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends ConsumerState<ProductDialog> {
  ProductSize selectedSize = ProductSize.medium;
  int quantity = 1;
  Set<String> selectedAddonIds = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final addonsAsync = ref.watch(addonsProvider);

    // Filter addons available for this product
    final availableAddons = addonsAsync.maybeWhen(
      data: (allAddons) => allAddons
          .where((addon) => widget.product.availableAddonIds.contains(addon.id))
          .toList(),
      orElse: () => <AddOn>[],
    );

    final basePrice = widget.product.getPriceForSize(selectedSize);
    final addonsPrice = availableAddons
        .where((addon) => selectedAddonIds.contains(addon.id))
        .fold<double>(0, (sum, addon) => sum + addon.price);
    final totalPrice = (basePrice + addonsPrice) * quantity;

    return Dialog(
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with image
            Container(
              height: 200,
              color: Colors.grey[200],
              child: widget.product.imagePath != null &&
                      File(widget.product.imagePath!).existsSync()
                  ? Image.file(
                      File(widget.product.imagePath!),
                      fit: BoxFit.cover,
                    )
                  : Icon(
                      Icons.local_drink,
                      size: 100,
                      color: Colors.grey[400],
                    ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product name
                    Text(
                      l10n.isArabic
                          ? widget.product.nameAr
                          : widget.product.nameEn,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Size selection
                    Text(
                      l10n.selectSize,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _SizeButton(
                          size: ProductSize.small,
                          label: l10n.small,
                          price: widget.product.priceSmall,
                          isSelected: selectedSize == ProductSize.small,
                          onTap: () =>
                              setState(() => selectedSize = ProductSize.small),
                          l10n: l10n,
                        ),
                        const SizedBox(width: 12),
                        _SizeButton(
                          size: ProductSize.medium,
                          label: l10n.medium,
                          price: widget.product.priceMedium,
                          isSelected: selectedSize == ProductSize.medium,
                          onTap: () =>
                              setState(() => selectedSize = ProductSize.medium),
                          l10n: l10n,
                        ),
                        const SizedBox(width: 12),
                        _SizeButton(
                          size: ProductSize.large,
                          label: l10n.large,
                          price: widget.product.priceLarge,
                          isSelected: selectedSize == ProductSize.large,
                          onTap: () =>
                              setState(() => selectedSize = ProductSize.large),
                          l10n: l10n,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Add-ons
                    if (availableAddons.isNotEmpty) ...[
                      Text(
                        l10n.addons,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...availableAddons.map((addon) {
                        final isSelected = selectedAddonIds.contains(addon.id);
                        return CheckboxListTile(
                          title: Text(
                            l10n.isArabic ? addon.nameAr : addon.nameEn,
                            style: const TextStyle(fontSize: 16),
                          ),
                          subtitle: Text(l10n.currency(addon.price)),
                          value: isSelected,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                selectedAddonIds.add(addon.id);
                              } else {
                                selectedAddonIds.remove(addon.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                      const SizedBox(height: 24),
                    ],

                    // Quantity
                    Text(
                      l10n.quantity,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          iconSize: 36,
                          onPressed: quantity > 1
                              ? () => setState(() => quantity--)
                              : null,
                        ),
                        Container(
                          width: 60,
                          alignment: Alignment.center,
                          child: Text(
                            '$quantity',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          iconSize: 36,
                          onPressed: () => setState(() => quantity++),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Footer with total and add button
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.total,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        l10n.currency(totalPrice),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add_shopping_cart),
                    label: Text(l10n.addToCart),
                    onPressed: () {
                      final selectedAddons = availableAddons
                          .where((addon) => selectedAddonIds.contains(addon.id))
                          .toList();

                      final cartItem = CartItem(
                        id: const Uuid().v4(),
                        product: widget.product,
                        size: selectedSize,
                        quantity: quantity,
                        selectedAddons: selectedAddons,
                      );

                      ref.read(cartProvider.notifier).addItem(cartItem);
                      Navigator.pop(context);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.addToCart),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SizeButton extends StatelessWidget {
  final ProductSize size;
  final String label;
  final double price;
  final bool isSelected;
  final VoidCallback onTap;
  final AppLocalizations l10n;

  const _SizeButton({
    required this.size,
    required this.label,
    required this.price,
    required this.isSelected,
    required this.onTap,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey[300]!,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.currency(price),
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? Colors.white : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
