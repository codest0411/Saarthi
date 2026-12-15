import 'package:flutter/material.dart';

/// Displays a non-distracting safety reminder when the vehicle is detected in motion.
class SafetyLockBanner extends StatelessWidget {
  const SafetyLockBanner({
    super.key,
    required this.speedKmh,
  });

  final double speedKmh;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF59E0B)),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield_outlined, color: Color(0xFFB45309)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Driving mode (${speedKmh.toStringAsFixed(0)} km/h): typing locked for safety. Use voice or stop first.',
              style: const TextStyle(
                color: Color(0xFF78350F),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
