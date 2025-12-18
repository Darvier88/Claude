import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StyleConstants {
  static TextStyle largeTS =
      GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold);

  static TextStyle midBoldTS = GoogleFonts.montserrat(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static TextStyle midRegularTS =
      GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.normal);

  static TextStyle smallRegularTS =
      GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.normal);

  static TextStyle smallBoldTS =
      GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold);

  static TextStyle extraSmallBoldTS =
      GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.bold);

  static TextStyle extraXsRegularTS =
      TextStyle(fontSize: 14, fontWeight: FontWeight.normal);

  static TextStyle extraMidRegularTS =
      GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.normal);

  static TextStyle extraSmallRegularTS =
      GoogleFonts.lato(fontSize: 10, fontWeight: FontWeight.normal);

  static TextStyle superNumberTS =
      GoogleFonts.montserrat(fontSize: 60, fontWeight: FontWeight.bold);

  static TextStyle mediumSuperNumberTS =
      GoogleFonts.montserrat(fontSize: 40, fontWeight: FontWeight.bold);

  static TextStyle semiSuperNumberTS =
      GoogleFonts.montserrat(fontSize: 30, fontWeight: FontWeight.bold);

  static TextStyle midBoldBlackTS =
      GoogleFonts.lato(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black);

  static TextStyle semiSuperNumberBlackTS = GoogleFonts.montserrat(
      fontSize: 30, fontWeight: FontWeight.bold, color: Colors.black);

  static TextStyle extraSmallBoldBlackTS =
      GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black);

  static double screenPadding = 20;
}
