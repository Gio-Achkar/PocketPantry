import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/pantry_store.dart';
import '../logic/expiry_rules.dart';
import '../models/pantry_item.dart';
import '../theme.dart';
import '../widgets/status_pill.dart';
import 'item_form_screen.dart';

/// Shows all the fields of one item, with Edit and Delete buttons.
class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key, required this.store, required this.itemId});

  final PantryStore store;

  /// The id (not the item itself) so the screen always shows the latest
  /// version from the store, e.g. right after editing.
  final String itemId;

  void _openEditForm(BuildContext context, PantryItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ItemFormScreen(store: store, item: item)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, PantryItem item) async {
    // The dialog returns true for Delete, false for Cancel, and null when the
    // user taps outside it. Only true deletes the item.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        content: const Text('This item will be removed from your pantry.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: statusColor(ExpiryStatus.expired),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await store.delete(item.id);
      // Go back to the list.
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final item = store.findById(itemId);
        // The item was just deleted and the screen is closing.
        if (item == null) return const Scaffold();

        final theme = Theme.of(context);
        final days = daysLeft(item.expiryDate, DateTime.now());
        final deleteColor = statusColor(ExpiryStatus.expired);

        return Scaffold(
          appBar: AppBar(title: const Text('Item details')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusPill(status: statusFor(days)),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.event_outlined,
                      label: 'Expiry date',
                      value: DateFormat('EEEE, d MMM yyyy').format(item.expiryDate),
                    ),
                    _InfoRow(
                      icon: Icons.schedule,
                      label: 'Expires',
                      value: daysText(days),
                    ),
                    _InfoRow(
                      icon: Icons.payments_outlined,
                      label: 'Price',
                      value: formatPrice(item.price),
                    ),
                    _InfoRow(
                      icon: Icons.qr_code_scanner,
                      label: 'Barcode',
                      value: item.barcode ?? 'None',
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmDelete(context, item),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: deleteColor,
                        side: BorderSide(color: deleteColor),
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _openEditForm(context, item),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One line of the detail card: icon, small label and the value.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label),
      subtitle: Text(value, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
