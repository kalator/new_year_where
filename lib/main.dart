import 'package:flutter/material.dart';
import 'package:new_year_where/pages/home.dart';
import 'package:new_year_where/pages/prefscreen.dart';
import 'package:new_year_where/pages/timezoneslist.dart';
import 'package:new_year_where/settings/prefs.dart';
import 'package:new_year_where/utills/notif.dart';
import 'package:timezone/data/latest.dart';
import 'package:timezone/timezone.dart';
import 'package:new_year_where/utills/sounder.dart';

void main() async {
  // load preferences
  WidgetsFlutterBinding.ensureInitialized();
  await NotifService.init();
  prefs = Prefs();
  await prefs.init();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    // Print error to the console
    print(details);
  };

  // Initialize the time zone database before running the app
  initializeTimeZones();
  final List<Location> timeZones = timeZoneDatabase.locations.values.toList();
  final sounder = Sounder();

  // create timezones list
  // <offset[min], location names>

  Map<int, List<Location>> locMap = {};
  for (Location zone in timeZones) {
    final TZDateTime now = TZDateTime.now(zone);

    final int offsetMinutes = now.timeZoneOffset.inMinutes;
    locMap.putIfAbsent(offsetMinutes, () => []);
    locMap[offsetMinutes]!.add(zone);
  }
  final Map<int, List<Location>> sortedLocMap = Map.fromEntries(
    locMap.entries.toList()..sort((e1, e2) => e1.key.compareTo(e2.key)),
  );

  // Run the app
  runApp(MaterialApp(
    initialRoute: "/",
    routes: {
      '/': (context) => Home(locMap: sortedLocMap, sounder: sounder),
      '/prefs': (context) => Prefscreen(locMap: sortedLocMap),
      '/tzlist': (context) => TimeZonesList(locMap: sortedLocMap),
    },
  ));
}
