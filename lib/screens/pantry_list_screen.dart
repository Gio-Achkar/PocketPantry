import 'package:flutter/material.dart';

import '../data/pantry_store.dart';
import '../logic/expiry_rules.dart';
import '../models/pantry_item.dart';
import '../widgets/status_pill.dart';
import '../widgets/summary_strip.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

/// Home screen: the sorted list of items.
class PantryListScreen extends StatelessWidget {
  const PantryListScreen({super.key, required this.store});

  final PantryStore store;

  void _openAddForm(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ItemFormScreen(store: store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds this screen every time the store calls notifyListeners().
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final today = DateTime.now();
        final items = sortItems(store.items, today);
        final statuses = [
          for (final item in items) statusFor(daysLeft(item.expiryDate, today)),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Text('PocketPantry (${items.length})'),
            // The summary chips sit inside the teal header, under the title.
            // They are hidden when the pantry is empty.
            bottom: items.isEmpty
                ? null
                : PreferredSize(
                    preferredSize: const Size.fromHeight(44),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: SummaryStrip(statuses: statuses),
                    ),
                  ),
          ),
          body: items.isEmpty
              ? const _EmptyPantry()
              : _ItemList(store: store, items: items, today: today),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddForm(context),
            icon: const Icon(Icons.add),
            label: const Text('Add item'),
          ),
        );
      },
    );
  }
}

class _ItemList extends StatelessWidget {
  const _ItemList({
    required this.store,
    required this.items,
    required this.today,
  });

  final PantryStore store;
  final List<PantryItem> items;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      // Bottom padding so the last card is not hidden behind the button.
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return _ItemCard(
          item: item,
          today: today,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ItemDetailScreen(store: store, itemId: item.id),
            ),
          ),
        );
      },
    );
  }
}

/// One row of the list: name + status label, then days text + price.
class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.today,
    required this.onTap,
  });

  final PantryItem item;
  final DateTime today;

  /// Opens the detail screen.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = daysLeft(item.expiryDate, today);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusPill(status: statusFor(days)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    daysText(days),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatPrice(item.price),
                    style: theme.textTheme.titleSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when there are no items.
class _EmptyPantry extends StatelessWidget {
  const _EmptyPantry();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_basket_outlined,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('Your pantry is empty', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tap "Add item" to record the food you have at home.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
