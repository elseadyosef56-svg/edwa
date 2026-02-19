import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:muslim_libya/core/constants/hive_constants.dart';

class KhatmaState {
  final int pagesRead;
  final int completedKhatmas;
  final int targetDays;
  final int daysReading;
  final DateTime? startDate;

  const KhatmaState({
    this.pagesRead = 0,
    this.completedKhatmas = 0,
    this.targetDays = 30,
    this.daysReading = 0,
    this.startDate,
  });

  KhatmaState copyWith({
    int? pagesRead,
    int? completedKhatmas,
    int? targetDays,
    int? daysReading,
    DateTime? startDate,
  }) {
    return KhatmaState(
      pagesRead: pagesRead ?? this.pagesRead,
      completedKhatmas: completedKhatmas ?? this.completedKhatmas,
      targetDays: targetDays ?? this.targetDays,
      daysReading: daysReading ?? this.daysReading,
      startDate: startDate ?? this.startDate,
    );
  }
}

class KhatmaNotifier extends StateNotifier<KhatmaState> {
  late Box _box;

  KhatmaNotifier() : super(const KhatmaState()) {
    _load();
  }

  void _load() {
    _box = Hive.box(HiveConstants.khatmaBox);
    final pagesRead =
        _box.get(HiveConstants.khatmaPagesRead, defaultValue: 0) as int;
    final completed =
        _box.get('khatma_completed', defaultValue: 0) as int;
    final targetDays =
        _box.get(HiveConstants.khatmaTarget, defaultValue: 30) as int;
    final daysReading =
        _box.get('khatma_days_reading', defaultValue: 0) as int;
    final startDateMs = _box.get('khatma_start_date_ms') as int?;

    state = KhatmaState(
      pagesRead: pagesRead,
      completedKhatmas: completed,
      targetDays: targetDays,
      daysReading: daysReading,
      startDate: startDateMs != null
          ? DateTime.fromMillisecondsSinceEpoch(startDateMs)
          : null,
    );
  }

  Future<void> updatePages(int pages) async {
    final clampedPages = pages.clamp(0, 604);

    // Check if khatma completed
    int completed = state.completedKhatmas;
    int finalPages = clampedPages;

    if (clampedPages >= 604 && state.pagesRead < 604) {
      completed++;
      finalPages = 604;
    }

    // Update days reading
    final now = DateTime.now();
    int days = state.daysReading;
    if (state.startDate != null) {
      days = now.difference(state.startDate!).inDays + 1;
    }

    state = state.copyWith(
      pagesRead: finalPages,
      completedKhatmas: completed,
      daysReading: days,
    );

    await _save();
  }

  Future<void> setTargetDays(int days) async {
    state = state.copyWith(targetDays: days);
    await _box.put(HiveConstants.khatmaTarget, days);
  }

  Future<void> reset() async {
    state = KhatmaState(
      completedKhatmas: state.completedKhatmas,
      startDate: DateTime.now(),
      targetDays: state.targetDays,
    );
    await _save();
  }

  Future<void> _save() async {
    await _box.put(HiveConstants.khatmaPagesRead, state.pagesRead);
    await _box.put('khatma_completed', state.completedKhatmas);
    await _box.put(HiveConstants.khatmaTarget, state.targetDays);
    await _box.put('khatma_days_reading', state.daysReading);
    if (state.startDate != null) {
      await _box.put(
          'khatma_start_date_ms', state.startDate!.millisecondsSinceEpoch);
    }
  }
}

final khatmaProvider = StateNotifierProvider<KhatmaNotifier, KhatmaState>(
  (ref) => KhatmaNotifier(),
);
