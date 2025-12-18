import 'package:flutter/material.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/styles/text/teststyle.dart';

ThemeData salesTheme = ThemeData(
    primaryColor: AppColor.salesColor(),
    bottomNavigationBarTheme:
        BottomNavigationBarThemeData(selectedItemColor: AppColor.salesColor()),
    primarySwatch: AppColor.salesColor(),
    inputDecorationTheme: InputDecorationTheme(
        fillColor: AppColor.salesColor(),
        prefixIconColor: AppColor.salesColor(),
        prefixStyle: TextStyle(color: AppColor.salesColor())),
    hintColor: AppColor.salesColor(),
    textSelectionTheme: TextSelectionThemeData(
        selectionHandleColor: AppColor.salesColor(),
        cursorColor: AppColor.salesColor(),
        selectionColor: AppColor.salesColor()[100]),
    progressIndicatorTheme:
        ProgressIndicatorThemeData(color: AppColor.salesColor()),
    elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(backgroundColor: AppColor.salesColor())),
    appBarTheme: AppBarTheme(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColor.salesColor(),
        titleTextStyle: StyleConstants.largeTS));
