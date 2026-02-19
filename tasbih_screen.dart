import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import 'package:muslim_libya/core/theme/app_theme.dart';
import 'package:muslim_libya/features/tasbih/providers/tasbih_provider.dart';

class TasbihScreen extends ConsumerStatefulWidget {
  const TasbihScreen({super.key});

  @override
  ConsumerState<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends ConsumerState<TasbihScreen>
    with TickerProviderStateMixin {
  late AnimationController _ringController;
  late AnimationController _tapController;
  late AnimationController _glowController;
  late Animation<double> _tapScale;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _tapScale = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _tapController, curve: Curves.easeOut),
    );

    _glowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ringController.dispose();
    _tapController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    // Haptic feedback
    HapticFeedback.selectionClick();
    try {
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (hasVibrator) {
        Vibration.vibrate(duration: 30, amplitude: 80);
      }
    } catch (_) {}

    _tapController.forward().then((_) => _tapController.reverse());
    _glowController.forward().then((_) => _glowController.reverse());

    ref.read(tasbihProvider.notifier).increment();
  }

  @override
  Widget build(BuildContext context) {
    final tasbih = ref.watch(tasbihProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = tasbih.count / tasbih.target;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [AppColors.darkBackground, const Color(0xFF0D1F14)]
                : [AppColors.background, const Color(0xFFEAF5EE)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المسبحة الرقمية',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => _showZikrPicker(context, ref),
                          icon: const Icon(Icons.list_rounded),
                          tooltip: 'اختر الذكر',
                        ),
                        IconButton(
                          onPressed: () => _showResetDialog(context, ref),
                          icon: const Icon(Icons.refresh_rounded),
                          tooltip: 'إعادة تعيين',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Current Zikr
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(isDark ? 0.2 : 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.2),
                    ),
                  ),
                  child: Text(
                    tasbih.currentZikr,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.primaryLight : AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

              // Main Tasbih Button
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: _onTap,
                    child: ScaleTransition(
                      scale: _tapScale,
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_ringController, _glowAnim]),
                        builder: (context, child) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              // Glow effect on tap
                              if (_glowAnim.value > 0)
                                Container(
                                  width: 240 + (_glowAnim.value * 40),
                                  height: 240 + (_glowAnim.value * 40),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primary.withOpacity(
                                      0.15 * (1 - _glowAnim.value),
                                    ),
                                  ),
                                ),

                              // Rotating ring
                              SizedBox(
                                width: 230,
                                height: 230,
                                child: CircularProgressIndicator(
                                  value: progress.clamp(0.0, 1.0),
                                  strokeWidth: 6,
                                  backgroundColor: isDark
                                      ? AppColors.darkCard
                                      : AppColors.cardLight,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    progress >= 1
                                        ? AppColors.gold
                                        : AppColors.primary,
                                  ),
                                  strokeCap: StrokeCap.round,
                                ),
                              ),

                              // Button circle
                              Container(
                                width: 190,
                                height: 190,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.primary,
                                      AppColors.primaryLight,
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.4),
                                      blurRadius: 30,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${tasbih.count}',
                                      style: const TextStyle(
                                        fontFamily: 'Amiri',
                                        color: Colors.white,
                                        fontSize: 52,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'اضغط للتسبيح',
                                      style: TextStyle(
                                        fontFamily: 'Amiri',
                                        color: Colors.white.withOpacity(0.7),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              // Stats Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(
                      label: 'العدد',
                      value: '${tasbih.count}',
                      color: AppColors.primary,
                    ),
                    _StatItem(
                      label: 'الهدف',
                      value: '${tasbih.target}',
                      color: AppColors.gold,
                    ),
                    _StatItem(
                      label: 'المتبقي',
                      value: '${(tasbih.target - tasbih.count).clamp(0, tasbih.target)}',
                      color: AppColors.info,
                    ),
                    _StatItem(
                      label: 'الجولات',
                      value: '${tasbih.rounds}',
                      color: AppColors.success,
                    ),
                  ],
                ),
              ),

              // Target selector
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: _TargetSelector(
                  current: tasbih.target,
                  onChanged: (val) =>
                      ref.read(tasbihProvider.notifier).setTarget(val),
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('إعادة تعيين', style: TextStyle(fontFamily: 'Amiri')),
        content: const Text('هل تريد إعادة تعيين العداد؟',
            style: TextStyle(fontFamily: 'Amiri')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Amiri')),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(tasbihProvider.notifier).reset();
              Navigator.pop(ctx);
            },
            child: const Text('إعادة تعيين', style: TextStyle(fontFamily: 'Amiri')),
          ),
        ],
      ),
    );
  }

  void _showZikrPicker(BuildContext context, WidgetRef ref) {
    final zikrs = TasbihNotifier.zikrList;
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
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Text(
              'اختر الذكر',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            ...zikrs.asMap().entries.map((entry) {
              return ListTile(
                title: Text(
                  entry.value.zikr,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  'الهدف: ${entry.value.target}',
                  style: const TextStyle(fontFamily: 'Amiri', fontSize: 13),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  ref.read(tasbihProvider.notifier).selectZikr(entry.key);
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 12,
              color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetSelector extends StatelessWidget {
  final int current;
  final ValueChanged<int> onChanged;
  final bool isDark;

  const _TargetSelector({
    required this.current,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final targets = [33, 99, 100, 1000];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'الهدف: ',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 14,
            color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
          ),
        ),
        ...targets.map((t) {
          final isSelected = current == t;
          return GestureDetector(
            onTap: () => onChanged(t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? AppColors.darkCard : AppColors.cardLight),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$t',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? AppColors.textDarkPrimary : AppColors.textPrimary),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
