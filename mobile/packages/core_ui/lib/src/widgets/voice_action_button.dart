import 'package:flutter/material.dart';

/// Oversized accessible button with custom copper-marigold or crimson gradient.
class VoiceActionButton extends StatelessWidget {
  const VoiceActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isActive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final startColor = isActive ? scheme.error : const Color(0xFFFF8C24);
    final endColor = isActive ? const Color(0xFFBE123C) : const Color(0xFFD95D00);

    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onPressed,
          child: Ink(
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: onPressed == null
                    ? [
                        scheme.surfaceContainerHighest,
                        scheme.surfaceContainerHighest,
                      ]
                    : [startColor, endColor],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: onPressed == null
                  ? null
                  : [
                      BoxShadow(
                        color: startColor.withValues(alpha: 0.30),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 28,
                  color: onPressed == null
                      ? scheme.onSurfaceVariant
                      : Colors.white,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: onPressed == null
                          ? scheme.onSurfaceVariant
                          : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
