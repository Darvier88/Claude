import 'package:flutter/material.dart';

MaterialColor hexToMaterialColor(String hexColor) {
  // Remove the '#' symbol if present
  hexColor = hexColor.replaceAll("#", "");

  // Parse the hex color to integers
  int hexInt = int.parse(hexColor, radix: 16);

  // Split the hexadecimal value into individual color components
  int r = (hexInt & 0xFF0000) >> 16;
  int g = (hexInt & 0x00FF00) >> 8;
  int b = hexInt & 0x0000FF;

  // Create MaterialColor with the specified color values
  return MaterialColor(
    0xFF000000 + (r << 16) + (g << 8) + b,
    <int, Color>{
      50: Color.fromRGBO(r, g, b, 0.1),
      100: Color.fromRGBO(r, g, b, 0.2),
      200: Color.fromRGBO(r, g, b, 0.3),
      300: Color.fromRGBO(r, g, b, 0.4),
      400: Color.fromRGBO(r, g, b, 0.5),
      500: Color.fromRGBO(r, g, b, 0.6),
      600: Color.fromRGBO(r, g, b, 0.7),
      700: Color.fromRGBO(r, g, b, 0.8),
      800: Color.fromRGBO(r, g, b, 0.9),
      900: Color.fromRGBO(r, g, b, 1.0),
    },
  );
}
