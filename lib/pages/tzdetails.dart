import 'package:flutter/material.dart';
import 'package:new_year_where/utills/colors.dart';
import 'package:new_year_where/utills/helpers.dart';
import 'package:new_year_where/utills/strings.dart';

class Tzdetails extends StatefulWidget {
  final int offset;
  final String locations;
  const Tzdetails({super.key, required this.offset, required this.locations});

  @override
  State<Tzdetails> createState() => _TzdetailsState();
}

class _TzdetailsState extends State<Tzdetails> {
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
        child: Column(
          children: <Widget>[
            Text(
              offset2Str(widget.offset),
              style: TextStyle(
                color: AppColors.textColor,
              ),
            ),
            Text(
              widget.locations,
              style: TextStyle(
                color: AppColors.textColor,
              ),
            ),
            Image(image: AssetImage("assets/timezones.jpg"))
          ],
        ),
      ),
    );
  }
}
