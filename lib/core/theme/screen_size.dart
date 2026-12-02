import 'package:flutter/widgets.dart';

class ScreenSize {
  static double width(BuildContext context, double percentage) =>
      MediaQuery.sizeOf(context).width * percentage;

  static double height(BuildContext context, double percentage) =>
      MediaQuery.sizeOf(context).height * percentage;
}
