import 'package:flutter/material.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/styles/text/teststyle.dart';

ThemeData adminTheme = ThemeData(
    primaryColor: AppColor.adminColor(),
    primarySwatch: AppColor.adminColor(),
    inputDecorationTheme: InputDecorationTheme(
        fillColor: AppColor.adminColor(),
        prefixIconColor: AppColor.adminColor(),
        prefixStyle: TextStyle(color: AppColor.adminColor())),
    textSelectionTheme: TextSelectionThemeData(
        selectionHandleColor: AppColor.adminColor(),
        cursorColor: AppColor.adminColor(),
        selectionColor: AppColor.adminColor()[100]),
    progressIndicatorTheme:
        ProgressIndicatorThemeData(color: AppColor.adminColor()),
    elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(backgroundColor: AppColor.adminColor())),
    appBarTheme: AppBarTheme(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColor.adminColor(),
        titleTextStyle: StyleConstants.largeTS));
