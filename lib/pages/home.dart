import 'dart:async';
import 'package:flutter/material.dart';
import 'package:new_year_where/pages/tzdetails.dart';
import 'package:new_year_where/utills/colors.dart';
import 'package:new_year_where/utills/strings.dart';
import 'package:new_year_where/utills/helpers.dart';
import 'package:new_year_where/utills/timehelper.dart';
import 'package:timezone/timezone.dart';
import 'package:flutter/services.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:new_year_where/utills/sounder.dart';
import 'package:new_year_where/settings/prefs.dart';

class Home extends StatefulWidget {
  final Map<int, List<Location>> locMap; // sorted by offsets (in minutes)
  final Sounder sounder;
  const Home({super.key, required this.locMap, required this.sounder});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String timeStr = "";
  String dateStr = "";
  String currentZone = "";
  List<Location>? closestLoc = List.empty();
  int offsetInMinutes = 0;
  DateTime now = DateTime.now().toUtc();
  late Timehelper timehelper;

  // Count down animation variables
  double _cFontSize = 150;
  bool _cAnimate = false; // animate number shrinking
  bool _cShow = false; // show countdown
  String _cValStr = Texts.happyNewYear;

  bool isMuted = false;

  @override
  void dispose() {
    widget.sounder.dispose(); // Dispose of Sounder when app exits
    super.dispose();
  }

  @override
  void initState() {
    timehelper = Timehelper(locMap: widget.locMap);
    widget.sounder.setup();
    offsetInMinutes = timehelper.offsetClosestMidnight();
    now = timehelper.nowClosestZone();
    timeStr = formatTime(now);
    dateStr = formatDate(now);
    currentZone = timehelper.getLoc(offsetInMinutes);

    int diff = 100, lastDif = 100;

    Timer.periodic(Duration(seconds: 1), (Timer t) {
      setState(() {
        offsetInMinutes = timehelper.offsetClosestMidnight();
        now = timehelper.nowTruncatedMSClosestZone();
        timeStr = formatTime(now);
        dateStr = formatDate(now);
        currentZone = timehelper.getLoc(offsetInMinutes);
        _cAnimate = false;
        diff = timehelper.secsToMidnightClosestZone();
        bool mute = prefs.getBool(prefs.muteFlag) ?? false;
        if (diff <= 30 && diff > 0) {
          _cShow = true;
          _cFontSize = 150;
          _cValStr = diff.toString();
          if (diff <= 10) {
            if (!mute) {
              widget.sounder.playSound('sounds/better/$diff.mp3');
            }
          }
        } else {
          _cShow = false;
          if (lastDif == 1) {
            if (!mute) {
              widget.sounder.playSound('sounds/better/happy.mp3');
            }
            _cFontSize = 50;
            _cShow = false;
            _cValStr = "";
          }
        }
        lastDif = diff;
      });

      Future.delayed(Duration(milliseconds: 10), () {
        if (_cShow) {
          setState(() {
            _cAnimate = true;
            _cFontSize = 20;
          });
        }
      });
    });

    super.initState();
  }

  void _toggleMute() async {
    setState(() {
      isMuted = !isMuted;
      prefs.getService().set(prefs.muteFlag, isMuted);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Set transparent status bar
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // Transparent status bar
        statusBarIconBrightness: Brightness.light, // Light icons for visibility
      ),
    );

    setState(() {
      isMuted = prefs.getBool(prefs.muteFlag) ?? false;
    });

    return Scaffold(
      //     extendBodyBehindAppBar: true, // Extend content behind status bar
      appBar: AppBar(
        backgroundColor: AppColors.appBarColor,
        elevation: 0,
        title: Text(Titles.appName,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: AppColors.textColor,
            )),
        actions: <Widget>[
          IconButton(
            onPressed: _toggleMute,
            icon: Icon(
              isMuted ? Icons.volume_off : Icons.volume_up,
              color: AppColors.iconColor,
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/prefs'),
            icon: Icon(
              Icons.settings,
              color: AppColors.iconColor,
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg.jpg'),
            fit: BoxFit.fill,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            // Dynamic padding for status bar
            top: 30,
            bottom: MediaQuery.of(context).padding.bottom + 20,
            left: MediaQuery.of(context).padding.left + 20,
            right: MediaQuery.of(context).padding.right + 20,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.start, // Align items to start (top)
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom + 20,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => Tzdetails(
                                          offset: offsetInMinutes,
                                          locations: timehelper
                                              .getLoc(offsetInMinutes),
                                        ))),
                            style: ButtonStyle(
                                shadowColor: WidgetStatePropertyAll<Color>(
                                    Colors.transparent),
                                backgroundColor: WidgetStatePropertyAll<Color>(
                                    Colors.transparent)),
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.location_on_sharp,
                                    size: 60,
                                    color: AppColors.iconColor,
                                  ),
                                  AutoSizeText(
                                    Texts.timezoneButtonCurrent,
                                    style: TextStyle(
                                        color: AppColors.iconTextColor,
                                        letterSpacing: 2,
                                        fontWeight: FontWeight.bold),
                                    minFontSize: 15,
                                    textAlign: TextAlign.center,
                                  ),
                                ])),
                      ),
                      Expanded(
                        child: ElevatedButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/tzlist'),
                            style: ButtonStyle(
                                shadowColor: WidgetStatePropertyAll<Color>(
                                    Colors.transparent),
                                backgroundColor: WidgetStatePropertyAll<Color>(
                                    Colors.transparent)),
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.view_list,
                                    size: 60,
                                    color: AppColors.iconColor,
                                  ),
                                  AutoSizeText(
                                    Texts.timezoneButtonAll,
                                    style: TextStyle(
                                        color: AppColors.iconTextColor,
                                        letterSpacing: 2,
                                        fontWeight: FontWeight.bold),
                                    minFontSize: 15,
                                    textAlign: TextAlign.center,
                                  ),
                                ])),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.25,
                  child: Stack(
                    children: [
                      Align(
                        alignment:
                            Alignment.center, // Align text at the top center
                        child: RawScrollbar(
                          child: SingleChildScrollView(
                            child: AutoSizeText(
                              currentZone,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textColor,
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                              minFontSize: 28,
                            ),
                          ),
                        ),
                      ),
                      // Gradient overlay at the bottom to create fade effect
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 50, // Adjust height for the bottom fade area
                        child: IgnorePointer(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(
                                      0.5), // You can adjust this opacity
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 30.0),
                  child: AutoSizeText(
                    "$dateStr | ${offset2Str(offsetInMinutes)}",
                    style: TextStyle(
                        color: AppColors.textColor,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold),
                    minFontSize: 30,
                  ),
                ),
                AutoSizeText(
                  timeStr,
                  style: TextStyle(
                      color: AppColors.textColor,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold),
                  minFontSize: 85,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20.0),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.2,
                    child: _cShow
                        ? AnimatedContainer(
                            color: Colors.transparent,
                            duration: Duration.zero,
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                style: TextStyle(
                                    color: AppColors.textColor,
                                    letterSpacing: 2,
                                    fontWeight: FontWeight.bold,
                                    fontSize: _cFontSize),
                                duration: _cAnimate
                                    ? Duration(milliseconds: 1000)
                                    : Duration.zero,
                                child: Text(_cShow ? _cValStr : ""),
                              ),
                            ))
                        : Column(
                            children: <Widget>[
                              ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => Tzdetails(
                                                  offset: timehelper
                                                      .offsetBeforeThisOne(),
                                                  locations: timehelper.getLoc(
                                                      timehelper
                                                          .offsetBeforeThisOne()),
                                                )));
                                  },
                                  style: ButtonStyle(
                                      shadowColor:
                                          WidgetStatePropertyAll<Color>(
                                              Colors.transparent),
                                      backgroundColor:
                                          WidgetStatePropertyAll<Color>(
                                              Colors.transparent)),
                                  child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          Texts.happyNewYear,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              color: AppColors.textColor,
                                              letterSpacing: 2,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 45),
                                        ),
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 30,
                                          color: AppColors.iconColor,
                                        ),
                                        AutoSizeText(
                                          Texts.whereItWasButton,
                                          style: TextStyle(
                                              color: AppColors.iconTextColor,
                                              letterSpacing: 2,
                                              fontWeight: FontWeight.bold),
                                          minFontSize: 15,
                                        ),
                                      ])),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
