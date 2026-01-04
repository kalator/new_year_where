import 'package:pref/pref.dart';

late Prefs prefs;

class Prefs {
  late PrefServiceShared _prefs;

  final String muteFlag = "muteflag";

  // do we want notifications?
  final String notifFlag = "notifflag";
  final String notifTenMins = "notifTenMins"; // 10 minutes prior to midnight
  final String notifFiveMins = "notifFiveMins";
  final String notifOneMin = "notifOneMin";
  final String notifThirtySecs = "notifThirtySecs";
  final String notifAtMidnight = "notifAtMidnight";

  // what date and time to track?
  final String trackAnother = "trackanother"; // flag
  final String dateTimeAnother = "datetimeanother";

  Future<void> init() async {
    _prefs = await PrefServiceShared.init();
    await _prefs.setDefaultValues(<String, dynamic>{
      muteFlag: false,
      trackAnother: false,
      notifFlag: false,
      notifTenMins: true,
      notifFiveMins: true,
      notifOneMin: true,
      notifThirtySecs: true,
      notifAtMidnight: true,
    });
  }

  PrefServiceShared getService() => _prefs;

  bool? getBool(String pref) {
    return _prefs.get(pref) as bool?;
  }

  String? getString(String pref) {
    return _prefs.get(pref);
  }
}
