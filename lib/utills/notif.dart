import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:new_year_where/utills/helpers.dart';
import 'package:new_year_where/utills/strings.dart';
import 'package:new_year_where/utills/timehelper.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/timezone.dart';
import 'package:new_year_where/settings/prefs.dart';

class NotifService {
  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> onDidReceiveNotification(
      NotificationResponse notificationResponse) async {
    if (notificationResponse.payload != null) {
      int notificationId = int.parse(notificationResponse.payload!);
      // Cancel the notification using its ID
      await flutterLocalNotificationsPlugin.cancel(notificationId);
    }
  }

  // Initialize the notification plugin
  static Future<void> init() async {
    // Define the Android initialization settings
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings("@mipmap/ic_launcher");

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidInitializationSettings);

    // Initialize the plugin with the specified settings

    await flutterLocalNotificationsPlugin.initialize(initializationSettings,
        onDidReceiveNotificationResponse: onDidReceiveNotification,
        onDidReceiveBackgroundNotificationResponse: onDidReceiveNotification);

    // Request notification permission for Android
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<bool> checkNotificationPermission() async {
    final bool isPermissionGranted = await flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.areNotificationsEnabled() ??
        false;
    return isPermissionGranted;
  }

  static Future<void> requestNotificationPermission() async {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Show an instant notification
  static Future<void> showInstantNotification(String title, String body) async {
    // Define notification details
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: AndroidNotificationDetails("channel_id", "channel_name",
          importance: Importance.high,
          priority: Priority.high,
          fullScreenIntent: false),
    );
    await flutterLocalNotificationsPlugin.show(
        0, title, body, platformChannelSpecifics);
  }

  // Schedule notification
  static Future<void> scheduleNotification(
      int id, String title, String body, DateTime scheduledTime) async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      const NotificationDetails(
        iOS: DarwinNotificationDetails(),
        android: AndroidNotificationDetails(
            'reminder_channel', 'Reminder Channel',
            importance: Importance.high,
            priority: Priority.high,
            fullScreenIntent: false),
      ),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
      payload: id.toString(),
    );
  }

  // Cancel a specific notification by ID
  static Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  static Future<void> getPendingNotifications() async {
    // List<PendingNotificationRequest> pendingNotifications =
    //    await flutterLocalNotificationsPlugin.pendingNotificationRequests();

//    for (var notification in pendingNotifications) {
//      print('ID: ${notification.id}');
//      print('Title: ${notification.title}');
//      print('Body: ${notification.body}');
//      print('Payload: ${notification.payload}');
//      print('-------------------');
//    }
  }
}

class NotifHelper {
  final Map<int, List<Location>> locMap; // sorted by offsets (in minutes)

  const NotifHelper({required this.locMap});

  void setNotifications() {
    // get time now
    DateTime todayUtc = DateTime.now().toUtc();

    int year = Timehelper.yearPicked();
    int month = Timehelper.monthPicked();
    int day = Timehelper.dayPicked();

    DateTime pickedDate = DateTime(year, month, day);

    // check if date is not further than 3 days
    if (pickedDate.difference(todayUtc).inDays > 3) {
      return; // we will not set notifications when the picked date is 3 days from now
    }

    bool tenMins = prefs.getBool(prefs.notifTenMins) ?? false;
    bool fiveMins = prefs.getBool(prefs.notifFiveMins) ?? false;
    bool oneMin = prefs.getBool(prefs.notifOneMin) ?? false;
    bool thirtySecs = prefs.getBool(prefs.notifThirtySecs) ?? false;
    bool atMidnight = prefs.getBool(prefs.notifAtMidnight) ?? false;

    for (final entry in locMap.entries) {
      int offsetInMinutes = entry.key;
      int secsToMidnight =
          Timehelper.secsToDateMidnightZone(offsetInMinutes, pickedDate);

      // Convert pickedDate to midnight in the target timezone (add offset to UTC)
      DateTime pickedDateMidnightInZone =
          DateTime.utc(pickedDate.year, pickedDate.month, pickedDate.day).add(
              Duration(
                  minutes: offsetInMinutes)); // Midnight in the target timezone

      // Convert that time to your local timezone
      DateTime localMidnight = pickedDateMidnightInZone.toLocal();

      if (tenMins) {
        if (secsToMidnight > 10 * 60) {
          _createNotif(offsetInMinutes, 10 * 60, localMidnight);
        }
      }
      if (fiveMins) {
        if (secsToMidnight > 5 * 60) {
          _createNotif(offsetInMinutes, 5 * 60, localMidnight);
        }
      }
      if (oneMin) {
        if (secsToMidnight > 1 * 60) {
          _createNotif(offsetInMinutes, 1 * 60, localMidnight);
        }
      }
      if (thirtySecs) {
        if (secsToMidnight > 30) {
          _createNotif(offsetInMinutes, 30, localMidnight);
        }
      }
      if (atMidnight) {
        if (secsToMidnight > 0) {
          _createNotif(offsetInMinutes, 0, localMidnight);
        }
      }
    }
  }

  int getNotifId(int offsetInMinutes, int secPriorToMidnight) {
    int base = offsetInMinutes.abs();
    int ret = base * 10000 + secPriorToMidnight;
    return offsetInMinutes < 0 ? -ret : ret;
  }

  void _createNotif(
      int offsetInMinutes, int secPriorToMidnight, DateTime when) {
    NotifService.scheduleNotification(
        getNotifId(offsetInMinutes, secPriorToMidnight),
        Texts.notifTitle,
        _notifSubstr(offsetInMinutes, secPriorToMidnight),
        when.subtract(Duration(seconds: secPriorToMidnight)));
  }

  String _notifSubstr(int offsetInMinutes, int secPriorToMidnight) {
    String ret = "${offset2Str(offsetInMinutes)}: ${Texts.midnight}";

    if (secPriorToMidnight == 0) {
      ret += " ${Texts.isNotif} ${Texts.rightNow}!";
    } else {
      double minutes = secPriorToMidnight / 60;
      String timevalue = minutes.toInt().toString();

      String timeUnit;
      if (secPriorToMidnight == 30) {
        timevalue = "30";
        timeUnit = Texts.seconds; // Special case for 30 seconds
      } else if (minutes > 1) {
        timeUnit = Texts.minutes;
      } else {
        timeUnit = Texts.minute;
      }

      ret += " ${Texts.inNotif} $timevalue $timeUnit!";
    }

    return ret;
  }
}
