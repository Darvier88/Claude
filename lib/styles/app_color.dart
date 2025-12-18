import 'package:flutter/material.dart';
import 'package:token_app/helpers/style_helper.dart';

class AppColor {
  static String deepBlue = "#0051D2";
  static String lightBlue = "#00E4F4";
  static String lightGreen = "#C4FF35";

  static MaterialColor adminColor() {
    return hexToMaterialColor(AppColor.deepBlue);
  }

  static MaterialColor salesColor() {
    return hexToMaterialColor(AppColor.lightBlue);
  }

  static MaterialColor secondaryColor() {
    return hexToMaterialColor(AppColor.lightGreen);
  }
}
