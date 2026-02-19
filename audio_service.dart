import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:muslim_libya/core/constants/hive_constants.dart';

class AudioService {
  static AudioService? _instance;
  static AudioService get instance => _instance ??= AudioService._();
  AudioService._();

  final AudioPlayer _player = AudioPlayer();
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 60),
  ));

  AudioPlayer get player => _player;

  Future<void> playSurah(int surahNumber, String surahName) async {
    try {
      final surahNum = surahNumber.toString().padLeft(3, '0');
      final url = '${AppConstants.alafasyBaseUrl}$surahNum.mp3';

      // Check for local file first
      final localPath = await _getLocalPath(surahNumber);
      AudioSource source;

      if (await File(localPath).exists()) {
        source = AudioSource.file(
          localPath,
          tag: MediaItem(
            id: 'surah_$surahNumber',
            title: surahName,
            artist: 'مشاري راشد العفاسي',
          ),
        );
      } else {
        source = AudioSource.uri(
          Uri.parse(url),
          tag: MediaItem(
            id: 'surah_$surahNumber',
            title: surahName,
            artist: 'مشاري راشد العفاسي',
          ),
        );
      }

      await _player.setAudioSource(source);
      await _player.play();
    } catch (e) {
      debugPrint('Audio error: $e');
    }
  }

  Future<void> playAdhan() async {
    try {
      await _player.setUrl(AppConstants.adhanAlafasyUrl);
      await _player.play();
    } catch (e) {
      debugPrint('Adhan audio error: $e');
    }
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> seekTo(Duration position) async {
    await _player.seek(position);
  }

  Future<String> downloadSurah(
    int surahNumber, {
    Function(double)? onProgress,
  }) async {
    final surahNum = surahNumber.toString().padLeft(3, '0');
    final url = '${AppConstants.alafasyBaseUrl}$surahNum.mp3';
    final localPath = await _getLocalPath(surahNumber);

    if (await File(localPath).exists()) {
      return localPath;
    }

    await _dio.download(
      url,
      localPath,
      onReceiveProgress: (received, total) {
        if (total != -1 && onProgress != null) {
          onProgress(received / total);
        }
      },
    );

    return localPath;
  }

  Future<String> _getLocalPath(int surahNumber) async {
    final dir = await getApplicationDocumentsDirectory();
    final audioDir = Directory('${dir.path}/quran_audio');
    await audioDir.create(recursive: true);
    final surahNum = surahNumber.toString().padLeft(3, '0');
    return '${audioDir.path}/surah_$surahNum.mp3';
  }

  Future<bool> isSurahDownloaded(int surahNumber) async {
    final path = await _getLocalPath(surahNumber);
    return File(path).exists();
  }

  Future<void> deleteSurah(int surahNumber) async {
    final path = await _getLocalPath(surahNumber);
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  void dispose() {
    _player.dispose();
  }
}

class AppConstants {
  static const String alafasyBaseUrl = 'https://server8.mp3quran.net/afs/';
  static const String adhanAlafasyUrl = 'https://server8.mp3quran.net/afs/adhan.mp3';
}
