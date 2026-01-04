import 'dart:async';

import 'package:flutter/material.dart';
import 'package:new_year_where/pages/tzdetails.dart';
import 'package:new_year_where/utills/colors.dart';
import 'package:new_year_where/utills/helpers.dart';
import 'package:new_year_where/utills/strings.dart';
import 'package:timezone/timezone.dart';

class TimeZonesList extends StatefulWidget {
  final Map<int, List<Location>> locMap; // sorted by offsets (in minutes)
  const TimeZonesList({super.key, required this.locMap});

  @override
  State<TimeZonesList> createState() => _TimeZonesListState();
}

class _TimeZonesListState extends State<TimeZonesList> {
  late Timer _timer;

  @override
  void initState() {
    _startTimer();

    super.initState();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          iconTheme: IconThemeData(
            color: AppColors.backIconColor, //change your color here
          ),
          backgroundColor: AppColors.appBarColor,
          elevation: 0,
          title: Text(Titles.appName,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              )),
        ),
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/bg.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: ListView.builder(
            itemCount: widget.locMap.length,
            itemBuilder: (context, index) {
              return Card(
                color: Colors.transparent,
                child: ListTile(
                  tileColor: const Color.fromARGB(35, 255, 255, 255),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => Tzdetails(
                                  offset: widget.locMap.entries
                                      .elementAt(index)
                                      .key,
                                  locations: widget.locMap.entries
                                      .elementAt(index)
                                      .value
                                      .join(", "),
                                )));
                  },
                  title: Text(
                    widget.locMap.entries.elementAt(index).value.join(", "),
                    style: TextStyle(
                      color: AppColors.textColor,
                    ),
                  ),
                  leading: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        offset2Str(widget.locMap.entries.elementAt(index).key),
                        style: TextStyle(
                          color: AppColors.textColor,
                        ),
                      ),
                      Text(
                        formatTime(DateTime.now().toUtc().add(Duration(
                            minutes:
                                widget.locMap.entries.elementAt(index).key))),
                        style: TextStyle(
                          color: AppColors.textColor,
                        ),
                      ),
                      Text(
                        formatDate(DateTime.now().toUtc().add(Duration(
                            minutes:
                                widget.locMap.entries.elementAt(index).key))),
                        style: TextStyle(
                          color: AppColors.textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ));
  }
}
