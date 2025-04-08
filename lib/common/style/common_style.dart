import 'package:FlutterProject/common/style/style_holder.dart';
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


  static const Color primaryValue = Color(0xFF00477B);
  static const Color primaryLightValue = Color(0xFF42464b);
  static const Color primaryDarkValue = Color(0xFF121917);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color darkGray = Color(0xFF1F1F1F);
  static const Color red = Color(0xFFE62412);
  static const Color crimson = Color(0xFF9E0000);
  static const Color orange = Color(0xFFFFAD08);
  static const Color yellow = Color(0xFFFAD414);
  static const Color yellow_dark = Color(0xFFD4AB06);
  static const Color gray = Color(0xFFF3F3F3);
  static const Color green = Color(0xFF00B42A);
  static const Color cyan = Color(0xFF14C9C9);
  static const Color actionBlue = Color(0xff267aff);
  static const Color textBlue = Color(0xff004182);
  static const Color tbRed = Color(0xffEF4368);
  static const Color upBlue = Color(0xff0F62FE);
  static const Color purple = Color(0xffA55FEC);
  static const Color networkChoose = Color(0xffF0F0F0);
  static Color mainTextColor = ColorHolder.text;
  static Color subTextColor = ColorHolder.subText;
  static const Color cardColor = Color(0xFF2F2349);
  static const Color subLightTextColor = Color(0xffc4c4c4);
  static Color editTextBackgroundColor = ColorHolder.card;
  static Color pageBackgroundColor = ColorHolder.background;
  static Color cardBackgroundColor = ColorHolder.card;
  static Color shadowColor =  ColorHolder.shadow;
  static Color lineColor =  ColorHolder.line;
  static Color editBackgroundColor = ColorHolder.card;
  static Color hintTextColor = ColorHolder.hint;
  static const Color transparent = Color(0x0);


  static Color themeColor = ColorHolder.theme;
  static Color themeLightColor = ColorHolder.themeLight;
  static Color themeDarkColor = ColorHolder.themeDark;
  static Color submitButtonColor = ColorHolder.buttonTheme;
  static Color submitButtonDisableColor = ColorHolder.themeLight;
  static const List<Color> buttonBackgroundColors = [Color(0xffF4478C),Color(0xff8337F5)];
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



  static TextStyle titleText = TextStyle(
    color: ColorHolder.text,
    fontSize: 20,
    fontWeight: FontWeight.bold,
    fontFamily: Global.fontFamily,
  );

  static TextStyle hintText = TextStyle(
    color: ColorStyle.hintTextColor,
    fontFamily: Global.fontFamily
  );

  static TextStyle subText = TextStyle(
    color: ColorStyle.subTextColor,
    fontSize: 12,
    fontFamily: Global.fontFamily
  );

  static TextStyle subWhiteText = TextStyle(
    color: ColorStyle.white,
    fontSize: 12,
    fontFamily: Global.fontFamily
  );

  static TextStyle orangeText = TextStyle(
    color: ColorStyle.orange,
    fontWeight: FontWeight.bold,
  );

  static TextStyle boldText = TextStyle(
    color: ColorHolder.black,
    fontWeight: FontWeight.normal,
  );




}
