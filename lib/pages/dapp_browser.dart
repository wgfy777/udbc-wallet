import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:FlutterProject/common/custom_cache_manager.dart';
import 'package:FlutterProject/common/file_utils.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/dapp.dart';
import 'package:FlutterProject/widgets/appbar.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:decimal/decimal.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter/widgets.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../common/api.dart';
import '../common/bottom_sheet.dart';
import '../common/dapp_service.dart';
import '../common/style/common_style.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../states/profile_change_notifier.dart';


class DAppBrowserScreen extends StatefulWidget {

  DAppBrowserScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => _DAppBrowserScreenState();

}

class _DAppBrowserScreenState extends State<DAppBrowserScreen> with RouteAware, WidgetsBindingObserver,AutomaticKeepAliveClientMixin,TickerProviderStateMixin   {

  WebViewController? _webViewController;
  bool release = true;
  String? _title;
  DApp? _dapp;
  double progress = 0.0;

  String? minJs;
  String? init;
  List<dynamic> nodeList = [];

  String nowUrl = '';

  @override
  void initState() {
    super.initState();
    getNodeList();
    _title = widget.arguments?["title"];
    _dapp = widget.arguments?["dapp"];
    if(widget.arguments?["url"].toString().contains("http") == false){
      widget.arguments?["url"] = "https://"+widget.arguments?["url"];
    }
    nowUrl = Uri.parse(widget.arguments?["url"]).host;
    if(_dapp == null){
      _dapp = DApp();
      _dapp?.name = _title;
      _dapp?.image = widget.arguments?["image"];
      _dapp?.url = widget.arguments?["url"];
    }
    var list = Global.profile.latestDApps;
    if(list == null){
      list = [];
      _dapp?.visitedTime = DateTime.now().millisecondsSinceEpoch;
      list.add(_dapp);
    }else{
      list.forEach((element) {
        if(Uri.parse(_dapp!.url.toString()).host == Uri.parse(element!.url.toString()).host){
          _dapp = element;
        }
      });
      _dapp?.visitedTime = DateTime.now().millisecondsSinceEpoch;
      if(!list.any((item) => Uri.parse(item!.url.toString()).host == Uri.parse(_dapp!.url.toString()).host)){
        list.add(_dapp);
      }
    }
    if(list.length > 10){
      list.removeAt(0);
    }
    Global.profile.latestDApps = list;


    var listCollect = Global.profile.collectDApps;
    if(listCollect != null){
      listCollect.forEach((element) {
        if(Uri.parse(_dapp!.url.toString()).host == Uri.parse(element!.url.toString()).host){
          element?.visitedTime = DateTime.now().millisecondsSinceEpoch;
        }
      });
    }

    Global.profile.collectDApps = listCollect;

    Global.saveProfile();
    WidgetsBinding.instance.addObserver(this);
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      rootBundle.loadString("assets/trust-min.js").then((value){
        minJs = value;
        if(minJs != null){
          initWebViewController();
        }
      });
    });
  }

  Future<List<String>> _androidFilePicker(FileSelectorParams params) async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      return [file.uri.toString()];
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserModel>(
        builder: (BuildContext? context, UserModel? user, Widget? child) {
          return WillPopScope(
              child: Scaffold(
                appBar: AppBar(
                  title:Text(_title ?? "", style: TextStyle( fontSize: 17,color: ColorHolder.text)),
                  backgroundColor: ColorHolder.tab,
                  elevation: 0,
                  automaticallyImplyLeading: false,
                  actions: [
                    Container(
                      child: IconButton(
                        icon: Icon(Icons.more_horiz,color: ColorHolder.text,),
                        onPressed: (){
                          showMoreModalBottomSheet();
                        },
                      ),
                    ),
                  ],
                  leadingWidth: 100,
                  leading: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(onPressed: (){
                        onBack();
                      }, icon: Icon(Icons.arrow_back,color: ColorHolder.text,)),
                      IconButton(onPressed: (){
                        Navigator.of(context!).pop();
                      }, icon: Icon(Icons.clear,color: ColorHolder.text),),
                    ],
                  ),
                ),
                backgroundColor: ColorStyle.pageBackgroundColor,
                body: Container(
                  width: double.infinity,
                  height: double.infinity,
                  child: Stack(
                    children: [
                      Positioned(
                          top: 0,
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child:_webViewController == null ? Container() : WebViewWidget(controller: _webViewController!,)
                      ),
                      if(progress < 1) Container(
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 5,
                          backgroundColor: ColorStyle.gray,
                          valueColor: AlwaysStoppedAnimation(ColorStyle.tbRed),
                        ),
                      ) ,
                    ],
                  ),
                ),
              ),
              onWillPop: () async{
                var canBack = await _webViewController?.canGoBack();
                if (canBack == true) {
                  await _webViewController?.goBack();
                }else{
                  Navigator.of(context!).pop();
                }
                return false;
              }
          );
        }
    );
  }


  void initWebViewController() async {

    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(ColorStyle.white)
      ..clearCache()
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int p) {
            if(this.mounted){
              setState(() {
                progress = p / 100;
              });
            }
          },
          onPageStarted: (String url) {
            print('Page started loading: $url');

            if(Platform.isAndroid){
              _webViewController?.runJavaScript(minJs!);
              _webViewController?.runJavaScript(loadInitJs(Global.profile.currentNetwork?.chainNum, Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.address));
            }
            // if(loading){
            //   _webViewController?.runJavaScript(minJs!);
            //   _webViewController?.runJavaScript(loadInitJs(Global.profile.currentNetwork?.chainNum, Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.address));
            // }
          },
          onPageFinished: (String url) async {
            print('Page finished loading: $url');
            if(Platform.isIOS){
              _webViewController?.runJavaScript(minJs!);
              _webViewController?.runJavaScript(loadInitJs(Global.profile.currentNetwork?.chainNum, Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.address));
            }
            // DappService.emitConnect("ethereum", Global.profile.currentNetwork?.chainNum);
            var title = await _webViewController?.runJavaScriptReturningResult("document.title");
            final faviconUrl = await _webViewController?.runJavaScriptReturningResult('''
                (function() {
                  var icon = document.querySelector('link[rel="icon"]');
                  if(icon != null){
                    return icon.href;
                  }
                  return null;
                })();
            ''');
            print('title: $title');
            print('faviconUrl: $faviconUrl');

            if(this.mounted){
              setState(() {
                _title = title.toString().replaceAll('"', '');
              });
            }

            if(TextUtils.isEmpty(_dapp?.name)){
              _dapp?.name = _title;
              if(faviconUrl != null && !TextUtils.isEmpty(faviconUrl.toString())){
                _dapp?.image = faviconUrl.toString().replaceAll('"', '');
              }
              // Global.profile.latestDApps![Global.profile.latestDApps!.indexOf(_dapp)] = _dapp;
              Global.saveProfile();
            }
          },
          onWebResourceError: (WebResourceError error) {
            print('Page Resource Error: $error');
          },
          onNavigationRequest: (NavigationRequest request) async {
            print('Page onNavigationRequest: ${request.url}');
            if(FileUtils.isFileUrl(request.url)){
              await launch(request.url);
              return NavigationDecision.prevent;
            }
            if(request.url.contains("weixin:")){
              await launch(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );
    // ..loadRequest(Uri.parse("http://8.130.112.80"))

    // var filePath = await CustomCacheManager.getCacheWeb(widget.arguments?["url"]);
    // if(!TextUtils.isEmpty(filePath)){
    //   _webViewController?.loadFile(filePath!);
    // }else{
    // }
    _webViewController?.loadRequest(Uri.parse(widget.arguments?["url"]), headers: {'Cache-Control': 'max-age=3600',"Content-Security-Policy": "upgrade-insecure-requests"},);


    _webViewController?.addJavaScriptChannel("_tw_", onMessageReceived: (JavaScriptMessage javaScriptMessage){
      DappService.operator(jsonDecode(javaScriptMessage.message));
    });

    if (Platform.isAndroid) {
      final myAndroidController = _webViewController?.platform as AndroidWebViewController;
      myAndroidController.setOnShowFileSelector(_androidFilePicker);
    }
    setState(() {
      _webViewController = _webViewController;
    });
    DappService.init(context, _webViewController);
  }

  Future<bool> onBack() async {
    var canBack = await  _webViewController?.canGoBack();
    if (canBack == true) {
      await _webViewController?.goBack();
    }else{
      Navigator.of(context).pop();
    }
    return false;
  }

  String loadInitJs(int? chainId, String? rpcUrl, String? address){
    var source = """
        (function() {
            var config = {                
                ethereum: {
                    chainId: $chainId,
                    rpcUrl: "$rpcUrl",
                    address: "$address",
                    isMetaMask: true,
                    isTrust: false,
                },
                solana: {
                    cluster: "mainnet-beta",
                },
                isDebug: false,
                
            };
            trustwallet.ethereum = new trustwallet.Provider(config);
            trustwallet.solana = new trustwallet.SolanaProvider(config);
            trustwallet.postMessage = (json) => {
                window._tw_.postMessage(JSON.stringify(json));
            }
            window.ethereum = trustwallet.ethereum;
        })();
        """;
    return source;
  }



  bool _collected = false;
  Future<void> showMoreModalBottomSheet() async {
    Global.profile.collectDApps?.forEach((element) {
      if(element?.url == _dapp?.url){
        _collected = true;
      }
    });
    var items = [
      {"name":LanguageLocalizations.of(context).collect,"name2":LanguageLocalizations.of(context).collected,"icon":"images/icon_collect.png","icon_selected":"images/icon_collected.png",},
      {"name":LanguageLocalizations.of(context).refresh,"icon":"images/icon_refresh.png"},
      {"name":LanguageLocalizations.of(context).copy_url,"icon":"images/icon_link.png"},
      {"name":LanguageLocalizations.of(context).clear_cache,"icon":"images/icon_clear.png"},
    ];
    nowUrl = Uri.parse(await _webViewController?.currentUrl() ?? '').host;
    showModalBottomSheet(
        backgroundColor: ColorStyle.transparent,
        isScrollControlled: true,
        isDismissible: true,
        builder: (BuildContext context) {
          return StatefulBuilder(builder: (context,state){
              return AnimatedPadding(
              padding: MediaQuery.of(context).viewInsets,
              duration: const Duration(milliseconds: 80),
              child: ClipRRect(
                borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
                child: Container(
                  width: double.infinity,
                  color: ColorStyle.cardBackgroundColor,
                  child: Container(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(15),
                          child: Row(
                            children: [
                              GestureDetector(
                                child: Container(
                                  child: Row(
                                    children: [
                                      Container(
                                        child: AccountAvatar(Global.profile.currentAccount),
                                        decoration: BoxDecoration(
                                            color: ColorStyle.white,
                                            borderRadius: BorderRadius.circular(50),
                                            border: Border.all(color: ColorStyle.lineColor,width: 2)
                                        ),
                                      ),
                                      Container(width: 4,),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(Global.profile.currentAccount?.name ?? "",style: TextStyle(fontWeight: FontWeight.normal,fontSize: 16),),
                                              Icon(Icons.arrow_drop_down,)
                                            ],
                                          ),
                                          Text(TextUtils.simplifyAddress2(Global.profile.currentAccount?.address),style: Constant.subText,)
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                                onTap: (){
                                  selectAccount();
                                },
                              ),
                              Expanded(child: Container()),
                              // GestureDetector(
                              //   child: Container(
                              //     padding: EdgeInsets.all(5),
                              //     decoration: BoxDecoration(
                              //         color: ColorStyle.pageBackgroundColor,
                              //         borderRadius: BorderRadius.circular(50),
                              //         border: Border.all(width: 0.75,color: ColorStyle.lineColor)
                              //         // boxShadow: [
                              //         //   BoxShadow(
                              //         //     color: ColorStyle.black.withAlpha(30),
                              //         //     offset: Offset(0, 0),
                              //         //     blurRadius: 5,
                              //         //     spreadRadius: 1,
                              //         //   ),
                              //         // ]
                              //     ),
                              //     child: Row(
                              //       children: [
                              //         NetworkIcon(Global.profile.currentNetwork,width: 24,height: 24),
                              //         Container(width: 5,),
                              //         GestureDetector(
                              //           child: Row(
                              //             children: [
                              //               // Text(Global.profile.currentNetwork?.name ?? "",style: TextStyle(fontSize: 11),),
                              //               Image.asset("icon_arrow_down.png".getAsset()),
                              //             ],
                              //           ),
                              //         )
                              //       ],
                              //     ),
                              //   ),
                              //   onTap: (){
                              //     selectNetwork();
                              //   },
                              // ),
                              // SizedBox(width: 5,),
                              // GestureDetector(
                              //   child: Container(
                              //     padding: EdgeInsets.all(8),
                              //     decoration: BoxDecoration(
                              //       color: ColorStyle.pageBackgroundColor,
                              //       borderRadius: BorderRadius.circular(50),
                              //       border: Border.all(color: ColorHolder.line,width: 0.75),
                              //     ),
                              //     child: Row(
                              //       mainAxisSize: MainAxisSize.min,
                              //       children: [
                              //         Container(
                              //           child: Container(
                              //             width: 10,
                              //             height: 10,
                              //             decoration: BoxDecoration(
                              //                 color: getNodeSpeedColor(Global.profile.currentNetwork?.currentNode!= null ? Global.profile.currentNetwork?.currentNode["status"] - 1 : 3),
                              //                 borderRadius: BorderRadius.circular(10),
                              //                 border: Border.all(width: 1,color: ColorStyle.white)
                              //             ),
                              //           ),
                              //         ),
                              //         SizedBox(width: 5,),
                              //         if(Global.profile.currentNetwork!.currentNode != null) Text(Global.profile.currentNetwork!.currentNode['delayTime'].toString() + ' ms',style: TextStyle(fontSize: 12),),
                              //         if(Global.profile.currentNetwork!.currentNode == null) Text('-- ms',style: TextStyle(fontSize: 12),),
                              //       ],
                              //     ),
                              //   ),
                              //   onTap: () async {
                              //     showSelectNode(context,nodeList,onSelect: (value){
                              //       setState(() {
                              //         Global.profile.currentNetwork?.currentNode = value;
                              //         Global.profile.currentNetwork?.rpcUrl = value["rpcUrl"];
                              //         Global.profile.currentNetwork?.currentNode = value;
                              //       });
                              //       Global.saveProfile();
                              //     });
                              //
                              //     // await Navigator.of(context!).pushNamed("select_node",arguments: {"network":currentNetwork});
                              //     // setState(() {
                              //     //   currentNetwork = Global.profile.currentNetwork;
                              //     // });
                              //     // checkNetwork();
                              //   },
                              // ),


                              GestureDetector(
                                child: Container(
                                  padding: EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: ColorStyle.pageBackgroundColor,
                                    borderRadius: BorderRadius.circular(50),
                                    border: Border.all(color: ColorHolder.line,width: 0.75),
                                  ),
                                  child: Row(
                                    children: [
                                      NetworkIcon(Global.profile.currentNetwork,width: 24,height: 24),
                                      Container(width: 6,),
                                      GestureDetector(
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                  color: getNodeSpeedColor(Global.profile.currentNetwork?.currentNode!= null ? Global.profile.currentNetwork?.currentNode["status"] - 1 : 3),
                                                  borderRadius: BorderRadius.circular(10),
                                                  border: Border.all(width: 1,color: ColorStyle.white)
                                              ),
                                            ),
                                            // Text(user?.network?.name ?? "",style: TextStyle(fontSize: 12),),
                                            Image.asset("icon_arrow_down.png".getAsset()),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                onTap: (){
                                  selectNetworkAndNode();
                                },
                              ),
                            ],
                          ),
                        ),

                        Container(
                          width: double.infinity,
                          height: 1,
                          color: ColorStyle.lineColor,
                          margin: EdgeInsets.only(top: 0,bottom: 10),
                        ),

                        GridView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            gridDelegate:  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                crossAxisSpacing: 0,
                                mainAxisSpacing: 0,
                                mainAxisExtent: 70
                            ),
                            itemBuilder: (context,index){
                              var item = items[index];
                              return GestureDetector(
                                child: Container(
                                  color: ColorStyle.cardBackgroundColor,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(height: 15,),
                                      Image.asset(index == 0 && _collected ? item["icon_selected"].toString():item["icon"].toString(),color: ColorHolder.icon,width: 20,height: 20,),
                                      Container(height: 6,),
                                      Text(index == 0 && _collected ? item["name2"].toString() : item["name"].toString(),style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                    ],
                                  ),
                                ),
                                onTap: () async {
                                  switch(index){
                                    case 0:
                                      var list = Global.profile.collectDApps;
                                      if(list == null){
                                        list = [];
                                      }
                                      DApp? app;
                                      list.forEach((element) {
                                        if(element?.url == _dapp?.url){
                                          app = element;
                                        }
                                      });
                                      if(app == null){
                                        list.add(_dapp);
                                        state((){
                                          _collected = true;
                                        });
                                      }else{
                                        list.remove(app);
                                        state((){
                                          _collected = false;
                                        });
                                      }
                                      Global.profile.collectDApps = list;
                                      Global.saveProfile();
                                      break;
                                    case 1:
                                      DappService.reload();
                                      Navigator.of(context).pop();
                                      break;
                                    case 2:
                                      copyText(context,await _webViewController?.currentUrl());
                                      Navigator.of(context).pop();
                                      break;
                                    case 3:
                                      _webViewController?.clearCache();
                                      DappService.reload();
                                      Navigator.of(context).pop();
                                      break;
                                  }
                                },
                              );
                            }
                        ),


                        // Container(
                        //   padding: EdgeInsets.only(left: 15,right: 15),
                        //   child:Text(LanguageLocalizations.of(context).community,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18),),
                        // ),

                        // Container(
                        //   padding: EdgeInsets.all(15),
                        //   margin: EdgeInsets.all(15),
                        //   decoration: BoxDecoration(
                        //     borderRadius: BorderRadius.circular(10),
                        //     border: Border.all(color: ColorStyle.lineColor,width: 1),
                        //     color: ColorStyle.white
                        //   ),
                        //   child:Row(
                        //     children: [
                        //       Icon(Icons.scatter_plot),
                        //       Text(LanguageLocalizations.of(context).related_group),
                        //       Expanded(child: Container()),
                        //       Text("${_dapp?.groupsCount != null ? _dapp?.groupsCount : 0 }"),
                        //     ],
                        //   ),
                        // ),
                        SizedBox(height: 5,),
                        Container(
                          alignment: Alignment.center,
                          child: Text(sprintf(LanguageLocalizations.of(context).dapp_service,[nowUrl]),style: Constant.subText,),
                        ),

                        Container(
                          width: double.infinity,
                          height: 1,
                          color: ColorStyle.lineColor,
                          margin: EdgeInsets.only(top: 10),
                        ),

                        Container(
                          height: 50,
                          child: SmartButton(
                            text: LanguageLocalizations.of(context).close,
                            onPressed: (){
                              Navigator.of(context).pop();
                            },
                            radius: 0,
                          ),
                        ),


                      ],
                    ),
                  ),
                ),
              ),
            );
            }
          );
        }, context: context);
  }

  void selectNetwork(){
    showSelectNetwork(context, onSelect: (value) async {
      Provider.of<UserModel>(context, listen: false).network = value;
      await getNodeList();
      DappService.initDappConfig();
      DappService.emitChainChanged("ethereum", num.parse("${value!.chainNum}"));
      // DappService.reload();
      Navigator.of(context).pop();
    });
  }

  void selectAccount(){
    showSelectAccount( context, onSelect: (value) async {
      // print("selectAccount:"+ value!.address!);
      Provider.of<UserModel>(context, listen: false).account = value;
      WebSocketManager.login(context);
      Navigator.of(context).pop();
      DappService.reload();


      // DappService.initDappConfig();
      // DappService.emitAccountChanged("ethereum", value.address!);
    });
  }



  // Future<void> getNodeList() async {
  //   try{
  //     var result = await Api().chainNodeList(Global.profile.currentNetwork?.chainNum);
  //     try{
  //       if(Global.profile.currentNetwork?.currentNode == null){
  //         Global.profile.currentNetwork?.currentNode = result[0];
  //         Global.profile.currentNetwork?.rpcUrl = result[0]["rpcUrl"];
  //         Provider.of<UserModel>(context, listen: false).network = Global.profile.currentNetwork;
  //       }
  //     }catch(e){
  //       print(e);
  //     }
  //   }catch(e){
  //     print(e);
  //   }
  // }

  Future<void> getNodeList() async {
    try{
      var result = await Api().chainNodeList(Global.profile.currentNetwork?.chainNum);
      setState(() {
        try{
          if(Global.profile.currentNetwork?.currentNode == null){
            Global.profile.currentNetwork?.rpcUrl = result[0]["rpcUrl"];
            Global.profile.currentNetwork?.currentNode = result[0];
            Provider.of<UserModel>(context, listen: false).network = Global.profile.currentNetwork;
          }else{
            (result as List).forEach((element) {
              if(Global.profile.currentNetwork?.currentNode["id"] == element["id"]){
                Global.profile.currentNetwork?.rpcUrl = element["rpcUrl"];
                Global.profile.currentNetwork?.currentNode = element;
                Provider.of<UserModel>(context, listen: false).network = Global.profile.currentNetwork;
              }
            });
          }
        }catch(e){
          print(e);
        }
        nodeList = result;
      });
    }catch(e){
      print(e);
    }
  }


  void selectNetworkAndNode(){
    showSelectNetworkAndNode(context,nodeList, onSelect: (value) async {
      Provider.of<UserModel>(context, listen: false).network = value;
      await getNodeList();
      DappService.initDappConfig();
      DappService.emitChainChanged("ethereum", num.parse("${value!.chainNum}"));
      // DappService.reload();
      Navigator.of(context).pop();


    }, onSelectNode: (value) async {
      setState(() {
        Global.profile.currentNetwork?.currentNode = value;
        Global.profile.currentNetwork?.rpcUrl = value["rpcUrl"];
        Global.profile.currentNetwork?.currentNode = value;
      });
      Global.saveProfile();
    });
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

  @override
  bool get wantKeepAlive => true;


}
