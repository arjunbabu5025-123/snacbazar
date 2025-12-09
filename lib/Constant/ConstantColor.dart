
import 'package:flutter/material.dart';





class CustomColor {
  static var primaryColor = MaterialColor(0xff008000, color);
  static var secondaryColor = Colors.green.shade800;
  static var backgroundBar = Colors.green.shade50;
  // static var backgroundBardBar = Colors.grey.shade200;
  static var topBars = Colors.green.shade100;
  static var hometopBars = Colors.green.shade800;
  static var boxColor = Color(0xffa89b9b);


  static var jobprimaryColor = MaterialColor(0xff008000, color);
  static var jobsecondaryColor = Colors.green;
  static var jobbackgroundBar = Colors.grey.shade200;
  static var jobforgroundBar = Colors.white;
  static var jobtopBars = Color(0xff183c91); // Dark green color
   // Dark green color


}


final List<List<Color>> gradientColors = [
  [Color(0xFFDAE2F8), Color(0xFFD6A4A4)],
  [Color(0xFFFFAFBD), Color(0xFFffc3a0)],
  [Color(0xFFFFEFBA), Color(0xFFFFFFFF)],

  [Color(0xFF4CA1AF), Color(0xFFc4e0e5)], // Blue → Light Blue
  [Color(0xFF83a4d4), Color(0xFFb6fbff)], // Blue → Light Blue
  [Color(0xFF076585), Color(0xFFffffff)], // Blue → Light Blue
  [Color(0xFF00416A), Color(0xFFe4e5e6)], // Blue → Light Blue
  [Color(0xFF2193b0), Color(0xFF6dd5ed)], // Blue → Light Blue
  [Color(0xFFcc2b5e), Color(0xFF753a88)], // Pink → Purple
  [Color(0xFFee9ca7), Color(0xFFffdde1)], // Soft Pink → Cream
  // Deep Purple
  [Color(0xFFde6161), Color(0xFF2657eb)], // Red → Blue
  [Color(0xFF11998e), Color(0xFF38ef7d)], // Green → Lime
  [Color(0xFFfc4a1a), Color(0xFFf7b733)], // Orange → Yellow
  [Color(0xFF56ccf2), Color(0xFF2f80ed)], // Sky Blue → Deep Blue
  [Color(0xFFee0979), Color(0xFFff6a00)], // Magenta → Orange
  [Color(0xFF7F00FF), Color(0xFFE100FF)], // Violet → Pink
  [Color(0xFF000428), Color(0xFF004e92)], // Midnight Blue
  [Color(0xFF1e3c72), Color(0xFF2a5298)], // Cool Blue
  [Color(0xFFf953c6), Color(0xFFb91d73)], // Pink → Deep Magenta
  [Color(0xFF43cea2), Color(0xFF185a9d)], // Aqua → Blue
];


Map<int, Color> color = {
  50: Color.fromRGBO(0, 128, 0, .1),
  100: Color.fromRGBO(0, 128, 0, .2),
  200: Color.fromRGBO(0, 128, 0, .3),
  300: Color.fromRGBO(0, 128, 0, .4),
  400: Color.fromRGBO(0, 128, 0, .5),
  500: Color.fromRGBO(0, 128, 0, .6),
  600: Color.fromRGBO(0, 128, 0, .7),
  700: Color.fromRGBO(0, 128, 0, .8),
  800: Color.fromRGBO(0, 128, 0, .9),
  900: Color.fromRGBO(0, 128, 0, 1),
};

// class CustomColor {
//   static var primaryColor = MaterialColor(0xff0000FF, color);
//   static var secondaryColor = Colors.white;
// }
//
// Map<int, Color> color = {
//   50: Color.fromRGBO(0, 0, 255, .1),
//   100: Color.fromRGBO(0, 0, 255,  .2),
//   200: Color.fromRGBO(0, 0, 255,  .3),
//   300: Color.fromRGBO(0, 0, 255,  .4),
//   400: Color.fromRGBO(0, 0, 255,  .5),
//   500: Color.fromRGBO(0, 0, 255,  .6),
//   600: Color.fromRGBO(0, 0, 255,  .7),
//   700: Color.fromRGBO(0, 0, 255,  .8),
//   800: Color.fromRGBO(0, 0, 255, .9),
//   900: Color.fromRGBO(0, 0, 255,  1),
// };

