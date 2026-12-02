import 'package:flutter/material.dart';

import '../logic/expiry_rules.dart';
import '../theme.dart';

/// White chips in the header that count the items of each status,
/// e.g. "● 2 Expired   ● 3 Soon   ● 1 OK".
class SummaryStrip extends StatelessWidget {
  const SummaryStrip({super.key, required this.statuses});

  /// The status of every item in the list.
  final List<ExpiryStatus> statuses;

  @override
  Widget build(BuildContext context) {
    // Three chips of equal width that together fill the whole row.
    return Row(
      children: [
        for (final status in ExpiryStatus.values) ...[
          if (status != ExpiryStatus.values.first) const SizedBox(width: 8),
          Expanded(
            child: _StatusCount(
              status: status,
              count: statuses.where((s) => s == status).length,
            ),
          ),
        ],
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      // Almost white (92%), so the colored dots are easy to see but the chips
      // are a little softer than pure white next to the title.
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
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
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
        ],
      ),
    );
  }
}
