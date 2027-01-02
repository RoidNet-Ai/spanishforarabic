import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';


final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('override in main'),
);

/// Days since the epoch, in the phone's own calendar.
int dayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Review gaps in days for box 0..4. A right answer moves an item one box up,
/// a wrong answer sends it back to box 0.
const List<int> reviewGaps = [0, 1, 3, 7, 21];

class ProgressData {
  const ProgressData({
    this.onboarded = false,
    this.localeCode = 'ar',
    this.themeCode = 'system',
    this.firstPaywallShown = false,
    this.welcomeShown = false,
    this.boxes = const {},
    this.due = const {},
    this.daily = const {},
    this.lessonsRead = const {},
    this.rewards = const {},
  });

  final bool onboarded;

  /// 'ar' or 'en'. The app opens in Arabic for an Arabic-speaking learner and
  /// remembers the switch.
  final String localeCode;
  final String themeCode;
  final bool firstPaywallShown;
  final bool welcomeShown;

  /// Item key -> review box (0..4).
  final Map<String, int> boxes;

  /// Item key -> day number it is due.
  final Map<String, int> due;

  /// 'yyyy-mm-dd' -> answers that day.
  final Map<String, int> daily;

  final Set<String> lessonsRead;

  /// Section name -> rewarded unlocks taken.
  final Map<String, int> rewards;

  int rewardsFor(String section) => rewards[section] ?? 0;

  int get seen => boxes.length;

  int get mastered =>
      boxes.values.where((b) => b >= 3).length;

  int get daysStudied => daily.length;

  List<String> dueKeys(int day) => [
    for (final e in due.entries)
      if (e.value <= day && (boxes[e.key] ?? 0) > 0) e.key,
  ];

  ProgressData copyWith({
    bool? onboarded,
    String? localeCode,
    String? themeCode,
    bool? firstPaywallShown,
    bool? welcomeShown,
    Map<String, int>? boxes,
    Map<String, int>? due,
    Map<String, int>? daily,
    Set<String>? lessonsRead,
    Map<String, int>? rewards,
  }) => ProgressData(
    onboarded: onboarded ?? this.onboarded,
    localeCode: localeCode ?? this.localeCode,
    themeCode: themeCode ?? this.themeCode,
    firstPaywallShown: firstPaywallShown ?? this.firstPaywallShown,
    welcomeShown: welcomeShown ?? this.welcomeShown,
    boxes: boxes ?? this.boxes,
    due: due ?? this.due,
    daily: daily ?? this.daily,
    lessonsRead: lessonsRead ?? this.lessonsRead,
    rewards: rewards ?? this.rewards,
  );

  Map<String, dynamic> toJson() => {
    'onboarded': onboarded,
    'locale': localeCode,
    'theme': themeCode,
    'paywall': firstPaywallShown,
    'welcome': welcomeShown,
    'boxes': boxes,
    'due': due,
    'daily': daily,
    'lessons': lessonsRead.toList(),
    'rewards': rewards,
  };

  static ProgressData fromJson(Map<String, dynamic> j) => ProgressData(
    onboarded: j['onboarded'] as bool? ?? false,
    localeCode: j['locale'] as String? ?? 'ar',
    themeCode: j['theme'] as String? ?? 'system',
    firstPaywallShown: j['paywall'] as bool? ?? false,
    welcomeShown: j['welcome'] as bool? ?? false,
    boxes: _intMap(j['boxes']),
    due: _intMap(j['due']),
    daily: _intMap(j['daily']),
    lessonsRead: {
      for (final v in (j['lessons'] as List? ?? const [])) v as String,
    },
    rewards: _intMap(j['rewards']),
  );

  static Map<String, int> _intMap(Object? raw) {
    if (raw is! Map) return const {};
    final out = <String, int>{};
    raw.forEach((k, v) {
      if (v is int) out['$k'] = v;
    });
    return out;
  }
}

class ProgressNotifier extends Notifier<ProgressData> {
  static const _key = 'progress_v1';

  /// First run follows the phone: an Arabic phone opens in Arabic, anything
  /// else opens in English. The switch in Settings then wins.
  static String get deviceLocale {
    final code = PlatformDispatcher.instance.locale.languageCode;
    return code == 'ar' ? 'ar' : 'en';
  }

  @override
  ProgressData build() {
    final raw = ref.watch(prefsProvider).getString(_key);
    if (raw == null || raw.isEmpty) {
      return ProgressData(localeCode: deviceLocale);
    }
    try {
      return ProgressData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ProgressData();
    }
  }

  Future<void> _save(ProgressData data) async {
    state = data;
    await ref.read(prefsProvider).setString(_key, jsonEncode(data.toJson()));
  }

  Future<void> setLocale(String code) => _save(state.copyWith(localeCode: code));

  Future<void> setTheme(String code) => _save(state.copyWith(themeCode: code));

  Future<void> completeOnboarding() =>
      _save(state.copyWith(onboarded: true));

  Future<void> markFirstPaywall() =>
      _save(state.copyWith(firstPaywallShown: true));

  Future<void> markWelcome() => _save(state.copyWith(welcomeShown: true));

  Future<void> markLessonRead(String id) {
    final next = {...state.lessonsRead, id};
    return _save(state.copyWith(lessonsRead: next));
  }

  Future<void> addReward(String section) {
    final rewards = {...state.rewards};
    rewards[section] = (rewards[section] ?? 0) + 1;
    return _save(state.copyWith(rewards: rewards));
  }

  /// Records one answer for [key] ('w12', 'p3', 'q7') and returns the new box.
  Future<int> recordAnswer(String key, bool correct, {DateTime? now}) async {
    final day = dayNumber(now ?? DateTime.now());
    final previous = state.boxes[key] ?? -1;
    final box = correct ? min(4, (previous < 0 ? 0 : previous) + 1) : 0;
    final boxes = {...state.boxes, key: box};
    final due = {...state.due, key: day + reviewGaps[box]};
    final daily = {...state.daily};
    final k = dayKey(now ?? DateTime.now());
    daily[k] = (daily[k] ?? 0) + 1;
    await _save(state.copyWith(boxes: boxes, due: due, daily: daily));
    return box;
  }

  Future<void> reset() => _save(
    ProgressData(
      onboarded: state.onboarded,
      localeCode: state.localeCode,
      themeCode: state.themeCode,
    ),
  );
}

final progressProvider =
    NotifierProvider<ProgressNotifier, ProgressData>(ProgressNotifier.new);
