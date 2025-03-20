import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:FlutterProject/models/account.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:flutter/material.dart';

import '../models/profile.dart';
import '../models/user.dart';

class ProfileChangeNotifier extends ChangeNotifier {
  Profile get _profile => Global.profile;

  @override
  void notifyListeners() {
    Global.saveProfile(); //保存Profile变更
    super.notifyListeners(); //通知依赖的Widget更新
  }
}

class UserModel extends ProfileChangeNotifier {
  AppUser? get user => _profile.user;

  Account? get account => _profile.currentAccount;

  Network? get network => _profile.currentNetwork;

  String? get phoneToken => _profile.phoneToken;

  // APP是否登录(如果有用户信息，则证明登录过)
  bool get isLogin => _profile.currentAccount != null;

  //用户信息发生变化，更新用户信息并通知依赖它的子孙Widgets更新
  set user(AppUser? user) {
    // _profile.lastLogin = _profile.user?.pname;
    _profile.user = user;
    if (user == null) {
      _profile.token = null;
    }
    notifyListeners();
  }

  set phoneToken(String? token) {
    _profile.phoneToken = token;
    notifyListeners();
  }

  set account(Account? account) {
    _profile.currentAccount = account;
    notifyListeners();
  }
  set network(Network? network) {
    _profile.currentNetwork = network;
    notifyListeners();
  }
}

class ThemeModel extends ProfileChangeNotifier {
  Map<int, Color> colorCodes = {
    50: Color.fromRGBO(147, 205, 72, .1),
    100: Color.fromRGBO(147, 205, 72, .2),
    200: Color.fromRGBO(147, 205, 72, .3),
    300: Color.fromRGBO(147, 205, 72, .4),
    400: Color.fromRGBO(147, 205, 72, .5),
    500: Color.fromRGBO(147, 205, 72, .6),
    600: Color.fromRGBO(147, 205, 72, .7),
    700: Color.fromRGBO(147, 205, 72, .8),
    800: Color.fromRGBO(147, 205, 72, .9),
    900: Color.fromRGBO(147, 205, 72, 1),
  };
  // // 获取当前主题，如果为设置主题，则默认使用蓝色主题
  // ColorSwatch get theme => Global.themes.firstWhere((e) => e.value == _profile.theme, orElse: () => new MaterialColor(0xFF010101, colorCodes));
  //
  // // 主题改变后，通知其依赖项，新主题会立即生效
  // set theme(ColorSwatch color) {
  //   if (color != theme) {
  //     _profile.theme = ColorStyle.themeColor.value;
  //     notifyListeners();
  //   }
  // }
}

class LocaleModel extends ProfileChangeNotifier {
  // 获取当前用户的APP语言配置Locale类，如果为null，则语言跟随系统语言
  Locale? getLocale() {
    if (_profile.locale == null || _profile.locale == "") return null;
    var t = _profile.locale!.split("-");
    return Locale(t[0], t[1]);
  }

  // 获取当前Locale的字符串表示
  String get locale => _profile.locale!;

  // 用户改变APP语言后，通知依赖项更新，新语言会立即生效
  set locale(String? locale) {
    if (locale != _profile.locale) {
      _profile.locale = locale;
      notifyListeners();
    }
  }
}

// 全局的路由监听者，可在需要的widget中添加，应该放到一个全局定义的文件中
final RouteObserver<ModalRoute> routeObserver = RouteObserver<ModalRoute>();