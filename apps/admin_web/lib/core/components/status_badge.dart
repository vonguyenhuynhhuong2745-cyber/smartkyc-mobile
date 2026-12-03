import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final KycStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isWarningOrError = status == KycStatus.error ||
        status == KycStatus.needsResubmission ||
        status == KycStatus.rejected;
    final isApproved = status == KycStatus.approved;

    final backgroundColor = isWarningOrError
        ? colors.errorContainer
        : isApproved
            ? const Color(0xFFDEF7EC)
            : colors.primaryContainer;

    final textColor = isWarningOrError
        ? colors.error
        : isApproved
            ? const Color(0xFF03543F)
            : colors.primary;

    final iconData = isWarningOrError
        ? Icons.error_outline
        : isApproved
            ? Icons.check_circle_outline
            : Icons.pending_outlined;

    return Semantics(
      label: 'Trạng thái hồ sơ: ${status.label}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconData, size: 14, color: textColor),
            const SizedBox(width: 4),
            Text(
              status.label,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

