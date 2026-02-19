import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:muslim_libya/core/constants/hive_constants.dart';

class LastReadState {
  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final int page;

  const LastReadState({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.page,
  });
}

class LastReadNotifier extends StateNotifier<LastReadState?> {
  late Box _box;

  LastReadNotifier() : super(null) {
    _load();
  }

  void _load() {
    _box = Hive.box(HiveConstants.lastReadBox);
    final surahNum = _box.get(HiveConstants.lastReadSurah);
    if (surahNum != null) {
      state = LastReadState(
        surahNumber: surahNum,
        surahName: _box.get('last_read_surah_name', defaultValue: 'الفاتحة'),
        ayahNumber: _box.get(HiveConstants.lastReadAyah, defaultValue: 1),
        page: _box.get(HiveConstants.lastReadPage, defaultValue: 1),
      );
    }
  }

  Future<void> save({
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required int page,
  }) async {
    state = LastReadState(
      surahNumber: surahNumber,
      surahName: surahName,
      ayahNumber: ayahNumber,
      page: page,
    );
    await _box.put(HiveConstants.lastReadSurah, surahNumber);
    await _box.put('last_read_surah_name', surahName);
    await _box.put(HiveConstants.lastReadAyah, ayahNumber);
    await _box.put(HiveConstants.lastReadPage, page);
  }
}

final lastReadProvider = StateNotifierProvider<LastReadNotifier, LastReadState?>(
  (ref) => LastReadNotifier(),
);

// Audio player state for Quran
class QuranAudioState {
  final bool isPlaying;
  final int currentSurah;
  final double position;
  final double duration;
  final bool isLoading;

  const QuranAudioState({
    this.isPlaying = false,
    this.currentSurah = 0,
    this.position = 0,
    this.duration = 0,
    this.isLoading = false,
  });

  QuranAudioState copyWith({
    bool? isPlaying,
    int? currentSurah,
    double? position,
    double? duration,
    bool? isLoading,
  }) {
    return QuranAudioState(
      isPlaying: isPlaying ?? this.isPlaying,
      currentSurah: currentSurah ?? this.currentSurah,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class QuranAudioNotifier extends StateNotifier<QuranAudioState> {
  QuranAudioNotifier() : super(const QuranAudioState());

  void setPlaying(bool playing) => state = state.copyWith(isPlaying: playing);
  void setSurah(int surah) => state = state.copyWith(currentSurah: surah);
  void setPosition(double pos) => state = state.copyWith(position: pos);
  void setDuration(double dur) => state = state.copyWith(duration: dur);
  void setLoading(bool loading) => state = state.copyWith(isLoading: loading);
}

final quranAudioProvider =
    StateNotifierProvider<QuranAudioNotifier, QuranAudioState>(
  (ref) => QuranAudioNotifier(),
);
