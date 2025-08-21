
import 'dart:io';

import 'package:ezwalletflutter/pages/assetsRecord.dart';
import 'package:ezwalletflutter/pages/deposit.dart';
import 'package:ezwalletflutter/pages/depositRecord.dart';
import 'package:ezwalletflutter/pages/depositRecordDetails.dart';
import 'package:ezwalletflutter/pages/depositSelectCoin.dart';
import 'package:ezwalletflutter/pages/depositSelectNetwork.dart';
import 'package:ezwalletflutter/pages/exchange.dart';
import 'package:ezwalletflutter/pages/exchangeRecord.dart';
import 'package:ezwalletflutter/pages/home.dart';
import 'package:ezwalletflutter/pages/login.dart';
import 'package:ezwalletflutter/pages/register.dart';
import 'package:ezwalletflutter/pages/scan.dart';
import 'package:ezwalletflutter/pages/withCoin.dart';
import 'package:ezwalletflutter/pages/withRecord.dart';
import 'package:ezwalletflutter/pages/withRecordDetails.dart';
import 'package:ezwalletflutter/pages/withSelectCoin.dart';
import 'package:ezwalletflutter/states/profile_change_notifier.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'common/global.dart';
import 'common/style/common_style.dart';
import 'i10n/localization_intl.dart';


final GlobalKey<NavigatorState> navigatorKey = new GlobalKey<NavigatorState>();

class App extends StatelessWidget {

  final Map<String, WidgetBuilder> _routes = <String, WidgetBuilder>{
    "login": (context) => LoginScreen(),
    "register": (context) => RegisterScreen(),
    "home": (context) => HomeScreen(),
    "scan": (context) => ScanCode(onScanCompleted: (String result) {  },),
    "deposit": (context,{arguments}) => DepositScreen(arguments: arguments),
    "deposit_select_network": (context,{arguments}) => DepositSelectNetworkScreen(arguments: arguments),
    "deposit_select_coin": (context) => DepositSelectCoinScreen(),
    "with_coin": (context,{arguments}) => WithCoinScreen(arguments: arguments),
    "with_select_coin": (context) => WithSelectCoinScreen(),
    "exchange": (context) => ExchangeScreen(),
    "assets_record": (context) => AssetsRecordScreen(),
    "deposit_record": (context,{arguments}) => DepositRecordScreen(arguments: arguments),
    "with_record": (context,{arguments}) => WithRecordScreen(arguments: arguments),
    "with_record_details": (context,{arguments}) => WithRecordDetailsScreen(arguments: arguments),
    "deposit_record_details": (context,{arguments}) => DepositRecordDetailsScreen(arguments: arguments),
    "exchange_record": (context,{arguments}) => ExchangerecordScreen(arguments: arguments),
  };

  @override
  Widget build(BuildContext context) {

    return MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider.value(value: ThemeModel()),
        ChangeNotifierProvider.value(value: UserModel()),
        ChangeNotifierProvider.value(value: LocaleModel()),
      ],
      child: Consumer3<ThemeModel, LocaleModel, UserModel>(
        builder: (BuildContext context, themeModel, localeModel, userModel, Widget? child) {
          return ScreenUtilInit(
            designSize: Size(350, 667),
            builder: (c,b) => MaterialApp(
                debugShowCheckedModeBanner: false,
                navigatorKey: navigatorKey,
                theme: ThemeData(
                  platform: TargetPlatform.iOS,
                  fontFamily: Global.fontFamily,
                  unselectedWidgetColor: ColorStyle.themeColor,
                  appBarTheme: AppBarTheme(centerTitle: false),
                  textTheme: TextTheme(
                    bodyLarge: TextStyle(color: ColorStyle.text,fontSize: 16),
                    bodyMedium: TextStyle(color: ColorStyle.text,fontSize: 15),
                    bodySmall: TextStyle(color: ColorStyle.text,fontSize: 14),
                  ),
                  textButtonTheme: TextButtonThemeData(
                    style: ButtonStyle(
                      textStyle: WidgetStateProperty.all(TextStyle(
                        color: ColorStyle.text,
                        fontFamily: Global.fontFamily
                      ),)
                    )
                  ),
                  iconTheme: IconThemeData(
                      color: ColorStyle.text
                  ),
                  checkboxTheme: CheckboxThemeData(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    side: BorderSide(color: ColorStyle.icon,width: 1)
                  ),
                  buttonTheme: ButtonThemeData(
                      minWidth: 0,
                      height: 0,
                      padding: EdgeInsets.all(0),
                      buttonColor: Colors.transparent,
                  ),
                  outlinedButtonTheme: OutlinedButtonThemeData(
                    style: ButtonStyle(
                      textStyle: WidgetStatePropertyAll<TextStyle>(TextStyle(color: ColorStyle.text,fontFamily: "MiSansRegular")),
                    ),
                  ),
                ),
                onGenerateTitle: (context){
                  return LanguageLocalizations.of(context).title;
                },
                onGenerateRoute: (RouteSettings settings) {
                  final String name = settings.name!;
                  final Function pageBuilder = this._routes[name]!;
                  print("name $name");
                  if (name != "login"
                      && name != "register"
                      && !userModel.isLogin
                  ) {
                    return MaterialPageRoute(builder: (context) => new LoginScreen());
                  }
                  if (name == "login" && userModel.isLogin) {
                    return MaterialPageRoute(builder: (context) => new HomeScreen());
                  }
                  if (settings.arguments != null) {
                    // 如果透传了参数
                    return MaterialPageRoute(
                        builder: (context) {
                          return pageBuilder(context, arguments: settings.arguments);
                        });
                  } else {// 没有透传参数
                    return MaterialPageRoute(builder: (context) {
                      return pageBuilder(context);
                    });
                  }
                                  return MaterialPageRoute(builder: (context) => new LoginScreen());
                },
                navigatorObservers: [
                  // BJNavObserver(context),
                  routeObserver,
                ],
                home: ((userModel?.isLogin ?? false) ? HomeScreen() : LoginScreen()),
                locale: localeModel.getLocale(),
                //英语和中文简体
                supportedLocales: [
                  const Locale('zh', 'CN'),
                  const Locale('zh', 'HK'),
                  const Locale('en', 'US'),
                  const Locale('ja', 'JP'),
                  const Locale('ko', 'KR'),
                  const Locale('ms', 'MY'),
                  const Locale('fr', 'FR'),
                  const Locale('vi', 'VN'),
                  const Locale('id', 'ID'),
                  const Locale('nl', 'NL'),
                  //其它Locales
                ],
                localizationsDelegates: [
                  // 本地化的代理类
                  GlobalCupertinoLocalizations.delegate,
                  DefaultCupertinoLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  LanguageLocalizationsDelegate()
                ],
                localeResolutionCallback: (Locale? _locale, Iterable<Locale> supportedLocales) {
                  if(Global.systemLocale == ""){
                    Global.systemLocale = _locale?.languageCode;
                  }
                  _locale = Locale(_locale!.languageCode,_locale.countryCode);
                  // print("Locale1==>$_locale");
                  // print("Locale2==>${_locale.languageCode}");
                  // print("Locale3==>${_locale.countryCode}");
                  if (localeModel.getLocale() != null) {
                    //如果已经选定语言，则不跟随系统
                    return localeModel.getLocale();
                  } else {
                    // //跟随系统
                    // Provider.of<LocaleModel>(context,listen: false).locale = "zh-CN";
                    return Locale('zh', 'CN');
                  }
                }
            )
          );
        },
      ),
    );
  }

}



