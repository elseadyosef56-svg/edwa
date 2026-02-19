import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:muslim_libya/core/theme/app_theme.dart';
import 'package:muslim_libya/features/home/providers/prayer_provider.dart';
import 'package:muslim_libya/features/home/widgets/prayer_times_card.dart';
import 'package:muslim_libya/features/home/widgets/next_prayer_widget.dart';
import 'package:muslim_libya/features/home/widgets/ramadan_card.dart';
import 'package:muslim_libya/features/home/widgets/quick_actions_grid.dart';
import 'package:muslim_libya/features/home/widgets/home_header.dart';
import 'package:muslim_libya/features/settings/providers/settings_provider.dart';
import 'package:muslim_libya/services/prayer_times_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _fadeController.forward();

    // Daily refresh at midnight
    _scheduleRefresh();
  }

  void _scheduleRefresh() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final untilMidnight = midnight.difference(now);
    _refreshTimer = Timer(untilMidnight, () {
      PrayerTimesService.instance.clearCache();
      ref.invalidate(prayerTimesProvider);
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prayerAsync = ref.watch(prayerTimesProvider);
    final settings = ref.watch(settingsProvider);
    final isDark = settings.isDarkMode;

    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Gradient Header
            SliverToBoxAdapter(
              child: HomeHeader(isDark: isDark),
            ),

            // Main Content
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 20),

                  // Next Prayer Countdown
                  prayerAsync.when(
                    data: (times) => NextPrayerWidget(times: times),
                    loading: () => const _LoadingCard(height: 120),
                    error: (e, _) => _ErrorCard(onRetry: () {
                      ref.invalidate(prayerTimesProvider);
                    }),
                  ),

                  const SizedBox(height: 16),

                  // Prayer Times Full Card
                  prayerAsync.when(
                    data: (times) => PrayerTimesCard(times: times),
                    loading: () => const _LoadingCard(height: 280),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 16),

                  // Ramadan Card (conditionally shown)
                  prayerAsync.when(
                    data: (times) => RamadanCard(times: times),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 20),

                  // Quick Actions
                  const QuickActionsGrid(),

                  const SizedBox(height: 30),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final double height;
  const _LoadingCard({required this.height});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.cardLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          strokeWidth: 2,
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorCard({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error),
            const SizedBox(height: 8),
            Text(
              'تعذر تحميل أوقات الصلاة',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.error,
              ),
            ),
            TextButton(
              onPressed: onRetry,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
