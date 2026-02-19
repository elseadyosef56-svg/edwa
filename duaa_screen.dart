import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:muslim_libya/core/theme/app_theme.dart';
import 'package:muslim_libya/features/duaa/data/duaa_data.dart';

class DuaaScreen extends ConsumerStatefulWidget {
  const DuaaScreen({super.key});

  @override
  ConsumerState<DuaaScreen> createState() => _DuaaScreenState();
}

class _DuaaScreenState extends ConsumerState<DuaaScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedCategory = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: DuaaCategories.categories.length,
      vsync: this,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedCategory = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categories = DuaaCategories.categories;
    final currentDuaas = categories[_selectedCategory].duaas;

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.gold, const Color(0xFFB8860B)],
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
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text('🤲', style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'الأدعية والأذكار',
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '500+ دعاء مصنف',
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Category tabs
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (ctx, i) {
                          final cat = categories[i];
                          final isSelected = _selectedCategory == i;
                          return GestureDetector(
                            onTap: () {
                              _tabController.animateTo(i);
                              setState(() => _selectedCategory = i);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${cat.icon} ${cat.name}',
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? AppColors.gold
                                      : Colors.white,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),

          // Duaa List
          Expanded(
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: currentDuaas.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) => _DuaaCard(
                duaa: currentDuaas[i],
                isDark: isDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DuaaCard extends StatefulWidget {
  final DuaaItem duaa;
  final bool isDark;
  const _DuaaCard({required this.duaa, required this.isDark});

  @override
  State<_DuaaCard> createState() => _DuaaCardState();
}

class _DuaaCardState extends State<_DuaaCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (widget.isDark ? Colors.black : AppColors.gold)
                .withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    widget.duaa.category.icon,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.duaa.title,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: widget.isDark
                          ? AppColors.textDarkPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Arabic Text
            Text(
              widget.duaa.arabicText,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 20,
                height: 1.8,
                color: widget.isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),

            // Transliteration (collapsible)
            if (_isExpanded && widget.duaa.transliteration != null) ...[
              const SizedBox(height: 12),
              Text(
                widget.duaa.transliteration!,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
            ],

            // Translation (collapsible)
            if (_isExpanded && widget.duaa.translation != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface.withOpacity(
                    widget.isDark ? 0.15 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.duaa.translation!,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 14,
                    color: widget.isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textSecondary,
                    height: 1.6,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Action buttons
            Row(
              children: [
                // Expand button
                if (widget.duaa.transliteration != null ||
                    widget.duaa.translation != null) ...[
                  _ActionButton(
                    icon: _isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    label: _isExpanded ? 'أخفِ' : 'اقرأ',
                    onTap: () => setState(() => _isExpanded = !_isExpanded),
                    color: AppColors.primary,
                    isDark: widget.isDark,
                  ),
                  const SizedBox(width: 8),
                ],

                // Copy button
                _ActionButton(
                  icon: Icons.copy_rounded,
                  label: 'نسخ',
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: widget.duaa.arabicText));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم النسخ',
                            style: TextStyle(fontFamily: 'Amiri')),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  color: AppColors.info,
                  isDark: widget.isDark,
                ),
                const SizedBox(width: 8),

                // Share button
                _ActionButton(
                  icon: Icons.share_rounded,
                  label: 'مشاركة',
                  onTap: () => Share.share(
                    '${widget.duaa.title}\n\n${widget.duaa.arabicText}\n\n#مسلم_ليبيا',
                  ),
                  color: AppColors.success,
                  isDark: widget.isDark,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool isDark;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color.withOpacity(isDark ? 0.2 : 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
