import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:muslim_libya/core/app.dart';
import 'package:muslim_libya/core/constants/hive_constants.dart';
import 'package:muslim_libya/services/notification_service.dart';
import 'package:muslim_libya/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // System UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive
  await Hive.initFlutter();
  await Hive.openBox(HiveConstants.settingsBox);
  await Hive.openBox(HiveConstants.tasbihBox);
  await Hive.openBox(HiveConstants.khatmaBox);
  await Hive.openBox(HiveConstants.bookmarksBox);
  await Hive.openBox(HiveConstants.lastReadBox);

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  // Initialize background audio
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.muslimlibya.audio',
    androidNotificationChannelName: 'Muslim Libya Audio',
    androidNotificationOngoing: true,
    androidShowNotificationBadge: true,
  );

  // Initialize notifications
  await NotificationService.instance.initialize();

  runApp(
    const ProviderScope(
      child: MuslimLibyaApp(),
    ),
  );
}
