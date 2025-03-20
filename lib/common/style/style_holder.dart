import 'package:flutter/material.dart';

class ColorHolder {

  static const _colors = {
    "text": [Color(0xFF0E0E0E), Color(0xFFFFFFFF)],
    "subText": [Color(0xFF8C8C8C), Color(0xFF8C8C8C)],
    "theme": [Color(0xFF0E0E0E), Color(0xFFFFFFFF)],
    "themeLight": [Color(0xFF484848), Color(0xFF484848)],
    "themeDark": [Color(0xFF0E0E0E), Color(0xFF0E0E0E)],
    "hint": [Color(0xFFB5B5B5), Color(0xFFB5B5B5)],
    "textWhite": [Color(0xFFFFFFFF), Color(0xFF000000)],
    "buttonWhite": [Color(0xFFFFFFFF), Color(0xFF000000)],
    "buttonWhiteOn": [Color(0xFFD0D0D0), Color(0xFF2F2F2F)],
    "buttonThemeOn": [Color(0xFFC96D05), Color(0xFFC96D05)],
    "shadow": [Color(0xFFE0E0E0), Color(0xFFC0C0C0)],
    "red": [Color(0xFFFF0000), Color(0xFFFF0000)],
    "line": [Color(0x80ebebeb), Color(0x80ebebeb)],
    "background": [Color(0xFFFFFFFF), Color(0xFF000000)],
    "card": [Color(0xFFF7F7F7), Color(0xFF181818)],
    "tab": [Color(0xFFFFFFFF), Color(0xFF000000)],
    "blue": [Color(0xff267aff), Color(0xff267aff)],
    "cyan": [Color(0xff00c3b7), Color(0xff00c3b7)],
    "buttonGray": [Color(0xffF7F7F7), Color(0xffF7F7F7)],
    "buttonGrayOn": [Color(0xffa6a6a6), Color(0xff606060)],
    "black": [Color(0xff000000), Color(0xff000000)],
    "icon": [Color(0xff000000), Color(0xff000000)],
    "editTextBackground": [Color(0xFFECECEC), Color(0xFFECECEC)],
    "tbRed": [Color(0xffEF4368), Color(0xffEF4368)],
  };

  static Color get text {
    return color("text");
  }
  static Color get tbRed {
    return color("tbRed");
  }

  static Color get subText {
    return color("subText");
  }

  static Color get hint {
    return color("hint");
  }

  static Color get theme {
    return color("theme");
  }

  static Color get themeLight {
    return color("themeLight");
  }

  static Color get themeDark {
    return color("themeDark");
  }


  static Color get textWhite {
    return color("textWhite");
  }

  static Color get buttonTheme {
    return color("theme");
  }

  static Color get buttonThemeOn {
    return color("buttonThemeOn");
  }


  static Color get buttonGray {
    return color("buttonGray");
  }

  static Color get buttonGrayOn {
    return color("buttonGrayOn");
  }

  static Color get buttonWhite {
    return color("buttonWhite");
  }

  static Color get buttonWhiteOn {
    return color("buttonWhiteOn");
  }

  static Color get shadow {
    return color("shadow");
  }

  static Color get red {
    return color("red");
  }

  static Color get line {
    return color("line");
  }

  static Color get background {
    return color("background");
  }

  static Color get card {
    return color("card");
  }

  static Color get tab {
    return color("tab");
  }

  static Color get blue {
    return color("blue");
  }

  static Color get cyan {
    return color("cyan");
  }

  static Color get black {
    return color("black");
  }

  static Color get icon {
    return color("icon");
  }

  static Color get editTextBackground {
    return color("editTextBackground");
  }

  static Color color(String key) {
    final colors = _colors[key];
    if (colors == null) {
      return Colors.black;
    }
    if (ThemeHolder.isDarkMode) {
      if (colors.length == 2) {
        return colors[1];
      } else {
        return colors[0];
      }
    } else {
      return colors[0];
    }
  }


}



class ThemeHolder {

  static bool isDarkMode = false;

  static ThemeData? theme;

  static void init(bool isDark) {
    isDarkMode = isDark;
    final brightness = isDarkMode ? Brightness.dark : Brightness.light;
    theme = ThemeData(brightness: brightness);
  }

}

extension GetAssets on String {
  String getAsset() {
    return ThemeHolder.isDarkMode ? 'images/$this' : 'images/$this';
  }
}