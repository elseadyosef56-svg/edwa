import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:muslim_libya/core/theme/app_theme.dart';
import 'package:muslim_libya/features/khatma/providers/khatma_provider.dart';
import 'package:muslim_libya/services/notification_service.dart';

class KhatmaScreen extends ConsumerStatefulWidget {
  const KhatmaScreen({super.key});

  @override
  ConsumerState<KhatmaScreen> createState() => _KhatmaScreenState();
}

class _KhatmaScreenState extends ConsumerState<KhatmaScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _circleController;
  late Animation<double> _circleAnim;

  @override
  void initState() {
    super.initState();
    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _circleAnim = CurvedAnimation(
      parent: _circleController,
      curve: Curves.easeOutCubic,
    );
    _circleController.forward();
  }

  @override
  void dispose() {
    _circleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final khatma = ref.watch(khatmaProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final progress = khatma.pagesRead / 604;
    final juzCompleted = (khatma.pagesRead / (604 / 30)).floor();
    final percentProgress = (progress * 100).toStringAsFixed(1);
    final dailyWird = _calculateDailyWird(khatma);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ختمة القرآن', style: TextStyle(fontFamily: 'Amiri')),
        actions: [
          IconButton(
            onPressed: () => _showOptionsDialog(context, ref, khatma),
            icon: const Icon(Icons.more_vert_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Progress Circle
            AnimatedBuilder(
              animation: _circleAnim,
              builder: (ctx, child) {
                return Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Circle progress
                      SizedBox(
                        width: 180,
                        height: 180,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 180,
                              height: 180,
                              child: CircularProgressIndicator(
                                value: progress * _circleAnim.value,
                                strokeWidth: 12,
                                backgroundColor: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.cardLight,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  progress >= 1
                                      ? AppColors.gold
                                      : AppColors.primary,
                                ),
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$percentProgress%',
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? AppColors.textDarkPrimary
                                        : AppColors.primary,
                                  ),
                                ),
                                Text(
                                  'مكتمل',
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 14,
                                    color: isDark
                                        ? AppColors.textDarkSecondary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // Stats Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.3,
              children: [
                _StatCard(
                  icon: '📄',
                  label: 'الصفحات المقروءة',
                  value: '${khatma.pagesRead} / 604',
                  color: AppColors.primary,
                  isDark: isDark,
                ),
                _StatCard(
                  icon: '📚',
                  label: 'الأجزاء المكتملة',
                  value: '$juzCompleted / 30',
                  color: AppColors.gold,
                  isDark: isDark,
                ),
                _StatCard(
                  icon: '📅',
                  label: 'أيام القراءة',
                  value: '${khatma.daysReading}',
                  color: AppColors.info,
                  isDark: isDark,
                ),
                _StatCard(
                  icon: '🏆',
                  label: 'الختمات المكتملة',
                  value: '${khatma.completedKhatmas}',
                  color: AppColors.success,
                  isDark: isDark,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Daily Wird Suggestion
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF6366F1),
                    const Color(0xFF8B5CF6),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Text('📖', style: TextStyle(fontSize: 24)),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الورد اليومي المقترح',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'لإتمام الختمة في الوقت المحدد',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _WirdBlock(
                        label: 'الصفحات',
                        value: '${dailyWird.pages}',
                      ),
                      Container(width: 1, height: 40, color: Colors.white30),
                      _WirdBlock(
                        label: 'من صفحة',
                        value: '${khatma.pagesRead + 1}',
                      ),
                      Container(width: 1, height: 40, color: Colors.white30),
                      _WirdBlock(
                        label: 'إلى صفحة',
                        value: '${khatma.pagesRead + dailyWird.pages}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        ref.read(khatmaProvider.notifier).updatePages(
                              khatma.pagesRead + dailyWird.pages,
                            );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'تم تسجيل الورد اليومي ✅',
                              style: TextStyle(fontFamily: 'Amiri'),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF6366F1),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'سجّل ورد اليوم',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Update pages input
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تحديث الصفحات',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Slider(
                          value: khatma.pagesRead.toDouble(),
                          min: 0,
                          max: 604,
                          divisions: 604,
                          label: '${khatma.pagesRead}',
                          activeColor: AppColors.primary,
                          onChanged: (val) {
                            ref
                                .read(khatmaProvider.notifier)
                                .updatePages(val.round());
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${khatma.pagesRead}',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.textDarkPrimary
                              : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  _DailyWird _calculateDailyWird(KhatmaState khatma) {
    final remaining = 604 - khatma.pagesRead;
    if (khatma.targetDays <= 0 || khatma.daysReading >= khatma.targetDays) {
      return _DailyWird(pages: 20);
    }
    final daysLeft = khatma.targetDays - khatma.daysReading;
    final pagesPerDay = (remaining / daysLeft).ceil();
    return _DailyWird(pages: pagesPerDay.clamp(1, 60));
  }

  void _showOptionsDialog(
      BuildContext context, WidgetRef ref, KhatmaState khatma) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.restart_alt_rounded,
                  color: AppColors.error),
              title: const Text('بدء ختمة جديدة',
                  style: TextStyle(fontFamily: 'Amiri')),
              onTap: () {
                ref.read(khatmaProvider.notifier).reset();
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_rounded,
                  color: AppColors.primary),
              title: const Text('تفعيل التذكير اليومي',
                  style: TextStyle(fontFamily: 'Amiri')),
              onTap: () async {
                await NotificationService.instance
                    .scheduleKhatmaReminder(const TimeOfDay(hour: 8, minute: 0));
                if (ctx.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم تفعيل التذكير اليومي عند الساعة 8 صباحاً',
                          style: TextStyle(fontFamily: 'Amiri')),
                    ),
                  );
                  Navigator.pop(ctx);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyWird {
  final int pages;
  const _DailyWird({required this.pages});
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;
  final bool isDark;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 12,
              color: isDark
                  ? AppColors.textDarkSecondary
                  : AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _WirdBlock extends StatelessWidget {
  final String label;
  final String value;
  const _WirdBlock({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Amiri',
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Amiri',
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
