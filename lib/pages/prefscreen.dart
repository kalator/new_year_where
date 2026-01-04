import 'package:flutter/material.dart';
import 'package:new_year_where/utills/colors.dart';
import 'package:intl/intl.dart';
import 'package:new_year_where/utills/strings.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pref/pref.dart';
import 'package:new_year_where/settings/prefs.dart';
import 'package:new_year_where/utills/notif.dart';
import 'package:timezone/timezone.dart';

class Prefscreen extends StatefulWidget {
  final Map<int, List<Location>> locMap; // sorted by offsets (in minutes)

  const Prefscreen({super.key, required this.locMap});

  @override
  State<Prefscreen> createState() => _PrefscreenState();
}

class _PrefscreenState extends State<Prefscreen> {
  @override
  Widget build(BuildContext context) {
    return PrefService(
        service: prefs.getService(),
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.appBarColor,
            elevation: 0,
            iconTheme: IconThemeData(
              color: AppColors.backIconColor, //change your color here
            ),
            title: Text(
              Titles.settingsScreen,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
          ),
          body: PrefPage(
            children: [
              PrefTitle(title: Text(Texts.generalSettings)),
              PrefSwitch(
                pref: prefs.muteFlag,
                title: Text(Texts.settingsMute),
              ),
              PrefSwitch(
                pref: prefs.trackAnother,
                title: Text(Texts.settingsAllowOtherTime),
              ),
              PrefHider(
                pref: prefs.trackAnother,
                children: [
                  PrefDatePicker(
                    prefKey: prefs.dateTimeAnother,
                    title: Text(Texts.settingsDatePick),
                  ),
                ],
              ),
              PrefTitle(title: Text(Texts.notifSettings)),
              PrefSwitch(
                  pref: prefs.notifFlag,
                  title: Text(Texts.settingsNotif),
                  onChange: (bool value) async {
                    if (value) {
                      bool isPermissionGranted =
                          await NotifService.checkNotificationPermission();

                      if (!isPermissionGranted) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(Texts.permissionsRequired),
                              duration: Duration(seconds: 3),
                              backgroundColor: Colors.purple[800],
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              action: SnackBarAction(
                                label: Texts.grantPermission,
                                textColor: Colors.grey[400],
                                onPressed: () async {
                                  // Open the app settings or request permission again
                                  await openAppSettings();
                                },
                              ),
                            ),
                          );
                        }
                      }

                      isPermissionGranted =
                          await NotifService.checkNotificationPermission();
                      final prefService = prefs.getService();
                      if (!isPermissionGranted) {
                        prefService.set(prefs.notifFlag, false);
                      } else {
                        prefService.set(prefs.notifFlag, true);
                      }
                    } else {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(Texts.notificationCancelled),
                            duration: Duration(seconds: 2),
                            backgroundColor: Colors.purple[800],
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      }
                    }
                  }),
              PrefHider(
                pref: prefs.notifFlag,
                children: [
                  PrefCheckbox(
                    title: Text(Texts.tenMins),
                    pref: prefs.notifTenMins,
                  ),
                  PrefCheckbox(
                    title: Text(Texts.fiveMins),
                    pref: prefs.notifFiveMins,
                  ),
                  PrefCheckbox(
                    title: Text(Texts.oneMin),
                    pref: prefs.notifOneMin,
                  ),
                  PrefCheckbox(
                    title: Text(Texts.thirtySec),
                    pref: prefs.notifThirtySecs,
                  ),
                  PrefCheckbox(
                    title: Text(Texts.atMidnight),
                    pref: prefs.notifAtMidnight,
                  ),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.purple[800],
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                                vertical: 15, horizontal: 30),
                            textStyle: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                            // Optional: Use overlay for visual feedback
                            splashFactory: InkRipple.splashFactory,
                          ),
                          onPressed: () async {
                            await NotifService.cancelAllNotifications();
                            NotifHelper notifHelper =
                                NotifHelper(locMap: widget.locMap);
                            notifHelper.setNotifications();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(Texts.notifactionsSet),
                                  duration: Duration(seconds: 2),
                                  backgroundColor: Colors.purple[800],
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            }
                          },
                          child: Text(Texts.setNotifications),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor:
                                Colors.purple[800], // Set text color to purple
                            padding: EdgeInsets.symmetric(
                                vertical: 15, horizontal: 30),
                            textStyle: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                            side: BorderSide(
                                color: Colors.purple[800]!,
                                width: 2), // Border color
                            splashFactory: InkRipple.splashFactory,
                            backgroundColor: Colors
                                .transparent, // Ensure no background color
                          ),
                          onPressed: () async {
                            await NotifService.cancelAllNotifications();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(Texts.notificationCancelled),
                                  duration: Duration(seconds: 2),
                                  backgroundColor: Colors.purple[800],
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            }
                          },
                          child: Text(Texts.removeNotifications),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            ],
          ),
        ));
  }
}

/// A custom widget to handle date picking and save the selected date.
class PrefDatePicker extends StatefulWidget {
  final String prefKey;
  final Widget title;

  const PrefDatePicker({
    required this.prefKey,
    required this.title,
    super.key,
  });

  @override
  State<PrefDatePicker> createState() => _PrefCustomWidgetState();
}

class _PrefCustomWidgetState extends State<PrefDatePicker> {
  late DateTime? _selectedDate;
  late PrefServiceShared prefService;

  @override
  void initState() {
    super.initState();
    prefService = prefs.getService();
    final savedDate = prefService.get(widget.prefKey) as String?;
    _selectedDate = savedDate != null ? DateTime.parse(savedDate) : null;
  }

  void _pickDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
      prefService.set(widget.prefKey, pickedDate.toIso8601String());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: widget.title,
      subtitle: Text(
        _selectedDate != null
            ? "${Texts.settingsDatePicked}: ${DateFormat('dd.MM.yyyy').format(_selectedDate!)}"
            : "-",
      ),
      trailing: IconButton(
        icon: const Icon(Icons.calendar_today),
        onPressed: () => _pickDate(context),
      ),
    );
  }
}
