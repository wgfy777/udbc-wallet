
import 'dart:io';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/pages/about_us.dart';
import 'package:FlutterProject/pages/add_friend.dart';
import 'package:FlutterProject/pages/add_network.dart';
import 'package:FlutterProject/pages/add_nft.dart';
import 'package:FlutterProject/pages/add_token.dart';
import 'package:FlutterProject/pages/address_book.dart';
import 'package:FlutterProject/pages/address_book_add.dart';
import 'package:FlutterProject/pages/backup_mnemonic.dart';
import 'package:FlutterProject/pages/backup_private_key.dart';
import 'package:FlutterProject/pages/collection_address.dart';
import 'package:FlutterProject/pages/contact_info.dart';
import 'package:FlutterProject/pages/contacts_book.dart';
import 'package:FlutterProject/pages/contacts_search.dart';
import 'package:FlutterProject/pages/create_mnemonic.dart';
import 'package:FlutterProject/pages/create_wallet.dart';
import 'package:FlutterProject/pages/create_wallet_no_password.dart';
import 'package:FlutterProject/pages/create_wallet_success.dart';
import 'package:FlutterProject/pages/dapp_browser.dart';
import 'package:FlutterProject/pages/dapp_history.dart';
import 'package:FlutterProject/pages/dapp_list.dart';
import 'package:FlutterProject/pages/envelope_detail.dart';
import 'package:FlutterProject/pages/envelope_detail_info.dart';
import 'package:FlutterProject/pages/envelope_record.dart';
import 'package:FlutterProject/pages/envelope_refund.dart';
import 'package:FlutterProject/pages/envelope_send.dart';
import 'package:FlutterProject/pages/group_chat_list.dart';
import 'package:FlutterProject/pages/home.dart';
import 'package:FlutterProject/pages/import_create_account.dart';
import 'package:FlutterProject/pages/import_wallet.dart';
import 'package:FlutterProject/pages/import_wallet_first.dart';
import 'package:FlutterProject/pages/import_wallet_mnemonic.dart';
import 'package:FlutterProject/pages/import_wallet_mnemonic_first.dart';
import 'package:FlutterProject/pages/import_wallet_observer.dart';
import 'package:FlutterProject/pages/import_wallet_private_key.dart';
import 'package:FlutterProject/pages/import_wallet_private_key_first.dart';
import 'package:FlutterProject/pages/language.dart';
import 'package:FlutterProject/pages/login.dart';
import 'package:FlutterProject/pages/me.dart';
import 'package:FlutterProject/pages/moment_carousel.dart';
import 'package:FlutterProject/pages/moment_detail.dart';
import 'package:FlutterProject/pages/moment_message.dart';
import 'package:FlutterProject/pages/moment_send.dart';
import 'package:FlutterProject/pages/moment_visibility.dart';
import 'package:FlutterProject/pages/moments.dart';
import 'package:FlutterProject/pages/moments_of_user.dart';
import 'package:FlutterProject/pages/nft_detail.dart';
import 'package:FlutterProject/pages/notice.dart';
import 'package:FlutterProject/pages/password_change.dart';
import 'package:FlutterProject/pages/personal_qrcode.dart';
import 'package:FlutterProject/pages/photo_view.dart';
import 'package:FlutterProject/pages/promotion_poster.dart';
import 'package:FlutterProject/pages/scan.dart';
import 'package:FlutterProject/pages/search_friend.dart';
import 'package:FlutterProject/pages/select_coin.dart';
import 'package:FlutterProject/pages/select_contact_page.dart';
import 'package:FlutterProject/pages/select_node.dart';
import 'package:FlutterProject/pages/select_token.dart';
import 'package:FlutterProject/pages/session.dart';
import 'package:FlutterProject/pages/session_group_apply.dart';
import 'package:FlutterProject/pages/session_group_edit_name.dart';
import 'package:FlutterProject/pages/session_group_info.dart';
import 'package:FlutterProject/pages/session_group_invite.dart';
import 'package:FlutterProject/pages/session_group_invite_confirm.dart';
import 'package:FlutterProject/pages/session_group_manage.dart';
import 'package:FlutterProject/pages/session_group_manager.dart';
import 'package:FlutterProject/pages/session_group_notice.dart';
import 'package:FlutterProject/pages/session_group_notice_edit.dart';
import 'package:FlutterProject/pages/session_group_qrcode.dart';
import 'package:FlutterProject/pages/session_group_remove.dart';
import 'package:FlutterProject/pages/session_group_setup.dart';
import 'package:FlutterProject/pages/session_group_user_info.dart';
import 'package:FlutterProject/pages/session_group_user_list.dart';
import 'package:FlutterProject/pages/session_info.dart';
import 'package:FlutterProject/pages/settings.dart';
import 'package:FlutterProject/pages/system_news.dart';
import 'package:FlutterProject/pages/system_news_detail.dart';
import 'package:FlutterProject/pages/system_notice_detail.dart';
import 'package:FlutterProject/pages/transfer_account.dart';
import 'package:FlutterProject/pages/transfer_account_contact.dart';
import 'package:FlutterProject/pages/transfer_account_detail.dart';
import 'package:FlutterProject/pages/transfer_account_list.dart';
import 'package:FlutterProject/pages/transfer_account_operation.dart';
import 'package:FlutterProject/pages/use_setting.dart';
import 'package:FlutterProject/pages/user_agreement.dart';
import 'package:FlutterProject/pages/verify_mnemonic.dart';
import 'package:FlutterProject/pages/video_call.dart';
import 'package:FlutterProject/pages/video_play.dart';
import 'package:FlutterProject/pages/voice_call.dart';
import 'package:FlutterProject/pages/wallet_manage.dart';
import 'package:FlutterProject/pages/wallet_manage_detail.dart';
import 'package:FlutterProject/pages/wallet_notice.dart';
import 'package:FlutterProject/pages/webview.dart';
import 'package:FlutterProject/pages/feedback.dart';
import 'package:FlutterProject/pages/feedback_history.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:FlutterProject/states/profile_change_notifier.dart';
import 'package:provider/single_child_widget.dart';

import 'common/global.dart';
import 'pages/system_notices.dart';


final GlobalKey<NavigatorState> navigatorKey = new GlobalKey<NavigatorState>();

class App extends StatelessWidget {

  final Map<String, WidgetBuilder> _routes = <String, WidgetBuilder>{
    "home": (context) => HomeScreen(),
    "login": (context) => LoginScreen(),
    "language": (context) => LanguageScreen(),
    "import_wallet": (context) => ImportWalletScreen(),
    "create_wallet": (context) => CreateWalletScreen(),
    "create_wallet_success": (context) => CreateWalletSuccessScreen(),
    "import_wallet_mnemonic_first": (context) => ImportWalletMnemonicFirstScreen(),
    "import_wallet_private_key_first": (context) => ImportWalletPrivateKeyFirstScreen(),
    "backup_mnemonic": (context, {arguments}) => BackupMnemonicScreen(arguments: arguments),
    "create_mnemonic": (context, {arguments}) => CreateMnemonicScreen(arguments: arguments),
    "verify_mnemonic": (context, {arguments}) => VerifyMnemonicScreen(arguments: arguments),
    "scan": (context) => ScanScreen(),
    "add_network": (context) => AddNetworkScreen(),
    "add_token": (context) => AddTokenScreen(),
    "personal_qrcode": (context) => PersonalQrcodeScreen(),
    "promotion_poster": (context) => PromotionPosterScreen(),
    "import_create_account": (context) => ImportCreateAccountScreen(),
    "import_wallet_mnemonic": (context) => ImportWalletMnemonicScreen(),
    "import_wallet_private_key": (context) => ImportWalletPrivateKeyScreen(),
    "import_wallet_observer": (context) => ImportWalletObserverScreen(),
    "create_wallet_no_password": (context) => CreateWalletNoPasswordScreen(),
    "transfer_account": (context) => TransferAccountScreen(),
    "wallet_manage": (context) => WalletManageScreen(),
    "use_setting": (context) => UseSettingScreen(),
    "add_friend": (context) => AddFriendScreen(),
    "select_token": (context) => SelectTokenScreen(),
    "collection_address": (context) => CollectionAddressScreen(),
    "user_agreement": (context) => UseAgreementScreen(),
    "notice": (context) => NoticeScreen(),
    "password_change": (context) => PasswordChangeScreen(),
    "about_us": (context) => AboutUsScreen(),
    "add_nft": (context) => AddNftScreen(),
    "contacts_book": (context) => ContactsBookScreen(),
    "system_notices": (context) => SystemNoticesScreen(),
    "system_notice_detail": (context, {arguments}) => SystemNoticeDetailScreen(arguments: arguments),
    "system_news": (context) => SystemNewsScreen(),
    "system_news_detail": (context, {arguments}) => SystemNewsDetailScreen(arguments: arguments),
    "nft_detail": (context, {arguments}) => NftDetailScreen(arguments: arguments),
    "session_group_notice": (context, {arguments}) => SessionGroupNoticeScreen(arguments: arguments),
    "session_group_notice_edit": (context, {arguments}) => SessionGroupNoticeEditScreen(arguments: arguments),
    "dapp_history": (context, {arguments}) => DAppHistoryScreen(arguments: arguments),
    "dapp_browser": (context, {arguments}) => DAppBrowserScreen(arguments: arguments),
    "dapp_list": (context, {arguments}) => DAppListScreen(arguments: arguments),
    "session_group_qrcode": (context, {arguments}) => SessionGroupQrcodeScreen(arguments: arguments),
    "select_node": (context, {arguments}) => SelectNodeScreen(arguments: arguments),
    "session_group_user_info": (context, {arguments}) => SessionGroupUserInfoScreen(arguments: arguments),
    "photo_view": (context, {arguments}) => PhotoViewScreen(arguments: arguments),
    "voice_call": (context, {arguments}) => VoiceCallScreen(arguments: arguments),
    "video_call": (context, {arguments}) => VideoCallScreen(arguments: arguments),
    "video_play": (context, {arguments}) => VideoPlayScreen(arguments: arguments),
    "session_group_invite_confirm": (context, {arguments}) => SessionGroupInviteConfirmScreen(arguments: arguments),
    "session_group_info": (context, {arguments}) => SessionGroupInfoScreen(arguments: arguments),
    "session_group_user_list": (context, {arguments}) => SessionGroupUserListScreen(arguments: arguments),
    "session_group_setup": (context, {arguments}) => SessionGroupSetupScreen(arguments: arguments),
    "session_group_invite": (context, {arguments}) => SessionGroupInviteScreen(arguments: arguments),
    "session_group_remove": (context, {arguments}) => SessionGroupRemoveScreen(arguments: arguments),
    "session_group_edit_name": (context, {arguments}) => SessionGroupEditNameScreen(arguments: arguments),
    "wallet_manage_detail": (context, {arguments}) => WalletManageDetailScreen(arguments: arguments),
    "transfer_account_list": (context, {arguments}) => TransferAccountListScreen(arguments: arguments),
    "transfer_account_detail": (context, {arguments}) => TransferAccountDetailScreen(arguments: arguments),
    "transfer_account_operation": (context, {arguments}) => TransferAccountOperationScreen(arguments: arguments),
    "transfer_account_contact": (context, {arguments}) => TransferAccountContactScreen(arguments: arguments),
    "backup_private_key": (context, {arguments}) => BackupPrivateKeyScreen(arguments: arguments),
    "session": (context, {arguments}) => SessionScreen(arguments: arguments),
    "session_info": (context, {arguments}) => SessionInfoScreen(arguments: arguments),
    "search_friend": (context, {arguments}) => SearchFriendScreen(arguments: arguments),
    "webview": (context, {arguments}) => WebViewScreen(arguments: arguments),
    "envelope_send": (context, {arguments}) => EnvelopeSendScreen(arguments: arguments),
    "envelope_detail": (context, {arguments}) => EnvelopeDetailScreen(arguments: arguments),
    "envelope_record": (context, {arguments}) => EnvelopeRecordScreen(arguments: arguments),
    "select_coin": (context, {arguments}) => SelectCoinScreen(arguments: arguments),
    "session_group_manager": (context, {arguments}) => SessionGroupManagerScreen(arguments: arguments),
    "session_group_manage": (context, {arguments}) => SessionGroupManageScreen(arguments: arguments),
    "session_group_apply": (context, {arguments}) => SessionGroupApplyScreen(arguments: arguments),
    "wallet_notice": (context, {arguments}) => WalletNoticeScreen(arguments: arguments),
    "envelope_detail_info": (context, {arguments}) => EnvelopeDetailInfoScreen(arguments: arguments),
    "envelope_refund": (context, {arguments}) => EnvelopeRefundScreen(arguments: arguments),
    "group_chat_list": (context, {arguments}) => GroupChatListScreen(arguments: arguments),
    "contacts_search": (context, {arguments}) => ContactsSearchScreen(arguments: arguments),
    "select_contact_page": (context, {arguments}) => SelectContactPageScreen(arguments: arguments),
    "moments": (context, {arguments}) => MomentsScreen(arguments: arguments),
    "moments_of_user": (context, {arguments}) => MomentsOfUserScreen(arguments: arguments),
    "moment_send": (context, {arguments}) => MomentSendScreen(arguments: arguments),
    "moment_visibility": (context, {arguments}) => MomentVisibilityScreen(arguments: arguments),
    "moment_detail": (context, {arguments}) => MomentDetailScreen(arguments: arguments),
    "contact_info": (context, {arguments}) => ContactInfoScreen(arguments: arguments),
    "moment_carousel": (context, {arguments}) => MomentCarouselScreen(arguments: arguments),
    "moment_message": (context, {arguments}) => MomentMessageScreen(arguments: arguments),
    "me": (context) => MeScreen(),
    "settings": (context) => SettingsScreen(),
    "address_book": (context) => AddressBookScreen(),
    "address_book_add": (context) => AddressBookAddScreen(),
    "import_wallet_first": (context) => ImportWalletFirstScreen(),
    "feedback": (context) => FeedbackScreen(),
    "feedback_history": (context) => FeedbackHistoryScreen(),
    // "add_credit_card": (context,{arguments}) => AddCreditCardScreen(arguments: arguments),
//              "themes": (context) => ThemeChangeRoute(),
//              "language": (context) => LanguageRoute(),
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
                  unselectedWidgetColor: ColorStyle.themeLightColor,
                  appBarTheme: AppBarTheme(centerTitle: false),
                  textTheme: TextTheme(
                    bodyLarge: TextStyle(color: ColorHolder.text,fontSize: 16),
                    bodyMedium: TextStyle(color: ColorHolder.text,fontSize: 15),
                    bodySmall: TextStyle(color: ColorHolder.text,fontSize: 14),
                  ),
                  textButtonTheme: TextButtonThemeData(
                    style: ButtonStyle(
                      textStyle: WidgetStateProperty.all(TextStyle(
                        color: ColorHolder.text,
                        fontFamily: Global.fontFamily
                      ),)
                    )
                  ),
                  iconTheme: IconThemeData(
                      color: ColorHolder.text
                  ),
                  checkboxTheme: CheckboxThemeData(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    side: BorderSide(color: ColorHolder.icon,width: 1)
                  ),
                  buttonTheme: ButtonThemeData(
                      minWidth: 0,
                      height: 0,
                      padding: EdgeInsets.all(0),
                      buttonColor: Colors.transparent,
                  ),
                  outlinedButtonTheme: OutlinedButtonThemeData(
                    style: ButtonStyle(
                      textStyle: WidgetStatePropertyAll<TextStyle>(TextStyle(color: ColorHolder.text,fontFamily: "MiSansRegular")),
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
                      && name != "verify_code"
                      && name != "country_code"
                      && name != "register"
                      && name != "import_wallet"
                      && name != "import_wallet_mnemonic"
                      && name != "create_wallet"
                      && name != "backup_mnemonic"
                      && name != "create_mnemonic"
                      && name != "verify_mnemonic"
                      && name != "webview"
                      && name != "language"
                      && name != "scan"
                      && name != "import_wallet_mnemonic_first"
                      && name != "import_wallet_private_key_first"
                      && name != "user_agreement"
                      && name != "import_wallet_first"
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
                home: (userModel.isLogin ? new HomeScreen() : new LoginScreen()) ,
                locale: localeModel.getLocale(),
                //我们只支持美国英语和中文简体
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
                    // Locale? locale;
                    // supportedLocales.forEach((element) {
                    //   if(element.languageCode == _locale!.languageCode && element.countryCode == _locale.countryCode){
                    //     locale = element;
                    //   }
                    // });
                    // if(locale == null){
                    //   supportedLocales.forEach((element) {
                    //     if(element.languageCode == _locale!.languageCode){
                    //       locale = element;
                    //     }
                    //   });
                    // }
                    // if(locale == null){
                    //   switch(_locale.languageCode){
                    //     case "zh" :
                    //       locale = Locale('zh', 'CN');
                    //       break;
                    //     default:
                    //       locale = Locale('en', 'US');
                    //       break;
                    //   }
                    // }
                    // Provider.of<LocaleModel>(context,listen: false).locale = "${locale!.languageCode}-${locale!.countryCode}";
                    Provider.of<LocaleModel>(context,listen: false).locale = "en-US";
                    return Locale('en', 'US');
                  }
                }
            )
          );
        },
      ),
    );
  }

}



