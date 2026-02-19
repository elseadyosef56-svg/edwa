import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:muslim_libya/core/constants/hive_constants.dart';

class ZikrItem {
  final String zikr;
  final int target;
  const ZikrItem({required this.zikr, required this.target});
}

class TasbihState {
  final int count;
  final int target;
  final int rounds;
  final String currentZikr;
  final int selectedZikrIndex;

  const TasbihState({
    this.count = 0,
    this.target = 33,
    this.rounds = 0,
    this.currentZikr = 'سبحان الله',
    this.selectedZikrIndex = 0,
  });

  TasbihState copyWith({
    int? count,
    int? target,
    int? rounds,
    String? currentZikr,
    int? selectedZikrIndex,
  }) {
    return TasbihState(
      count: count ?? this.count,
      target: target ?? this.target,
      rounds: rounds ?? this.rounds,
      currentZikr: currentZikr ?? this.currentZikr,
      selectedZikrIndex: selectedZikrIndex ?? this.selectedZikrIndex,
    );
  }
}

class TasbihNotifier extends StateNotifier<TasbihState> {
  static const zikrList = [
    ZikrItem(zikr: 'سبحان الله', target: 33),
    ZikrItem(zikr: 'الحمد لله', target: 33),
    ZikrItem(zikr: 'الله أكبر', target: 33),
    ZikrItem(zikr: 'لا إله إلا الله', target: 100),
    ZikrItem(zikr: 'أستغفر الله', target: 100),
    ZikrItem(zikr: 'لا حول ولا قوة إلا بالله', target: 100),
    ZikrItem(zikr: 'سبحان الله وبحمده سبحان الله العظيم', target: 100),
    ZikrItem(zikr: 'اللهم صل على محمد', target: 1000),
  ];

  late Box _box;

  TasbihNotifier() : super(const TasbihState()) {
    _loadFromHive();
  }

  void _loadFromHive() {
    _box = Hive.box(HiveConstants.tasbihBox);
    final count = _box.get(HiveConstants.tasbihCount, defaultValue: 0) as int;
    final target = _box.get(HiveConstants.tasbihTarget, defaultValue: 33) as int;
    final zikrIndex = _box.get('zikr_index', defaultValue: 0) as int;
    final rounds = _box.get('rounds', defaultValue: 0) as int;

    state = TasbihState(
      count: count,
      target: target,
      rounds: rounds,
      currentZikr: zikrList[zikrIndex.clamp(0, zikrList.length - 1)].zikr,
      selectedZikrIndex: zikrIndex.clamp(0, zikrList.length - 1),
    );
  }

  void increment() {
    int newCount = state.count + 1;
    int newRounds = state.rounds;

    if (newCount >= state.target) {
      newCount = 0;
      newRounds++;
    }

    state = state.copyWith(count: newCount, rounds: newRounds);
    _save();
  }

  void reset() {
    state = state.copyWith(count: 0, rounds: 0);
    _save();
  }

  void setTarget(int target) {
    state = state.copyWith(target: target, count: 0, rounds: 0);
    _save();
  }

  void selectZikr(int index) {
    final item = zikrList[index];
    state = TasbihState(
      count: 0,
      target: item.target,
      rounds: 0,
      currentZikr: item.zikr,
      selectedZikrIndex: index,
    );
    _save();
  }

  Future<void> _save() async {
    await _box.put(HiveConstants.tasbihCount, state.count);
    await _box.put(HiveConstants.tasbihTarget, state.target);
    await _box.put('zikr_index', state.selectedZikrIndex);
    await _box.put('rounds', state.rounds);
  }
}

final tasbihProvider = StateNotifierProvider<TasbihNotifier, TasbihState>(
  (ref) => TasbihNotifier(),
);
