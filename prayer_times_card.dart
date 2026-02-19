import 'package:flutter/material.dart';
import 'package:muslim_libya/core/theme/app_theme.dart';
import 'package:muslim_libya/services/prayer_times_service.dart';

class PrayerTimesCard extends StatelessWidget {
  final PrayerTimesModel times;
  const PrayerTimesCard({super.key, required this.times});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final service = PrayerTimesService.instance;
    final currentPrayer = service.getCurrentPrayerName(times);

    final prayers = [
      _PrayerRow(name: 'الفجر', time: service.formatTime(times.fajr), icon: '🌙', color: AppColors.fajrColor),
      _PrayerRow(name: 'الشروق', time: service.formatTime(times.sunrise), icon: '🌅', color: AppColors.warning),
      _PrayerRow(name: 'الظهر', time: service.formatTime(times.dhuhr), icon: '☀️', color: AppColors.dhuhrColor),
      _PrayerRow(name: 'العصر', time: service.formatTime(times.asr), icon: '🌤️', color: AppColors.asrColor),
      _PrayerRow(name: 'المغرب', time: service.formatTime(times.maghrib), icon: '🌆', color: AppColors.maghribColor),
      _PrayerRow(name: 'العشاء', time: service.formatTime(times.isha), icon: '🌠', color: AppColors.ishaColor),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.primary).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'أوقات الصلاة',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        'ليبيا',
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Divider(
              color: isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
              height: 1,
            ),
            const SizedBox(height: 12),

            // Prayer rows
            ...prayers.map((prayer) {
              final isActive = prayer.name == currentPrayer;
              return _PrayerListItem(
                prayer: prayer,
                isActive: isActive,
                isDark: isDark,
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _PrayerRow {
  final String name;
  final String time;
  final String icon;
  final Color color;
  const _PrayerRow({
    required this.name,
    required this.time,
    required this.icon,
    required this.color,
  });
}

class _PrayerListItem extends StatelessWidget {
  final _PrayerRow prayer;
  final bool isActive;
  final bool isDark;

  const _PrayerListItem({
    required this.prayer,
    required this.isActive,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isActive
            ? prayer.color.withOpacity(isDark ? 0.2 : 0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: isActive
            ? Border.all(color: prayer.color.withOpacity(0.4), width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          // Color indicator
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: isActive ? prayer.color : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),

          // Icon
          Text(prayer.icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),

          // Name
          Expanded(
            child: Text(
              prayer.name,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 17,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive
                    ? prayer.color
                    : (isDark ? AppColors.textDarkPrimary : AppColors.textPrimary),
              ),
            ),
          ),

          // Time
          Text(
            prayer.time,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 15,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isActive
                  ? prayer.color
                  : (isDark ? AppColors.textDarkSecondary : AppColors.textSecondary),
            ),
          ),

          if (isActive) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: prayer.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'الآن',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
