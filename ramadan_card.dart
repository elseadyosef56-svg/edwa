import 'package:flutter/material.dart';
import 'package:muslim_libya/core/theme/app_theme.dart';
import 'package:muslim_libya/services/prayer_times_service.dart';

class RamadanCard extends StatelessWidget {
  final PrayerTimesModel times;
  const RamadanCard({super.key, required this.times});

  @override
  Widget build(BuildContext context) {
    final service = PrayerTimesService.instance;
    // Show Ramadan card - always show as requested by user
    // In production, check actual Hijri date
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF1A1540), const Color(0xFF2D1F60)]
              : [const Color(0xFF4F3CC9), const Color(0xFF7B5CF0)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4F3CC9).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              const Text('🌙', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'رمضان المبارك',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'أوقات الإمساك والإفطار',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Imsak & Iftar Row
          Row(
            children: [
              Expanded(
                child: _RamadanTimeItem(
                  icon: '🌙',
                  label: 'الإمساك',
                  time: service.formatTime(times.imsak),
                  color: const Color(0xFF8B6FE8),
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: Colors.white.withOpacity(0.2),
              ),
              Expanded(
                child: _RamadanTimeItem(
                  icon: '🌅',
                  label: 'الإفطار',
                  time: service.formatTime(times.maghrib),
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RamadanTimeItem extends StatelessWidget {
  final String icon;
  final String label;
  final String time;
  final Color color;

  const _RamadanTimeItem({
    required this.icon,
    required this.label,
    required this.time,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Amiri',
            color: Colors.white.withOpacity(0.8),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: TextStyle(
            fontFamily: 'Amiri',
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
