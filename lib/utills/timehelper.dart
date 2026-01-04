import 'package:new_year_where/settings/prefs.dart';
import 'package:timezone/timezone.dart';

class Timehelper {
  final Map<int, List<Location>> locMap; // sorted by offsets (in minutes)

  const Timehelper({required this.locMap});

  // current time in time zone which is closest to midnight (before midnight, not after)
  DateTime nowClosestZone() {
    final offsetInMinutes = offsetClosestMidnight();
    return DateTime.now().toUtc().add(Duration(minutes: offsetInMinutes));
  }

  // current time in time zone
  static DateTime nowZone(int offsetInMinutes) {
    return DateTime.now().toUtc().add(Duration(minutes: offsetInMinutes));
  }

  // current time in time zone which is closest to midnight (before midnight, not after) with truncated milliseconds
  DateTime nowTruncatedMSClosestZone() {
    DateTime now = nowClosestZone();
    now = DateTime.utc(
        now.year, now.month, now.day, now.hour, now.minute, now.second);
    return now;
  }

  static DateTime nowTruncatedMSZone(int offsetInMinutes) {
    DateTime now = nowZone(offsetInMinutes);
    now = DateTime.utc(
        now.year, now.month, now.day, now.hour, now.minute, now.second);
    return now;
  }

  // date of today's midnight
  DateTime todayMidnightClosestZone() {
    final now = nowTruncatedMSClosestZone();
    final todayMidnight = DateTime.utc(now.year, now.month, now.day + 1);
    return todayMidnight;
  }

  static DateTime todayMidnightZone(int offsetInMinutes) {
    final now = nowTruncatedMSZone(offsetInMinutes);
    final todayMidnight = DateTime.utc(now.year, now.month, now.day + 1);
    return todayMidnight;
  }

  // seconds to midnight in timezone closest to midnight
  int secsToMidnightClosestZone() {
    final now = nowTruncatedMSClosestZone();
    final todayMidnight = DateTime.utc(now.year, now.month, now.day + 1);
    return todayMidnight.difference(now).inSeconds;
  }

  static int secsToClosestMidnightZone(int offsetInMinutes) {
    final now = nowTruncatedMSZone(offsetInMinutes);
    final todayMidnight = DateTime.utc(now.year, now.month, now.day + 1);
    return todayMidnight.difference(now).inSeconds;
  }

  static int secsToDateMidnightZone(int offsetInMinutes, DateTime date) {
    final now = nowTruncatedMSZone(offsetInMinutes);
    final dateMidnight = DateTime.utc(date.year, date.month, date.day);
    return dateMidnight.difference(now).inSeconds;
  }

  // offset in minutes in timezone which is closest to midnight
  int offsetClosestMidnight([int month = 1, int day = 1]) {
    DateTime utcTime = DateTime.now().toUtc();

    int year;
    if (isDatePicked()) {
      year = yearPicked();
      month = monthPicked();
      day = dayPicked();
    } else {
      year = utcTime.year;
    }

    DateTime dateFirstThisYear = DateTime.utc(year, month, day);
    DateTime dateFirstNextYear = DateTime.utc(year + 1, month, day);

    DateTime closestDate = utcTime.difference(dateFirstThisYear).inDays.abs() <=
            utcTime.difference(dateFirstNextYear).inDays.abs()
        ? dateFirstThisYear
        : dateFirstNextYear;

    int minDif = closestDate.difference(utcTime).inMinutes;
    // Find the closest lower offset
    int lowerOffset = locMap.keys.last;
    for (var offset in locMap.keys) {
      if (offset <= minDif) {
        lowerOffset = offset;
      } else {
        break;
      }
    }
    return lowerOffset;
  }

  // offset of time zone that had last midnight (the midnight already passed)
  int offsetBeforeThisOne() {
    List<int> keys = locMap.keys.toList();

    // Find the index of the current key
    int currentIndex = keys.indexOf(offsetClosestMidnight());

    if (currentIndex == -1) {
      // If the key doesn't exist in the map
      return 0;
    }

    // Calculate the previous index, wrapping around if necessary
    int previousIndex = (currentIndex + 1 + keys.length) % keys.length;

    // Return the previous key
    return keys[previousIndex];
  }

  String getLoc(int offset) {
    return locMap[offset]!.join(", ");
    //return widget.locMap.values.join(", ");
  }

  static bool isDatePicked() {
    bool? isPicked = prefs.getBool(prefs.trackAnother);
    return isPicked ?? false;
  }

  static int yearPicked() {
    if (isDatePicked()) {
      final dateString = prefs.getString(prefs.dateTimeAnother);
      if (dateString != null) {
        return DateTime.parse(dateString).year;
      }
    }

    DateTime utcTime = DateTime.now().toUtc();

    int year = utcTime.year;

    DateTime dateFirstThisYear = DateTime.utc(year, 1, 1);
    DateTime dateFirstNextYear = DateTime.utc(year + 1, 1, 1);

    DateTime closestDate = utcTime.difference(dateFirstThisYear).inDays.abs() <=
            utcTime.difference(dateFirstNextYear).inDays.abs()
        ? dateFirstThisYear
        : dateFirstNextYear;

    return closestDate.year;
  }

  static int monthPicked() {
    if (isDatePicked()) {
      final dateString = prefs.getString(prefs.dateTimeAnother);
      if (dateString != null) {
        return DateTime.parse(dateString).month;
      }
    }
    return 1;
  }

  static int dayPicked() {
    if (isDatePicked()) {
      final dateString = prefs.getString(prefs.dateTimeAnother);
      if (dateString != null) {
        return DateTime.parse(dateString).day;
      }
    }
    return 1;
  }
}
