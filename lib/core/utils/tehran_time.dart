import 'package:shamsi_date/shamsi_date.dart';

import '../../data/models/app_settings.dart';

const Duration tehranOffset = Duration(hours: 3, minutes: 30);

DateTime tehranWallClock(DateTime instant) {
  final shifted = instant.toUtc().add(tehranOffset);
  return DateTime(
    shifted.year,
    shifted.month,
    shifted.day,
    shifted.hour,
    shifted.minute,
    shifted.second,
  );
}

bool useJalaliCalendar(AppSettings settings) {
  return switch (settings.calendar) {
    CalendarPreference.jalali => true,
    CalendarPreference.gregorian => false,
    CalendarPreference.automatic => settings.language == AppLanguage.fa,
  };
}

String formatListTime(
  DateTime? instant, {
  required bool jalali,
  required String todayLabel,
  required String yesterdayLabel,
}) {
  if (instant == null) return '';
  final wall = tehranWallClock(instant);
  final now = tehranWallClock(DateTime.now());
  if (_sameDay(wall, now)) return _clock(wall);
  final yesterday = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(const Duration(days: 1));
  if (_sameDay(wall, yesterday)) return yesterdayLabel;
  if (jalali) {
    final date = Jalali.fromDateTime(wall);
    final current = Jalali.fromDateTime(now);
    if (date.year == current.year) return '${date.month}/${date.day}';
    return '${date.year}/${date.month}/${date.day}';
  }
  if (wall.year == now.year) return '${wall.month}/${wall.day}';
  return '${wall.year}/${wall.month}/${wall.day}';
}

String formatMessageStamp(
  DateTime? instant, {
  required bool jalali,
  required String todayLabel,
  required String yesterdayLabel,
}) {
  if (instant == null) return '';
  final wall = tehranWallClock(instant);
  final now = tehranWallClock(DateTime.now());
  final clock = _clock(wall);
  if (_sameDay(wall, now)) return '$todayLabel $clock';
  final yesterday = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(const Duration(days: 1));
  if (_sameDay(wall, yesterday)) return '$yesterdayLabel $clock';
  if (jalali) {
    final date = Jalali.fromDateTime(wall);
    return '${date.year}/${_two(date.month)}/${_two(date.day)} $clock';
  }
  return '${wall.year}/${_two(wall.month)}/${_two(wall.day)} $clock';
}

bool _sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String _clock(DateTime value) {
  return '${_two(value.hour)}:${_two(value.minute)}';
}

String _two(int value) => value.toString().padLeft(2, '0');
