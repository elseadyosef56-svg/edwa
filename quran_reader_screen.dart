import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:muslim_libya/core/constants/hive_constants.dart';
import 'package:muslim_libya/core/theme/app_theme.dart';
import 'package:muslim_libya/features/quran/data/surah_list.dart';
import 'package:muslim_libya/features/quran/providers/quran_provider.dart';

class QuranReaderScreen extends ConsumerStatefulWidget {
  final int surahNumber;
  final int initialPage;

  const QuranReaderScreen({
    super.key,
    required this.surahNumber,
    required this.initialPage,
  });

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  late PageController _pageController;
  late AudioPlayer _audioPlayer;
  int _currentPage = 1;
  double _fontScale = 1.0;
  bool _isNightMode = false;
  bool _showControls = true;
  bool _isAudioPlaying = false;
  bool _isAudioLoading = false;
  late SurahInfo _currentSurah;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _currentSurah = SurahList.surahs
        .firstWhere((s) => s.number == widget.surahNumber,
            orElse: () => SurahList.surahs.first);
    _pageController = PageController(initialPage: widget.initialPage - 1);
    _audioPlayer = AudioPlayer();
    _setupAudio();
  }

  void _setupAudio() {
    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isAudioPlaying = state.playing &&
              state.processingState != ProcessingState.completed;
          _isAudioLoading =
              state.processingState == ProcessingState.loading ||
                  state.processingState == ProcessingState.buffering;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio() async {
    if (_isAudioPlaying) {
      await _audioPlayer.pause();
      return;
    }

    try {
      setState(() => _isAudioLoading = true);
      final surahNum = widget.surahNumber.toString().padLeft(3, '0');
      final audioUrl =
          '${AppConstants.alafasyBaseUrl}$surahNum.mp3';

      await _audioPlayer.setAudioSource(
        AudioSource.uri(
          Uri.parse(audioUrl),
          tag: MediaItem(
            id: 'surah_${widget.surahNumber}',
            title: _currentSurah.arabicName,
            artist: 'مشاري راشد العفاسي',
            artUri: null,
          ),
        ),
      );
      await _audioPlayer.play();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذر تشغيل الصوت. تحقق من الاتصال.',
                style: TextStyle(fontFamily: 'Amiri')),
          ),
        );
      }
    }
  }

  void _saveLastRead() {
    ref.read(lastReadProvider.notifier).save(
          surahNumber: _currentSurah.number,
          surahName: _currentSurah.arabicName,
          ayahNumber: 1,
          page: _currentPage,
        );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isNightMode || Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: _isNightMode
          ? const Color(0xFF0D1505)
          : (isDark ? AppColors.darkBackground : const Color(0xFFF5F0E8)),
      body: Stack(
        children: [
          // Page viewer for Quran pages
          GestureDetector(
            onTap: () => setState(() => _showControls = !_showControls),
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (page) {
                setState(() => _currentPage = page + 1);
                _saveLastRead();
                // Update current surah based on page
                final surah = SurahList.surahs.lastWhere(
                  (s) => s.startPage <= _currentPage,
                  orElse: () => SurahList.surahs.first,
                );
                if (surah.number != _currentSurah.number) {
                  setState(() => _currentSurah = surah);
                }
              },
              itemCount: AppConstants.totalPages,
              itemBuilder: (ctx, index) {
                final pageNum = index + 1;
                return _QuranPage(
                  pageNumber: pageNum,
                  fontScale: _fontScale,
                  isNightMode: _isNightMode,
                  isDark: isDark,
                  currentSurah: _currentSurah,
                );
              },
            ),
          ),

          // Top controls
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            top: _showControls ? 0 : -120,
            left: 0,
            right: 0,
            child: _TopBar(
              surahName: _currentSurah.arabicName,
              currentPage: _currentPage,
              onBack: () => Navigator.pop(context),
              onFontIncrease: () => setState(() =>
                  _fontScale = (_fontScale + 0.2).clamp(0.8, 2.0)),
              onFontDecrease: () => setState(() =>
                  _fontScale = (_fontScale - 0.2).clamp(0.8, 2.0)),
              onNightMode: () => setState(() => _isNightMode = !_isNightMode),
              isNightMode: _isNightMode,
              isDark: isDark,
            ),
          ),

          // Bottom audio controls
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            bottom: _showControls ? 0 : -120,
            left: 0,
            right: 0,
            child: _BottomAudioBar(
              isPlaying: _isAudioPlaying,
              isLoading: _isAudioLoading,
              surahName: _currentSurah.arabicName,
              onPlayPause: _toggleAudio,
              onStop: () => _audioPlayer.stop(),
              isDark: isDark,
              currentPage: _currentPage,
              totalPages: AppConstants.totalPages,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuranPage extends StatelessWidget {
  final int pageNumber;
  final double fontScale;
  final bool isNightMode;
  final bool isDark;
  final SurahInfo currentSurah;

  const _QuranPage({
    required this.pageNumber,
    required this.fontScale,
    required this.isNightMode,
    required this.isDark,
    required this.currentSurah,
  });

  @override
  Widget build(BuildContext context) {
    // In production, load actual Quran page images from assets
    // Here showing a beautiful placeholder with Bismillah display
    return Container(
      color: isNightMode
          ? const Color(0xFF0D1505)
          : (isDark ? AppColors.darkBackground : const Color(0xFFF5F0E8)),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isNightMode
                ? const Color(0xFF111A0D)
                : (isDark ? AppColors.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.gold.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Page header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الجزء ${_getJuzForPage(pageNumber)}',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 12 * fontScale,
                      color: AppColors.gold,
                    ),
                  ),
                  Text(
                    currentSurah.arabicName,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 14 * fontScale,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '$pageNumber',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 12 * fontScale,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),

              Divider(
                color: AppColors.gold.withOpacity(0.3),
                height: 20,
              ),

              // Bismillah (if first page of surah)
              if (_isFirstPageOfSurah(pageNumber))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    style: TextStyle(
                      fontFamily: 'UthmanicHafs',
                      fontSize: 20 * fontScale,
                      color: AppColors.primary,
                      height: 2,
                    ),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                  ),
                ),

              // Quran text placeholder
              // In production, load from SQLite database
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        size: 60,
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'صفحة $pageNumber',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 24 * fontScale,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'يرجى تحميل بيانات القرآن\nعبر قاعدة بيانات SQLite',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 14 * fontScale,
                          color: isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isFirstPageOfSurah(int page) {
    return SurahList.surahs.any((s) => s.startPage == page);
  }

  int _getJuzForPage(int page) {
    // Approximate juz calculation from page number
    return ((page / 604) * 30).ceil().clamp(1, 30);
  }
}

class _TopBar extends StatelessWidget {
  final String surahName;
  final int currentPage;
  final VoidCallback onBack;
  final VoidCallback onFontIncrease;
  final VoidCallback onFontDecrease;
  final VoidCallback onNightMode;
  final bool isNightMode;
  final bool isDark;

  const _TopBar({
    required this.surahName,
    required this.currentPage,
    required this.onBack,
    required this.onFontIncrease,
    required this.onFontDecrease,
    required this.onNightMode,
    required this.isNightMode,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: (isDark ? AppColors.darkSurface : Colors.white)
            .withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: Icon(
                  Icons.arrow_back_ios_rounded,
                  color: isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      surahName,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.textDarkPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'صفحة $currentPage من 604',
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
              IconButton(
                onPressed: onFontDecrease,
                icon: const Icon(Icons.text_decrease_rounded),
                color: AppColors.primary,
              ),
              IconButton(
                onPressed: onFontIncrease,
                icon: const Icon(Icons.text_increase_rounded),
                color: AppColors.primary,
              ),
              IconButton(
                onPressed: onNightMode,
                icon: Icon(
                  isNightMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                  color: isNightMode ? AppColors.gold : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomAudioBar extends StatelessWidget {
  final bool isPlaying;
  final bool isLoading;
  final String surahName;
  final VoidCallback onPlayPause;
  final VoidCallback onStop;
  final bool isDark;
  final int currentPage;
  final int totalPages;

  const _BottomAudioBar({
    required this.isPlaying,
    required this.isLoading,
    required this.surahName,
    required this.onPlayPause,
    required this.onStop,
    required this.isDark,
    required this.currentPage,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: (isDark ? AppColors.darkSurface : AppColors.white)
            .withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Page progress bar
              SliderTheme(
                data: const SliderThemeData(
                  trackHeight: 3,
                  thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
                ),
                child: Slider(
                  value: currentPage.toDouble(),
                  min: 1,
                  max: totalPages.toDouble(),
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.primary.withOpacity(0.2),
                  onChanged: (_) {},
                ),
              ),

              // Audio controls
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          surahName,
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
                          'مشاري راشد العفاسي',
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

                  // Stop button
                  if (isPlaying)
                    IconButton(
                      onPressed: onStop,
                      icon: const Icon(Icons.stop_rounded),
                      color: AppColors.error,
                    ),

                  // Play/Pause
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : IconButton(
                            onPressed: onPlayPause,
                            icon: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppConstants {
  static const String alafasyBaseUrl =
      'https://server8.mp3quran.net/afs/';
  static const int totalPages = 604;
}
