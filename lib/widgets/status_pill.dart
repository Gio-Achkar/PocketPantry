import 'package:flutter/material.dart';

import '../logic/expiry_rules.dart';
import '../theme.dart';

/// The colored status label: "Expired" (red), "Soon" (orange) or "OK" (green).
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status, this.large = false});

  final ExpiryStatus status;

  /// Bigger version, used next to the large name on the detail screen.
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: large
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 7)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor(status),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: Colors.white,
          fontSize: large ? 15 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
