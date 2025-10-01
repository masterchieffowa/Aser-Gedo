import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/models/models.dart';
import '../../providers/providers.dart';

class ProductsTab extends ConsumerWidget {
  const ProductsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final productsAsync = ref.watch(productsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.products,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l10n.addProduct),
                onPressed: () => _showProductDialog(context, ref),
              ),
            ],
          ),
        ),
        Expanded(
          child: productsAsync.when(
            data: (products) {
              if (products.isEmpty) {
                return Center(
                  child: Text(l10n.noOrders,
                      style: const TextStyle(fontSize: 18, color: Colors.grey)),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: product.imagePath != null &&
                                File(product.imagePath!).existsSync()
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(File(product.imagePath!),
                                    fit: BoxFit.cover),
                              )
                            : Icon(Icons.local_drink, color: Colors.grey[400]),
                      ),
                      title: Text(
                        l10n.isArabic ? product.nameAr : product.nameEn,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                              'S: ${l10n.currency(product.priceSmall)} | M: ${l10n.currency(product.priceMedium)} | L: ${l10n.currency(product.priceLarge)}'),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _showProductDialog(context, ref,
                                product: product),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            color: Colors.red,
                            onPressed: () =>
                                _deleteProduct(context, ref, product),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),
        ),
      ],
    );
  }

  void _showProductDialog(BuildContext context, WidgetRef ref,
      {Product? product}) {
    showDialog(
      context: context,
      builder: (context) => ProductDialog(product: product),
    );
  }

  void _deleteProduct(BuildContext context, WidgetRef ref, Product product) {
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteProduct),
        content: Text(l10n.deleteProductConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(productRepositoryProvider).delete(product.id);
              ref.invalidate(productsProvider);
              if (context.mounted) Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}

class ProductDialog extends ConsumerStatefulWidget {
  final Product? product;

  const ProductDialog({Key? key, this.product}) : super(key: key);

  @override
  ConsumerState<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends ConsumerState<ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameArController;
  late TextEditingController _nameEnController;
  late TextEditingController _priceSmallController;
  late TextEditingController _priceMediumController;
  late TextEditingController _priceLargeController;
  String? _selectedCategoryId;
  String? _imagePath;
  Set<String> _selectedAddonIds = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameArController =
        TextEditingController(text: widget.product?.nameAr ?? '');
    _nameEnController =
        TextEditingController(text: widget.product?.nameEn ?? '');
    _priceSmallController = TextEditingController(
        text: widget.product?.priceSmall.toString() ?? '');
    _priceMediumController = TextEditingController(
        text: widget.product?.priceMedium.toString() ?? '');
    _priceLargeController = TextEditingController(
        text: widget.product?.priceLarge.toString() ?? '');
    _selectedCategoryId = widget.product?.categoryId;
    _imagePath = widget.product?.imagePath;
    _selectedAddonIds = widget.product?.availableAddonIds.toSet() ?? {};
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _priceSmallController.dispose();
    _priceMediumController.dispose();
    _priceLargeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categoriesAsync = ref.watch(categoriesProvider);
    final addonsAsync = ref.watch(addonsProvider);

    return Dialog(
      child: Container(
        width: 700,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          children: [
            AppBar(
              title: Text(
                  widget.product == null ? l10n.addProduct : l10n.editProduct),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image picker
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: _imagePath != null &&
                                      File(_imagePath!).existsSync()
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(File(_imagePath!),
                                          fit: BoxFit.cover),
                                    )
                                  : Icon(Icons.image,
                                      size: 60, color: Colors.grey[400]),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.upload),
                              label: Text(l10n.uploadImage),
                              onPressed: _pickImage,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Product names
                      TextFormField(
                        controller: _nameArController,
                        decoration:
                            InputDecoration(labelText: l10n.productNameAr),
                        validator: (value) => value?.trim().isEmpty ?? true
                            ? l10n.fieldRequired
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameEnController,
                        decoration:
                            InputDecoration(labelText: l10n.productNameEn),
                        validator: (value) => value?.trim().isEmpty ?? true
                            ? l10n.fieldRequired
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Category
                      categoriesAsync.when(
                        data: (categories) => DropdownButtonFormField<String>(
                          value: _selectedCategoryId,
                          decoration: InputDecoration(labelText: l10n.category),
                          items: categories.map((cat) {
                            return DropdownMenuItem(
                              value: cat.id,
                              child:
                                  Text(l10n.isArabic ? cat.nameAr : cat.nameEn),
                            );
                          }).toList(),
                          onChanged: (value) =>
                              setState(() => _selectedCategoryId = value),
                          validator: (value) =>
                              value == null ? l10n.fieldRequired : null,
                        ),
                        loading: () => const CircularProgressIndicator(),
                        error: (_, __) => const SizedBox(),
                      ),
                      const SizedBox(height: 16),

                      // Prices
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _priceSmallController,
                              decoration:
                                  InputDecoration(labelText: l10n.priceSmall),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d+\.?\d{0,2}'))
                              ],
                              validator: (value) {
                                if (value?.trim().isEmpty ?? true)
                                  return l10n.fieldRequired;
                                if (double.tryParse(value!) == null)
                                  return l10n.invalidNumber;
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _priceMediumController,
                              decoration:
                                  InputDecoration(labelText: l10n.priceMedium),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d+\.?\d{0,2}'))
                              ],
                              validator: (value) {
                                if (value?.trim().isEmpty ?? true)
                                  return l10n.fieldRequired;
                                if (double.tryParse(value!) == null)
                                  return l10n.invalidNumber;
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _priceLargeController,
                              decoration:
                                  InputDecoration(labelText: l10n.priceLarge),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d+\.?\d{0,2}'))
                              ],
                              validator: (value) {
                                if (value?.trim().isEmpty ?? true)
                                  return l10n.fieldRequired;
                                if (double.tryParse(value!) == null)
                                  return l10n.invalidNumber;
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Available add-ons
                      Text(l10n.availableAddons,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      addonsAsync.when(
                        data: (addons) => Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: addons.map((addon) {
                            final isSelected =
                                _selectedAddonIds.contains(addon.id);
                            return FilterChip(
                              label: Text(
                                  '${l10n.isArabic ? addon.nameAr : addon.nameEn} (+${l10n.currency(addon.price)})'),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedAddonIds.add(addon.id);
                                  } else {
                                    _selectedAddonIds.remove(addon.id);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        loading: () => const CircularProgressIndicator(),
                        error: (_, __) => const SizedBox(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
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
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.save),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final sourcePath = result.files.single.path!;

        // Copy to app directory
        final appDir = await getApplicationDocumentsDirectory();
        final imagesDir =
            Directory(path.join(appDir.path, 'kasheir', 'images'));
        await imagesDir.create(recursive: true);

        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}${path.extension(sourcePath)}';
        final destinationPath = path.join(imagesDir.path, fileName);

        await File(sourcePath).copy(destinationPath);

        setState(() => _imagePath = destinationPath);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error picking image: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final repo = ref.read(productRepositoryProvider);

      if (widget.product == null) {
        await repo.create(
          nameAr: _nameArController.text.trim(),
          nameEn: _nameEnController.text.trim(),
          categoryId: _selectedCategoryId!,
          priceSmall: double.parse(_priceSmallController.text),
          priceMedium: double.parse(_priceMediumController.text),
          priceLarge: double.parse(_priceLargeController.text),
          imagePath: _imagePath,
          addonIds: _selectedAddonIds.toList(),
        );
      } else {
        await repo.update(
          widget.product!.copyWith(
            nameAr: _nameArController.text.trim(),
            nameEn: _nameEnController.text.trim(),
            categoryId: _selectedCategoryId!,
            priceSmall: double.parse(_priceSmallController.text),
            priceMedium: double.parse(_priceMediumController.text),
            priceLarge: double.parse(_priceLargeController.text),
            imagePath: _imagePath,
          ),
          _selectedAddonIds.toList(),
        );
      }

      ref.invalidate(productsProvider);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
