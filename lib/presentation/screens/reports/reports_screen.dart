import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/models/models.dart';
import '../../providers/providers.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reportAsync = ref.watch(dailyReportProvider(_selectedDate));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dailyReport),
      ),
      body: Column(
        children: [
          // Date selector
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('yyyy-MM-dd').format(_selectedDate),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios),
                      onPressed: () {
                        setState(() {
                          _selectedDate =
                              _selectedDate.subtract(const Duration(days: 1));
                        });
                      },
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.calendar_today),
                      label: Text(l10n.selectDate),
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          setState(() => _selectedDate = date);
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios),
                      onPressed: _selectedDate.isBefore(
                              DateTime.now().subtract(const Duration(days: 1)))
                          ? () {
                              setState(() {
                                _selectedDate =
                                    _selectedDate.add(const Duration(days: 1));
                              });
                            }
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Report content
          Expanded(
            child: reportAsync.when(
              data: (report) {
                final totalSales = report['total_sales'] as double;
                final orderCount = report['order_count'] as int;
                final orders = report['orders'] as List;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary cards
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryCard(
                              title: l10n.totalSales,
                              value: l10n.currency(totalSales),
                              icon: Icons.attach_money,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _SummaryCard(
                              title: l10n.orderCount,
                              value: '$orderCount',
                              icon: Icons.receipt_long,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Export button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.orderDetails,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.file_download),
                            label: Text(l10n.exportToCSV),
                            onPressed: orders.isEmpty
                                ? null
                                : () => _exportToCSV(context, report),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Orders list
                      if (orders.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.inbox_outlined,
                                  size: 80,
                                  color: Colors.grey[300],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.noOrders,
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...orders.map((order) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ExpansionTile(
                              title: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat('HH:mm').format(order.createdAt),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    l10n.currency(order.total),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              children: [
                                const Divider(),
                                ...order.items.map((item) {
                                  return ListTile(
                                    dense: true,
                                    title: Text(
                                      '${item.quantity}x ${l10n.isArabic ? item.productNameAr : item.productNameEn}',
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            // '${l10n.isArabic ? item.size.nameAr : item.size.nameEn}'
                                            _getSizeName(
                                                item.size, l10n.isArabic)),
                                        if (item.addons.isNotEmpty)
                                          Text(
                                            item.addons
                                                .map((a) => l10n.isArabic
                                                    ? a.addonNameAr
                                                    : a.addonNameEn)
                                                .join(', '),
                                            style: TextStyle(
                                                color: Colors.grey[600]),
                                          ),
                                      ],
                                    ),
                                    trailing: Text(
                                      l10n.currency(item.totalPrice),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  );
                                }).toList(),
                              ],
                            ),
                          );
                        }).toList(),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportToCSV(
      BuildContext context, Map<String, dynamic> report) async {
    final l10n = AppLocalizations.of(context);
    final orders = report['orders'] as List;

    try {
      // Prepare CSV data
      List<List<dynamic>> rows = [];

      // Headers
      rows.add([
        'Order ID',
        'Time',
        'Product',
        'Size',
        'Quantity',
        'Unit Price',
        'Add-ons',
        'Total',
      ]);

      // Data rows
      for (var order in orders) {
        for (var item in order.items) {
          final addonsText = item.addons
              .map((a) =>
                  '${l10n.isArabic ? a.addonNameAr : a.addonNameEn} (+${a.price})')
              .join(', ');

          rows.add([
            order.id.substring(0, 8),
            DateFormat('HH:mm:ss').format(order.createdAt),
            l10n.isArabic ? item.productNameAr : item.productNameEn,
            _getSizeName(item.size, l10n.isArabic),
            item.quantity,
            item.unitPrice,
            addonsText,
            item.totalPrice,
          ]);
        }
      }

      // Convert to CSV
      String csv = const ListToCsvConverter().convert(rows);

      // Save file
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: l10n.exportToCSV,
        fileName:
            'kasheir_report_${DateFormat('yyyy-MM-dd').format(_selectedDate)}.csv',
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (outputPath != null) {
        await File(outputPath).writeAsString(csv);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${l10n.exportToCSV} - Success'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

String _getSizeName(ProductSize size, bool isArabic) {
  if (isArabic) {
    switch (size) {
      case ProductSize.small:
        return 'صغير';
      case ProductSize.medium:
        return 'وسط';
      case ProductSize.large:
        return 'كبير';
    }
  } else {
    switch (size) {
      case ProductSize.small:
        return 'Small';
      case ProductSize.medium:
        return 'Medium';
      case ProductSize.large:
        return 'Large';
    }
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
