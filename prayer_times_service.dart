import 'dart:async';
import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:muslim_libya/core/constants/hive_constants.dart';

class PrayerTimesModel {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime imsak;
  final Coordinates coordinates;
  final DateTime date;

  const PrayerTimesModel({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.imsak,
    required this.coordinates,
    required this.date,
  });
}

class PrayerTimesService {
  static PrayerTimesService? _instance;
  static PrayerTimesService get instance => _instance ??= PrayerTimesService._();
  PrayerTimesService._();

  PrayerTimesModel? _cachedPrayerTimes;
  DateTime? _lastFetched;

  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Use Libya Tripoli as default
      return Position(
        latitude: AppConstants.libyaTripoli_lat,
        longitude: AppConstants.libyaTripoli_lng,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return _defaultLibyaPosition();
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return _defaultLibyaPosition();
    }

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      return _defaultLibyaPosition();
    }
  }

  Position _defaultLibyaPosition() {
    return Position(
      latitude: AppConstants.libyaTripoli_lat,
      longitude: AppConstants.libyaTripoli_lng,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }

  Future<PrayerTimesModel> getPrayerTimes({
    double? lat,
    double? lng,
    String method = 'egyptian',
  }) async {
    // Use cached if same day
    final now = DateTime.now();
    if (_cachedPrayerTimes != null && _lastFetched != null) {
      if (_lastFetched!.day == now.day &&
          _lastFetched!.month == now.month &&
          _lastFetched!.year == now.year) {
        return _cachedPrayerTimes!;
      }
    }

    Position? position;
    if (lat == null || lng == null) {
      position = await getCurrentLocation();
    }

    final coordinates = Coordinates(
      lat ?? position!.latitude,
      lng ?? position!.longitude,
    );

    final params = _getCalculationParameters(method);
    params.madhab = Madhab.hanafi;

    final dateComponents = DateComponents.from(now);
    final prayerTimes = PrayerTimes(
      coordinates,
      dateComponents,
      params,
    );

    // Imsak is 10 minutes before Fajr
    final imsakTime = prayerTimes.fajr.subtract(const Duration(minutes: 10));

    final model = PrayerTimesModel(
      fajr: prayerTimes.fajr,
      sunrise: prayerTimes.sunrise,
      dhuhr: prayerTimes.dhuhr,
      asr: prayerTimes.asr,
      maghrib: prayerTimes.maghrib,
      isha: prayerTimes.isha,
      imsak: imsakTime,
      coordinates: coordinates,
      date: now,
    );

    _cachedPrayerTimes = model;
    _lastFetched = now;
    return model;
  }

  CalculationParameters _getCalculationParameters(String method) {
    switch (method) {
      case 'egyptian':
        return CalculationMethod.egyptian.getParameters();
      case 'umm_al_qura':
        return CalculationMethod.umm_al_qura.getParameters();
      case 'karachi':
        return CalculationMethod.karachi.getParameters();
      case 'north_america':
        return CalculationMethod.north_america.getParameters();
      case 'muslim_world_league':
        return CalculationMethod.muslim_world_league.getParameters();
      default:
        return CalculationMethod.egyptian.getParameters();
    }
  }

  String getCurrentPrayerName(PrayerTimesModel times) {
    final now = DateTime.now();

    if (now.isAfter(times.isha)) return 'العشاء';
    if (now.isAfter(times.maghrib)) return 'المغرب';
    if (now.isAfter(times.asr)) return 'العصر';
    if (now.isAfter(times.dhuhr)) return 'الظهر';
    if (now.isAfter(times.sunrise)) return 'الشروق';
    if (now.isAfter(times.fajr)) return 'الفجر';
    return 'الفجر';
  }

  DateTime getNextPrayerTime(PrayerTimesModel times) {
    final now = DateTime.now();
    final prayers = [
      times.fajr,
      times.sunrise,
      times.dhuhr,
      times.asr,
      times.maghrib,
      times.isha,
    ];

    for (final prayer in prayers) {
      if (now.isBefore(prayer)) return prayer;
    }

    // Next Fajr (tomorrow)
    return times.fajr.add(const Duration(days: 1));
  }

  String getNextPrayerName(PrayerTimesModel times) {
    final now = DateTime.now();

    if (now.isBefore(times.fajr)) return 'الفجر';
    if (now.isBefore(times.sunrise)) return 'الشروق';
    if (now.isBefore(times.dhuhr)) return 'الظهر';
    if (now.isBefore(times.asr)) return 'العصر';
    if (now.isBefore(times.maghrib)) return 'المغرب';
    if (now.isBefore(times.isha)) return 'العشاء';
    return 'الفجر';
  }

  Duration getTimeUntilNextPrayer(PrayerTimesModel times) {
    final next = getNextPrayerTime(times);
    return next.difference(DateTime.now());
  }

  String formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour < 12 ? 'ص' : 'م';
    return '$hour:$minute $period';
  }

  bool isRamadan() {
    // Simple check based on Hijri calendar approximation
    // For production, use a proper Hijri calendar library
    final now = DateTime.now();
    // This is a placeholder - you'd use a proper Hijri conversion
    return false;
  }

  void clearCache() {
    _cachedPrayerTimes = null;
    _lastFetched = null;
  }
}

// Ignore missing import - constants are in the same project
class AppConstants {
  static const double libyaTripoli_lat = 32.9023;
  static const double libyaTripoli_lng = 13.1806;
}
