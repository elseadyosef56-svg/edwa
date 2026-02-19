import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:muslim_libya/services/prayer_times_service.dart';

final prayerTimesProvider = FutureProvider<PrayerTimesModel>((ref) async {
  return await PrayerTimesService.instance.getPrayerTimes();
});

final currentPrayerProvider = Provider<String>((ref) {
  final prayerAsync = ref.watch(prayerTimesProvider);
  return prayerAsync.when(
    data: (times) => PrayerTimesService.instance.getCurrentPrayerName(times),
    loading: () => '',
    error: (_, __) => '',
  );
});

final nextPrayerProvider = Provider<String>((ref) {
  final prayerAsync = ref.watch(prayerTimesProvider);
  return prayerAsync.when(
    data: (times) => PrayerTimesService.instance.getNextPrayerName(times),
    loading: () => '',
    error: (_, __) => '',
  );
});
