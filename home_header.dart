import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:muslim_libya/core/theme/app_theme.dart';

class HomeHeader extends StatelessWidget {
  final bool isDark;
  const HomeHeader({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayName = _getArabicDayName(now.weekday);
    final formattedDate = '${now.day} ${_getArabicMonth(now.month)} ${now.year}';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF0D3D22),
                  const Color(0xFF1B5E3B),
                  const Color(0xFF0A2F1A),
                ]
              : [
                  const Color(0xFF1B5E3B),
                  const Color(0xFF2E7D54),
                  const Color(0xFF1A5C3A),
                ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Top Row: Greeting + Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Hijri / Gregorian Date
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dayName,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  // Islamic ornament icon
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.mosque_rounded,
                      color: AppColors.gold,
                      size: 24,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // App Name + Basmala
              const Text(
                'بسم الله الرحمن الرحيم',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  color: Colors.white60,
                  fontSize: 16,
                  letterSpacing: 1,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              const Text(
                'مسلم ليبيا',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 4),

              Container(
                height: 2,
                width: 60,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getArabicDayName(int weekday) {
    const days = [
      'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس',
      'الجمعة', 'السبت', 'الأحد'
    ];
    return days[weekday - 1];
  }

  String _getArabicMonth(int month) {
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return months[month - 1];
  }
}
