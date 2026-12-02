import 'package:flutter/material.dart';

import '../logic/expiry_rules.dart';
import '../theme.dart';

/// The colored status label: "Expired" (red), "Soon" (orange) or "OK" (green).
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final ExpiryStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor(status),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
