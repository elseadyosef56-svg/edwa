import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:muslim_libya/core/constants/hive_constants.dart';
import 'package:muslim_libya/core/theme/app_theme.dart';
import 'package:muslim_libya/features/settings/providers/settings_provider.dart';
import 'package:muslim_libya/services/notification_service.dart';
import 'package:muslim_libya/services/prayer_times_service.dart';
import 'package:muslim_libya/features/home/providers/prayer_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      setState(() => _appVersion = info.version);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isDark = settings.isDarkMode;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App bar header
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
                  child: Row(
                    children: [
                      const Text('⚙️', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الإعدادات',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'تخصيص تجربتك',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Settings content
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SlivenChildListDelegate([
                // APPEARANCE SECTION
                _SectionHeader(label: 'المظهر', isDark: isDark),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: isDark
                          ? Icons.wb_sunny_rounded
                          : Icons.nightlight_round,
                      iconColor: isDark ? AppColors.gold : AppColors.primary,
                      title: 'الوضع الليلي',
                      subtitle: isDark ? 'مفعّل' : 'معطّل',
                      trailing: Switch(
                        value: isDark,
                        onChanged: (_) => notifier.toggleDarkMode(),
                        activeColor: AppColors.primary,
                      ),
                      isDark: isDark,
                    ),
                    _Divider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.language_rounded,
                      iconColor: AppColors.info,
                      title: 'اللغة',
                      subtitle: settings.language == 'ar' ? 'العربية' : 'English',
                      trailing: DropdownButton<String>(
                        value: settings.language,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: 'ar', child: Text('عربي', style: TextStyle(fontFamily: 'Amiri'))),
                          DropdownMenuItem(value: 'en', child: Text('English', style: TextStyle(fontFamily: 'Amiri'))),
                        ],
                        onChanged: (lang) {
                          if (lang != null) notifier.setLanguage(lang);
                        },
                      ),
                      isDark: isDark,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // NOTIFICATIONS SECTION
                _SectionHeader(label: 'الإشعارات والأذان', isDark: isDark),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: Icons.notifications_rounded,
                      iconColor: AppColors.warning,
                      title: 'إشعارات الصلاة',
                      subtitle: 'تلقي إشعار عند دخول وقت الصلاة',
                      trailing: Switch(
                        value: settings.notificationsEnabled,
                        onChanged: (_) async {
                          await notifier.toggleNotifications();
                          if (settings.notificationsEnabled) {
                            await NotificationService.instance.cancelAllNotifications();
                          } else {
                            final times = await PrayerTimesService.instance.getPrayerTimes();
                            await NotificationService.instance.schedulePrayerNotifications(times);
                            ref.invalidate(prayerTimesProvider);
                          }
                        },
                        activeColor: AppColors.primary,
                      ),
                      isDark: isDark,
                    ),
                    _Divider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.alarm_rounded,
                      iconColor: AppColors.fajrColor,
                      title: 'تنبيه قبل الأذان',
                      subtitle: 'تنبيه قبل 10 دقائق من الأذان',
                      trailing: Switch(
                        value: settings.preAdhanAlert,
                        onChanged: (_) => notifier.togglePreAdhanAlert(),
                        activeColor: AppColors.primary,
                      ),
                      isDark: isDark,
                    ),
                    _Divider(isDark: isDark),
                    _SettingsTile(
                      icon: Icons.music_note_rounded,
                      iconColor: AppColors.success,
                      title: 'صوت الأذان',
                      subtitle: 'مشاري راشد العفاسي',
                      trailing: const Icon(Icons.check_circle_rounded,
                          color: AppColors.success),
                      isDark: isDark,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // QURAN SECTION
                _SectionHeader(label: 'القرآن والصوت', isDark: isDark),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: Icons.download_rounded,
                      iconColor: AppColors.primary,
                      title: 'تحميل السور للاستماع الغير متصل',
                      subtitle: settings.downloadAudio
                          ? 'مفعّل - سيتم التحميل تلقائياً'
                          : 'معطّل - البث المباشر فقط',
                      trailing: Switch(
                        value: settings.downloadAudio,
                        onChanged: (_) => notifier.toggleDownloadAudio(),
                        activeColor: AppColors.primary,
                      ),
                      isDark: isDark,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // PRAYER CALCULATION
                _SectionHeader(label: 'حساب أوقات الصلاة', isDark: isDark),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: Icons.calculate_rounded,
                      iconColor: AppColors.gold,
                      title: 'طريقة الحساب',
                      subtitle: _getMethodName(settings.calculationMethod),
                      trailing: DropdownButton<String>(
                        value: settings.calculationMethod,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(
                              value: 'egyptian',
                              child: Text('الهيئة المصرية',
                                  style: TextStyle(fontFamily: 'Amiri'))),
                          DropdownMenuItem(
                              value: 'umm_al_qura',
                              child: Text('أم القرى',
                                  style: TextStyle(fontFamily: 'Amiri'))),
                          DropdownMenuItem(
                              value: 'muslim_world_league',
                              child: Text('رابطة العالم الإسلامي',
                                  style: TextStyle(fontFamily: 'Amiri'))),
                          DropdownMenuItem(
                              value: 'karachi',
                              child: Text('الجمعية الإسلامية - كراتشي',
                                  style: TextStyle(fontFamily: 'Amiri'))),
                        ],
                        onChanged: (method) {
                          if (method != null) {
                            notifier.setCalculationMethod(method);
                            PrayerTimesService.instance.clearCache();
                            ref.invalidate(prayerTimesProvider);
                          }
                        },
                      ),
                      isDark: isDark,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ABOUT SECTION
                _SectionHeader(label: 'حول التطبيق', isDark: isDark),
                _AboutCard(isDark: isDark, version: _appVersion),

                const SizedBox(height: 30),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _getMethodName(String method) {
    switch (method) {
      case 'egyptian':
        return 'الهيئة المصرية العامة للمساحة';
      case 'umm_al_qura':
        return 'أم القرى، مكة المكرمة';
      case 'muslim_world_league':
        return 'رابطة العالم الإسلامي';
      case 'karachi':
        return 'الجمعية الإسلامية (كراتشي)';
      default:
        return method;
    }
  }
}

class _AboutCard extends StatelessWidget {
  final bool isDark;
  final String version;

  const _AboutCard({required this.isDark, required this.version});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.darkCard, const Color(0xFF1F2E23)]
              : [AppColors.white, AppColors.primarySurface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // App icon area
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Center(
              child: Text('🕌', style: TextStyle(fontSize: 40)),
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'مسلم ليبيا',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          Text(
            'Muslim Libya',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 14,
              color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'الإصدار $version',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 12,
              color: AppColors.gold,
            ),
          ),

          const SizedBox(height: 20),
          Divider(
            color: AppColors.primary.withOpacity(0.15),
          ),
          const SizedBox(height: 16),

          // Developer info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(isDark ? 0.15 : 0.06),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.code_rounded, color: AppColors.gold, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'تصميم وتطوير',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 14,
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'يوسف السيد',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'مبرمج ومطور مواقع وتطبيقات\nمتخصص في الأمن السيبراني والذكاء الاصطناعي',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 15,
                    height: 1.8,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                  ),
                  child: const Text(
                    '© جميع الحقوق محفوظة ليوسف السيد',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 13,
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final bool isDark;
  const _SectionHeader({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, right: 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final bool isDark;
  final List<Widget> children;

  const _SettingsCard({required this.isDark, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;
  final bool isDark;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.textDarkPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 12,
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final bool isDark;
  const _Divider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 72),
      child: Divider(
        color: isDark ? AppColors.darkBorder : const Color(0xFFE5E7EB),
        height: 1,
      ),
    );
  }
}

// Extension for SliverList
class SlivenChildListDelegate extends SliverChildListDelegate {
  SlivenChildListDelegate(super.children);
}
