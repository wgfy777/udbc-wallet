import 'package:flutter/material.dart';

import '../global.dart';

///颜色
class ColorStyle {
  static const int primaryIntValue = 0xFF00477B;

  static const MaterialColor primarySwatch = const MaterialColor(
    primaryIntValue,
    const <int, Color>{
      50: const Color(primaryIntValue),
      100: const Color(primaryIntValue),
      200: const Color(primaryIntValue),
      300: const Color(primaryIntValue),
      400: const Color(primaryIntValue),
      500: const Color(primaryIntValue),
      600: const Color(primaryIntValue),
      700: const Color(primaryIntValue),
      800: const Color(primaryIntValue),
      900: const Color(primaryIntValue),
    },
  );

  static const Color text = Color(0xff1D2129);
  static const Color themeColor = Color(0xff1D2129);
  static const Color subTextColor = Color(0xff909090);
  static const Color titleColor = Color(0xff4E5969);
  static const Color line = Color(0xffE6E6E6);
  static const Color hintTextColor = Color(0xffB3B3B3);
  static const Color borderLine = Color(0xff86909C);
  static const List<Color> buttonBackgroundColors = [Color(0xff1D2129),Color(0xff1D2129)];
  static const List<Color> buttonBackgroundCancelColors = [Color(0xffF3F3F3),Color(0xffF3F3F3)];
  static const Color green = Color(0xff00B42A);
  static const Color red = Color(0xffF53F3F);
  static const Color cardBackground = Color(0xffF9F9F9);
  static const Color buttonWhiteOn = Color(0xFFD0D0D0);
  static const Color buttonThemeOn = Color(0xFFC96D05);
  static const Color blue = Color(0xff0569FF);
  static const Color yellow = Color(0xffF1B90C);

  static const Color primaryValue = Color(0xFF00477B);
  static const Color primaryLightValue = Color(0xFF42464b);
  static const Color primaryDarkValue = Color(0xFF121917);

  static const Color white = Color(0xFFFFFFFF);
  static const Color cardBackgroundColor = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color icon = Color(0xFF000000);
  static const Color darkGray = Color(0xFF1F1F1F);
  static const Color transparent = Colors.transparent;
  static const Color crimson = Color(0xFF9E0000);
  static const Color orange = Color(0xFFFFAD08);
  static const Color yellow_dark = Color(0xFFD4AB06);
  static const Color gray = Color(0xFFF3F3F3);
  static const Color cyan = Color(0xFF14C9C9);
  static const Color actionBlue = Color(0xff267aff);
  static const Color textBlue = Color(0xff004182);
  static const Color tbRed = Color(0xffEF4368);
  static const Color upBlue = Color(0xff0F62FE);
  static const Color purple = Color(0xffA55FEC);
  static const Color networkChoose = Color(0xffF0F0F0);
  static const List<Color> cardBackgroundColors = [Color(0xffEF4368),Color(0xffEF4368)];


  static const Color colorF5F5F5 = Color(0xFFF5F5F5);

  static const LinearGradient mainLinearGradient = LinearGradient(
    colors: [Color(0xff165DFF), Color(0xff165DFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blackLinearGradient = LinearGradient(
    colors: [Colors.black, Colors.black],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient transparentLinearGradient = LinearGradient(
    colors: [Colors.transparent, Colors.transparent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

}

///文本样式
class Constant {

  static const pagePadding = 15.0;

  static const lineHeight = 0.75;

  static const pageMargin = 20.0;

  static const itemMargin = 15.0;

  static const titleMarginTop = 0.0;

  static const titleMarginBottom = 30.0;

  static const buttonRadius = 15.0;

  static const buttonHeight = 50.0;

  static TextStyle orangeText = TextStyle(
    color: ColorStyle.orange,
    fontWeight: FontWeight.bold,
  );


}
