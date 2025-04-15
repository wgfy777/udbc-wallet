import 'dart:async';
import 'dart:io';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/pages/chat.dart';
import 'package:FlutterProject/pages/dapps.dart';
import 'package:FlutterProject/pages/settings.dart';
import 'package:FlutterProject/pages/wallet.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:launch_app_store/launch_app_store.dart';
import 'package:provider/provider.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vibration/vibration.dart';

import '../common/api.dart';
import '../common/engagelab_service.dart';
import '../common/func.dart';
import '../common/global.dart';
import '../common/local_notification.dart';
import '../common/style/common_style.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/push/firebase_push.dart';
import 'dapps2.dart';
import 'information.dart';


class HomeScreen extends StatefulWidget {
  @override
  State createState() => _HomeScreenState();
}

class _HomeScreenState extends State with RouteAware, WidgetsBindingObserver  {
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  GlobalKey _bottomKey = GlobalKey();

  FocusNode _blankNode = FocusNode();

  /// 初始化控制器
  PageController? _pageController;
  //PageView当前显示页面索引
  int currentPage = 0;

  bool appNeedUpdate = false;

  var pageList = [
    // ChatScreen(),
    WalletScreen(),
    // InformationScreen(),
    // CmyIndex(),
    ChatScreen(),
    DAPPsScreen(),
    // DAPPs2Screen(),
    SettingsScreen(),
  ];

  var bottomViewHeight = 0.0;

  static String? ADImgUrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WebSocketManager.login(context);
    if(Platform.isIOS){
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom]);
    }

    //创建控制器的实例
    _pageController = new PageController(
      //用来配置PageView中默认显示的页面 从0开始
      initialPage: currentPage,
      //为true是保持加载的每个页面的状态
      keepPage: true,
    );

    ///PageView设置滑动监听
    _pageController?.addListener(() {
      //PageView滑动的距离
      double? offset = _pageController?.offset;
      //当前显示的页面的索引
      double? page = _pageController?.page;
      print("pageView 滑动的距离 $offset  索引 $page");
    });

    getAppVersion();

    // EngagelabService().initPlatformState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      setState(() {
        RenderBox? renderBox = _bottomKey.currentContext?.findRenderObject() as RenderBox;
        setState(() {
          bottomViewHeight = renderBox.size.height;
        });
      });
    });


    Future.delayed(Duration(milliseconds: 1000),(){
      if(Global.engagelabNotificationMessage != null){
        LocalNotification.handNotificationMessage(Global.engagelabNotificationMessage,context: context);
        Global.engagelabNotificationMessage = null;
      }
      print(ADImgUrl);
      // getAdList();
    });
  }


  @override
  void didChangePlatformBrightness() {
    final Brightness brightness = View.of(context).platformDispatcher.platformBrightness;
    setState(() {
      ThemeHolder.init(brightness == Brightness.dark);
    });
    //inform listeners and rebuild widget tree
  }

  @override
  Widget build(BuildContext context) {
    Global.homeContext = context;
    return Consumer<UserModel>(
        builder: (BuildContext? context, UserModel? user, Widget? child) {
      // print("-->${user?.user}");
      return AnnotatedRegion(
          value: SystemUiOverlayStyle(
            systemNavigationBarColor: Colors.white
          ),
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: Colors.white,
            key: _scaffoldKey,
            // resizeToAvoidBottomInset: false,
            body: GestureDetector(
              onTap: (){

                FocusScope.of(context).requestFocus(_blankNode);
              },
              child: Container(
                height: double.infinity,
                child: Stack(
                  children: [
                    Align(
                      child: Container(
                        child: PageView(
                            controller: _pageController,
                            physics: NeverScrollableScrollPhysics(),
                            children: pageList
                        ),
                        padding: EdgeInsets.only(bottom: bottomViewHeight.toDouble()),
                      ),
                      alignment: Alignment.center,
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Material(
                        elevation: 8.0,
                        child: ClipRRect(
                          child: Container(
                            color: Colors.white,
                            child: BottomNavigationBar(
                              key: _bottomKey,
                              type: BottomNavigationBarType.fixed,
                              selectedItemColor: ColorHolder.tbRed,
                              unselectedItemColor: ColorHolder.hint,
                              unselectedFontSize: 14,
                              showUnselectedLabels: true,
                              currentIndex: currentPage,
                              enableFeedback: false,
                              mouseCursor: MouseCursor.defer,
                              backgroundColor: Colors.white,
                              items: [
                                BottomNavigationBarItem(icon: currentPage == 0 ? Image.asset("images/icon_wallet.png") : Image.asset("images/icon_wallet_normal.png",color: ColorHolder.subText,), label: LanguageLocalizations.of(context!)!.wallet,tooltip: ""),

                                // BottomNavigationBarItem(icon: currentPage == 0 ? Image.asset("images/icon_home.png",color: ColorHolder.text,) : Image.asset("images/icon_home_normal.png",color: ColorHolder.subText), label: LanguageLocalizations.of(context)!.home,tooltip: ""),

                                BottomNavigationBarItem(icon: Stack(
                                  children: [
                                    Align(
                                      alignment: Alignment.center,
                                      child: currentPage == 1 ? Image.asset("images/icon_chat.png") :
                                      Image.asset("images/icon_chat_normal.png",color: ColorHolder.subText),
                                    ),
                                    Positioned(
                                      top: 0,
                                      right: 20,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if(user!.account != null && user.account!.unreadCount != null && user.account!.unreadCount! > 0)Container(
                                            // child: Text("${user.account?.unreadCount}",style: TextStyle(color: ColorStyle.white,fontSize: 7),),
                                            constraints: BoxConstraints(minHeight: 10, minWidth: 10),
                                            padding: EdgeInsets.all(3),
                                            decoration: BoxDecoration(
                                              color: ColorStyle.red,
                                              borderRadius: BorderRadius.circular(50),
                                            ),
                                            alignment: Alignment.center,
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                )  , label: LanguageLocalizations.of(context)!.message,tooltip: ""),
                                BottomNavigationBarItem(icon: currentPage == 2 ? Image.asset("images/icon_dapps.png") : Image.asset("images/icon_dapps_normal.png",color: ColorHolder.subText,), label: LanguageLocalizations.of(context)!.find,tooltip: ""),
                                // BottomNavigationBarItem(icon: currentPage == 3 ? Image.asset("images/icon_menu.png",color: ColorHolder.text) : Image.asset("images/icon_menu_normal.png",color: ColorHolder.subText,), label: LanguageLocalizations.of(context)!.manage,tooltip: ""),
                                BottomNavigationBarItem(icon: Stack(
                                  children: [
                                    Align(
                                      alignment: Alignment.center,
                                      child: currentPage == 3 ? Image.asset("images/icon_menu.png") :
                                      Image.asset("images/icon_menu_normal.png",color: ColorHolder.subText),
                                    ),
                                    Positioned(
                                      top: 0,
                                      right: 20,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if(appNeedUpdate) Container(
                                            // child: Text("${user.account?.unreadCount}",style: TextStyle(color: ColorStyle.white,fontSize: 7),),
                                            constraints: BoxConstraints(minHeight: 10, minWidth: 10),
                                            padding: EdgeInsets.all(3),
                                            decoration: BoxDecoration(
                                              color: ColorStyle.red,
                                              borderRadius: BorderRadius.circular(50),
                                            ),
                                            alignment: Alignment.center,
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                )  , label: LanguageLocalizations.of(context)!.manage,tooltip: ""),
                              ],
                              onTap: (index) {
                                Vibration.vibrate(pattern: [15,15]);
                                setState(() {
                                  FocusScope.of(context).requestFocus(_blankNode);
                                  currentPage = index;
                                  if (currentPage == 0) {
                                    var walletScreen = pageList[currentPage] as WalletScreen;
                                    walletScreen.refresh();
                                  }
                                  var screen = pageList[2] as DAPPsScreen;
                                  screen.refresh();
                                  // _pageController?.animateToPage(currentPage, duration: const Duration(milliseconds: 250), curve: Curves.ease);
                                  _pageController?.jumpToPage(currentPage);
                                });
                              },
                            ),
                          ),
                        ),
                      )
                    ),
                  ],
                ),
              ),
            ),
          )
      );
    });
  }



  void getAppVersion() async {
    try{
      var  appInfo = await Api(context).appVersion(Platform.isIOS ? "ios" : "android");
      if(appInfo["versionNum"] > num.parse(Global.packageInfo!.buildNumber)){
        setState(() {
          appNeedUpdate = true;
        });
        // showSingleButtonDialog(context, appInfo["remark"],title: LanguageLocalizations.of(context).find_new_version,confirm: LanguageLocalizations.of(context).immediate_updated,callback: (){
        //   if(Platform.isIOS){
        //     LaunchReview.launch(androidAppId: Global.packageInfo!.packageName, iOSAppId: Global.iOSAppId);
        //   }else{
        //     launch(appInfo["downUrl"]);
        //   }
        // });
        return;
      }
    }catch(e){

    }
  }

  void checkSystem() async {
    showConfirmDialog(context, LanguageLocalizations.of(context).security_risks_present,
        hideCancel: true,
        title: LanguageLocalizations.of(context).roger,
        barrierDismissible: false,
        callback: (){
          SystemNavigator.pop();
        }
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  Future<void> getAdList() async {
    if(ADImgUrl != null){
      return;
    }
    try{
      var result = await Api().bannerList(Global.profile.currentAccount?.address,"index");
      result.forEach((e){
        if(e["image"].indexOf(Global.profile.locale) != -1){
          ADImgUrl = e["image"];
        }
      });
      if(ADImgUrl != null){
        Dio dio = Dio();
        final response = await dio.get(ADImgUrl!.toString(),options: Options(responseType: ResponseType.bytes),);
        if (response.statusCode == 200) {
          showDialog(
            context: context,
            barrierDismissible:false,
            builder: (BuildContext context) {
              return StatefulBuilder(
                builder: (context, setState){
                  return Dialog(
                    backgroundColor: Colors.transparent,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.7,
                      decoration: BoxDecoration(
                        // color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            child: Container(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.memory(response.data!,width: double.infinity,),
                                )
                            ),
                            onTap: () async {
                              Navigator.of(context).pop();
                            },
                          ),
                          GestureDetector(
                            child: Container(
                              padding: EdgeInsets.all(15),
                              child: Center(
                                child: Image.asset('images/img_ad_close.png',width: 50,height: 50,),
                              ),
                            ),
                            onTap: (){
                              Navigator.of(context).pop();
                            },
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        } else {
          print("");
          throw Exception('加载图片失败');
        }
      }

    }catch(e){
      print(e);
    }
  }


}
