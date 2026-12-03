import 'package:flutter/material.dart';

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.isDestructive = false,
    this.minWidth,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDestructive;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final style = FilledButton.styleFrom(
      backgroundColor: isDestructive ? colors.error : colors.primary,
      foregroundColor: Colors.white,
      minimumSize: Size(minWidth ?? 48, 48),
      disabledBackgroundColor: colors.outline,
    );

    if (isLoading) {
      return FilledButton(
        style: style,
        onPressed: null,
        child: const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      );
    }

    if (icon != null) {
      return FilledButton.icon(
        style: style,
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
      );
    }

    return FilledButton(
      style: style,
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

