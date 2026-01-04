import 'package:intl/intl.dart';

String offset2Str(int offsetInMinutes) {
  int hours = offsetInMinutes ~/ 60;
  String minutes = (offsetInMinutes % 60).toString();
  if (offsetInMinutes % 60 < 10) {
    minutes = "0$minutes";
  }
  return "UTC ${offsetInMinutes >= 0 ? "+" : ""}$hours:$minutes";
}

String formatDate(DateTime dateTime) =>
    DateFormat('dd. MM. yyyy').format(dateTime);

String formatTime(DateTime dateTime) => DateFormat('HH:mm:ss').format(dateTime);
