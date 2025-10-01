import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/models/models.dart';
import '../../providers/providers.dart';

class AddOnsTab extends ConsumerWidget {
  const AddOnsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final addonsAsync = ref.watch(addonsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.addons,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l10n.addAddon),
                onPressed: () => _showAddonDialog(context, ref),
              ),
            ],
          ),
        ),
        Expanded(
          child: addonsAsync.when(
            data: (addons) {
              if (addons.isEmpty) {
                return Center(
                  child: Text(l10n.noOrders,
                      style: const TextStyle(fontSize: 18, color: Colors.grey)),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: addons.length,
                itemBuilder: (context, index) {
                  final addon = addons[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue[100],
                        child: const Icon(Icons.add_circle_outline,
                            color: Colors.blue),
                      ),
                      title: Text(
                        l10n.isArabic ? addon.nameAr : addon.nameEn,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${l10n.price}: ${l10n.currency(addon.price)}',
                          style: const TextStyle(
                              fontSize: 16, color: Colors.green),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () =>
                                _showAddonDialog(context, ref, addon: addon),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            color: Colors.red,
                            onPressed: () => _deleteAddon(context, ref, addon),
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

  void _showAddonDialog(BuildContext context, WidgetRef ref, {AddOn? addon}) {
    showDialog(
      context: context,
      builder: (context) => AddOnDialog(addon: addon),
    );
  }

  void _deleteAddon(BuildContext context, WidgetRef ref, AddOn addon) {
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteAddon),
        content: Text(l10n.deleteAddonConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(addonRepositoryProvider).delete(addon.id);
              ref.invalidate(addonsProvider);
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

class AddOnDialog extends ConsumerStatefulWidget {
  final AddOn? addon;

  const AddOnDialog({Key? key, this.addon}) : super(key: key);

  @override
  ConsumerState<AddOnDialog> createState() => _AddOnDialogState();
}

class _AddOnDialogState extends ConsumerState<AddOnDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameArController;
  late TextEditingController _nameEnController;
  late TextEditingController _priceController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameArController = TextEditingController(text: widget.addon?.nameAr ?? '');
    _nameEnController = TextEditingController(text: widget.addon?.nameEn ?? '');
    _priceController =
        TextEditingController(text: widget.addon?.price.toString() ?? '');
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(widget.addon == null ? l10n.addAddon : l10n.editAddon),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameArController,
              decoration: InputDecoration(
                labelText: l10n.addonNameAr,
                prefixIcon: const Icon(Icons.text_fields),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.fieldRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameEnController,
              decoration: InputDecoration(
                labelText: l10n.addonNameEn,
                prefixIcon: const Icon(Icons.text_fields),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.fieldRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: l10n.addonPrice,
                prefixIcon: const Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.fieldRequired;
                }
                final price = double.tryParse(value);
                if (price == null) {
                  return l10n.invalidNumber;
                }
                if (price <= 0) {
                  return l10n.mustBePositive;
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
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
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final repo = ref.read(addonRepositoryProvider);

      if (widget.addon == null) {
        await repo.create(
          _nameArController.text.trim(),
          _nameEnController.text.trim(),
          double.parse(_priceController.text),
        );
      } else {
        await repo.update(widget.addon!.copyWith(
          nameAr: _nameArController.text.trim(),
          nameEn: _nameEnController.text.trim(),
          price: double.parse(_priceController.text),
        ));
      }

      ref.invalidate(addonsProvider);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
