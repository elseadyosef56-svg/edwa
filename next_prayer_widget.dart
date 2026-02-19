import 'dart:async';
import 'package:flutter/material.dart';
import 'package:muslim_libya/core/theme/app_theme.dart';
import 'package:muslim_libya/services/prayer_times_service.dart';

class NextPrayerWidget extends StatefulWidget {
  final PrayerTimesModel times;
  const NextPrayerWidget({super.key, required this.times});

  @override
  State<NextPrayerWidget> createState() => _NextPrayerWidgetState();
}

class _NextPrayerWidgetState extends State<NextPrayerWidget>
    with SingleTickerProviderStateMixin {
  late Timer _timer;
  Duration _remaining = Duration.zero;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _remaining = PrayerTimesService.instance
        .getTimeUntilNextPrayer(widget.times);
    _startTimer();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _remaining = PrayerTimesService.instance
              .getTimeUntilNextPrayer(widget.times);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nextPrayer = PrayerTimesService.instance.getNextPrayerName(widget.times);
    final nextTime = PrayerTimesService.instance.getNextPrayerTime(widget.times);

    final hours = _remaining.inHours;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;

    final progress = _calculateProgress(widget.times);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryLight,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الصلاة القادمة',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    ScaleTransition(
                      scale: _pulseAnimation,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      nextPrayer,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  PrayerTimesService.instance.formatTime(nextTime),
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    color: AppColors.gold,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Countdown
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'الوقت المتبقي',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              _CountdownDisplay(
                hours: hours,
                minutes: minutes,
                seconds: seconds,
              ),
              const SizedBox(height: 8),
              // Progress bar
              SizedBox(
                width: 100,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
                    minHeight: 4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _calculateProgress(PrayerTimesModel times) {
    final now = DateTime.now();
    final prayers = [
      times.fajr,
      times.sunrise,
      times.dhuhr,
      times.asr,
      times.maghrib,
      times.isha,
    ];

    DateTime? prev;
    DateTime? next;

    for (int i = 0; i < prayers.length; i++) {
      if (now.isBefore(prayers[i])) {
        next = prayers[i];
        prev = i > 0 ? prayers[i - 1] : prayers[i].subtract(const Duration(hours: 6));
        break;
      }
    }

    if (prev == null || next == null) return 0.0;

    final total = next.difference(prev).inSeconds;
    final elapsed = now.difference(prev).inSeconds;
    return total > 0 ? (elapsed / total).clamp(0.0, 1.0) : 0.0;
  }
}

class _CountdownDisplay extends StatelessWidget {
  final int hours, minutes, seconds;
  const _CountdownDisplay({
    required this.hours,
    required this.minutes,
    required this.seconds,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TimeUnit(value: hours.toString().padLeft(2, '0'), label: 'س'),
        const _Separator(),
        _TimeUnit(value: minutes.toString().padLeft(2, '0'), label: 'د'),
        const _Separator(),
        _TimeUnit(value: seconds.toString().padLeft(2, '0'), label: 'ث'),
      ],
    );
  }
}

class _TimeUnit extends StatelessWidget {
  final String value;
  final String label;
  const _TimeUnit({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'Amiri',
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Amiri',
            color: Colors.white60,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 12, left: 3, right: 3),
      child: Text(
        ':',
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
