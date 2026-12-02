import 'package:flutter/material.dart';

import '../logic/expiry_rules.dart';
import '../theme.dart';

/// Small line above the list that counts the items of each status,
/// e.g. "● 2 Expired   ● 3 Soon   ● 1 OK".
class SummaryStrip extends StatelessWidget {
  const SummaryStrip({super.key, required this.statuses});

  /// The status of every item in the list.
  final List<ExpiryStatus> statuses;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final status in ExpiryStatus.values)
          _StatusCount(
            status: status,
            count: statuses.where((s) => s == status).length,
          ),
      ],
    );
  }
}

class _StatusCount extends StatelessWidget {
  const _StatusCount({required this.status, required this.count});

  final ExpiryStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: statusColor(status),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$count ${status.label}',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
