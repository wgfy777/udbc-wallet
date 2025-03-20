import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:decimal/decimal.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:popup_menu/popup_menu.dart';
import 'package:provider/provider.dart';
import 'package:flutter/widgets.dart';
import 'package:sprintf/sprintf.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../common/api.dart';
import '../common/dapp_service.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/widget.dart';
import '../models/dapp.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/smart_text_field.dart';


class DAPPs2Screen extends StatefulWidget {

  _DAPPs2ScreenState? DAPPsScreenState;

  @override
  State createState() => DAPPsScreenState = _DAPPs2ScreenState();

  void refresh(){
    DAPPsScreenState?.refreshPage();
  }

}

class _DAPPs2ScreenState extends State with RouteAware, WidgetsBindingObserver,AutomaticKeepAliveClientMixin,TickerProviderStateMixin   {

  TextEditingController _searchTextEditingController = TextEditingController();
  SwiperController _pageSwiperController = SwiperController();
  FocusNode _blankNode = FocusNode();
  String? searchText;
  List<dynamic> _bannerList = [];
  List<DApp?>? _collectDApps;
  List<DApp?>? _latestDApps;
  // List<DApp?>? _recommendDApps;
  List<dynamic> _chainList = [];
  List<dynamic> _categoryList = [];
  List<dynamic> _categoryItemList = [];
  int chainIndex = 0;
  int categoryIndex = 0;
  String? chainName;
  PopupMenu? menu;
  GlobalKey menuKey = GlobalKey();
  GlobalKey flexibleSpaceKey = GlobalKey();
  double flexibleSpaceHeight = 394;

  int dappsShowActive = 0;


  List<DApp?>? _DApps = Global.profile.latestDApps?.reversed.toList();


  @override
  void initState() {
    super.initState();
    _collectDApps = Global.profile.collectDApps;
    _latestDApps = Global.profile.latestDApps;
    if(_DApps != null && _DApps!.length > 0){
      _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
    }
    if(_collectDApps != null && _collectDApps!.length > 0){
      _collectDApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
    }
    if(Platform.isAndroid || Platform.isIOS){
      // getPageData();
    }
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      var renderBox = flexibleSpaceKey.currentContext?.findRenderObject() as RenderBox;
      if(renderBox != null){
        setState(() {
          flexibleSpaceHeight = renderBox.size.height - 48;
        });
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<UserModel>(
        builder: (BuildContext? context, UserModel? user, Widget? child) {
          return Scaffold(
            backgroundColor: ColorStyle.pageBackgroundColor,
            body: GestureDetector(
              onTap: (){
                FocusScope.of(context!).requestFocus(_blankNode);
              },
              child: Container(
                height: double.infinity,
                color: ColorStyle.pageBackgroundColor,
                // color: Colors.red,
                child: Stack(
                  children: [
                    Column(
                      // mainAxisSize: MainAxisSize.max,
                      // crossAxisAlignment: CrossAxisAlignment.center,
                      // mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 250,),
                        Image.asset("images/icon_logo.png",width: 60,height: 60,),
                        Container(height: 10,),
                        ShaderMask(
                          child: Text("DAPP Center",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                          shaderCallback: (Rect bounds) {
                            return LinearGradient(
                              colors: ColorStyle.buttonBackgroundColors,
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ).createShader(bounds);
                          },
                          blendMode: BlendMode.srcIn,
                        ),
                        Container(height: 10,),
                        Container(
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              border: Border.all(color: ColorStyle.themeLightColor,width: 0.75),
                              borderRadius: BorderRadius.circular(50)
                          ),
                          margin: EdgeInsets.all(15),
                          padding: EdgeInsets.only(left: 15,right: 15),
                          child:Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Image.asset("images/icon_search.png",color: ColorHolder.text,),
                              Container(width: 5,),
                              Expanded(
                                  child: SmartTextField(
                                    hintText: LanguageLocalizations.of(context).search_dapp_or_url,
                                    hideLine: true,
                                    controller: _searchTextEditingController,
                                    textInputType: TextInputType.streetAddress,
                                    textInputAction: TextInputAction.go,
                                    onSubmitted: (value) async {
                                      if(value != null && value.isNotEmpty){
                                        if(searchText?.startsWith("http") != true){
                                          searchText = "https://${searchText}";
                                        }
                                        await Navigator.of(context!).pushNamed("dapp_browser",arguments: {"url":searchText});
                                        _searchTextEditingController.text = '';
                                        setState(() {
                                          searchText = '';
                                        });
                                        setState(() {
                                          _DApps = _DApps = Global.profile.latestDApps;
                                          if(_DApps != null && _DApps!.length > 0){
                                            _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                          }

                                          setState(() {
                                            _collectDApps = Global.profile.collectDApps;

                                            if(_collectDApps != null && _collectDApps!.length > 0){
                                              _collectDApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                            }
                                          });
                                        });
                                      }
                                    },
                                    onChanged: (value){
                                      searchText = value;
                                    },
                                  )
                              ),
                              Container(width: 5,),
                              GestureDetector(
                                child: Image.asset("images/icon_copy.png",color: ColorHolder.text,),
                                onTap: () async {
                                  ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
                                  if(data != null && data.text != null){
                                    searchText = data.text.toString();
                                    _searchTextEditingController.text = searchText!;
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.only(left: Constant.pagePadding),
                          child: Row(
                            children: [
                              GestureDetector(
                                child: Container(
                                  padding: EdgeInsets.only(right: 15,top: 10,bottom: 10),
                                  child: Column(
                                    children: [
                                      Text(LanguageLocalizations.of(context).dapp_last_brow,style: TextStyle(fontSize: 17,fontWeight: dappsShowActive == 0 ? FontWeight.bold : FontWeight.normal,color: dappsShowActive == 0 ? Colors.black : ColorHolder.subText),),
                                      Container(height: 10,),
                                      Container(width: 24,height: 2,color: dappsShowActive == 0 ? ColorStyle.black : ColorStyle.white,)
                                    ],
                                  )
                                ),
                                onTap: (){
                                  setState(() {
                                    dappsShowActive = 0;
                                  });
                                },
                              ),
                              GestureDetector(
                                child: Container(
                                  padding: EdgeInsets.only(right: 15,top: 10,bottom: 10),
                                  child: Column(
                                    children: [
                                      Text(LanguageLocalizations.of(context).dapp_collect,style: TextStyle(fontSize: 17,fontWeight: dappsShowActive == 1 ? FontWeight.bold : FontWeight.normal,color: dappsShowActive == 1 ? Colors.black : ColorHolder.subText),),
                                      Container(height: 10,),
                                      Container(width: 24,height: 2,color: dappsShowActive == 1 ? ColorStyle.black : ColorStyle.white,)
                                    ],
                                  )
                                ),
                                onTap: (){
                                  setState(() {
                                    dappsShowActive = 1;
                                  });
                                },
                              ),
                              GestureDetector(
                                child: Container(
                                    padding: EdgeInsets.only(right: 15,top: 10,bottom: 10),
                                    child: Column(
                                      children: [
                                        Text(LanguageLocalizations.of(context).dapp_recommend,style: TextStyle(fontSize: 17,fontWeight: dappsShowActive == 2 ? FontWeight.bold : FontWeight.normal,color: dappsShowActive == 2 ? Colors.black : ColorHolder.subText),),
                                        Container(height: 10,),
                                        Container(width: 24,height: 2,color: dappsShowActive == 2 ? ColorStyle.black : ColorStyle.white,)
                                      ],
                                    )
                                ),
                                onTap: (){
                                  setState(() {
                                    dappsShowActive = 2;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),

                        Container(),

                        if(_DApps?.isNotEmpty == true && dappsShowActive == 0)
                          Container(
                          height: 100,
                          child: GridView.count(
                            crossAxisCount: 5,
                            childAspectRatio: 0.9,
                            padding: EdgeInsets.zero,
                            physics: NeverScrollableScrollPhysics(),
                            children: _DApps!.map((dapp) {
                              if(_DApps!.indexOf(dapp) > 4){
                                return Container();
                              }
                              if(_DApps!.indexOf(dapp) == 4){
                                return GestureDetector(
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ClipRRect(
                                          child: Container(
                                            width: 40,
                                            height: 40,
                                            child: Icon(Icons.more_horiz),
                                            color: ColorHolder.text.withAlpha(25),
                                          ),
                                          borderRadius: BorderRadius.circular(50),
                                        ),
                                        // Image.network(dapp?.image ?? "",width: 30,height: 30,),

                                        Container(height: 6,),

                                        Text(LanguageLocalizations.of(context).see_more,style: TextStyle(fontSize: 12),maxLines: 1,overflow: TextOverflow.ellipsis,),

                                      ],
                                    ),
                                  ),
                                  onTap: () async {
                                    await Navigator.of(context!).pushNamed("dapp_history");
                                    _DApps = Global.profile.latestDApps;
                                    if(_DApps != null && _DApps!.length > 0){
                                      _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                    }

                                    if(_collectDApps != null && _collectDApps!.length > 0){
                                      _collectDApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                    }
                                    setState(() {});
                                  },
                                );
                              }
                              return GestureDetector(
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ClipRRect(
                                        child: Container(
                                          width: 40,
                                          height: 40,
                                          padding: EdgeInsets.all(4),
                                          child: CachedNetworkImage(
                                            width: 40,
                                            height: 40,
                                            imageUrl: dapp?.image ?? "",
                                            placeholder: (context, url) => Image.asset("images/icon_dapp_default.png"),
                                            errorWidget: (context, url, error) => Image.asset("images/icon_dapp_default.png"),
                                          ),
                                          color: ColorHolder.text.withAlpha(0),
                                        ),
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      // Image.network(dapp?.image ?? "",width: 30,height: 30,),

                                      Container(height: 6,),

                                      Text(dapp?.name ?? "",style: TextStyle(fontSize: 12),maxLines: 1,overflow: TextOverflow.ellipsis,),

                                    ],
                                  ),
                                ),
                                onTap: () async {
                                  await Navigator.of(context!).pushNamed("dapp_browser",arguments: {"url":dapp?.url,"title":dapp?.name,"dapp":dapp});
                                  _DApps = Global.profile.latestDApps;
                                  if(_DApps != null && _DApps!.length > 0){
                                    _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                  }
                                  setState(() {
                                    _collectDApps = Global.profile.collectDApps;

                                    if(_collectDApps != null && _collectDApps!.length > 0){
                                      _collectDApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                    }
                                  });
                                  setState(() {});
                                },
                              );
                            }).toList(),
                          ),
                        ),
                        if((_DApps?.length == 0 || _DApps == null) && dappsShowActive == 0)
                          Container(
                            padding: EdgeInsets.only(top: 50),
                            child: Column(
                              children: [
                                Image.asset('images/img_no_data.png',width: 100,height: 100,),
                                SizedBox(height: 30,),
                                Text(LanguageLocalizations.of(context).none_data,style: TextStyle(color: ColorStyle.subTextColor),)
                              ],
                            ),
                          ),
                        if(_collectDApps?.isNotEmpty == true && dappsShowActive == 1)
                          Container(
                            height: 300,
                            child: GridView.count(
                              crossAxisCount: 5,
                              childAspectRatio: 0.9,
                              padding: EdgeInsets.zero,
                              physics: NeverScrollableScrollPhysics(),
                              children: _collectDApps!.map((dapp) {
                                return GestureDetector(
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ClipRRect(
                                          child: Container(
                                            width: 40,
                                            height: 40,
                                            padding: EdgeInsets.all(4),
                                            child: CachedNetworkImage(
                                              width: 40,
                                              height: 40,
                                              imageUrl: dapp?.image ?? "",
                                              placeholder: (context, url) => Image.asset("images/icon_dapp_default.png"),
                                              errorWidget: (context, url, error) => Image.asset("images/icon_dapp_default.png"),
                                            ),
                                            color: ColorHolder.text.withAlpha(25),
                                          ),
                                          borderRadius: BorderRadius.circular(50),
                                        ),
                                        // Image.network(dapp?.image ?? "",width: 30,height: 30,),

                                        Container(height: 6,),

                                        Text(dapp?.name ?? "",style: TextStyle(fontSize: 12),maxLines: 1,overflow: TextOverflow.ellipsis,),

                                      ],
                                    ),
                                  ),
                                  onTap: () async {
                                    await Navigator.of(context!).pushNamed("dapp_browser",arguments: {"url":dapp?.url,"title":dapp?.name,"dapp":dapp});
                                    _DApps = Global.profile.latestDApps;
                                    if(_DApps != null && _DApps!.length > 0){
                                      _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                    }
                                    setState(() {
                                      _collectDApps = Global.profile.collectDApps;

                                      if(_collectDApps != null && _collectDApps!.length > 0){
                                        _collectDApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                      }
                                    });
                                    setState(() {});
                                  },
                                );
                              }).toList(),
                            ),
                          ),
                        if((_collectDApps?.length == 0 || _collectDApps == null) && dappsShowActive == 1)
                          Container(
                            padding: EdgeInsets.only(top: 50),
                            child: Column(
                              children: [
                                Image.asset('images/img_no_data.png',width: 100,height: 100,),
                                SizedBox(height: 30,),
                                Text(LanguageLocalizations.of(context).none_data,style: TextStyle(color: ColorStyle.subTextColor),)
                              ],
                            ),
                          ),
                        if(dappsShowActive == 2)
                          Container(
                            height: 300,
                            child: GridView.count(
                              crossAxisCount: 5,
                              childAspectRatio: 0.9,
                              padding: EdgeInsets.zero,
                              physics: NeverScrollableScrollPhysics(),
                              children: [
                                GestureDetector(
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ClipRRect(
                                          child: Container(
                                            width: 40,
                                            height: 40,
                                            padding: EdgeInsets.all(4),
                                            child: CachedNetworkImage(
                                              width: 40,
                                              height: 40,
                                              imageUrl: "https://dappso.com/favicon.ico",
                                              placeholder: (context, url) => Image.asset("images/icon_dapp_default.png"),
                                              errorWidget: (context, url, error) => Image.asset("images/icon_dapp_default.png"),
                                            ),
                                            color: ColorHolder.text.withAlpha(25),
                                          ),
                                          borderRadius: BorderRadius.circular(50),
                                        ),
                                        // Image.network(dapp?.image ?? "",width: 30,height: 30,),

                                        Container(height: 6,),

                                        Text("Dappso",style: TextStyle(fontSize: 12),maxLines: 1,overflow: TextOverflow.ellipsis,),

                                      ],
                                    ),
                                  ),
                                  onTap: () async {

                                    String url = 'https://dappso.com';
                                    if(Global.profile.locale == 'zh-CN'){
                                      url = 'https://dappso.com/?locale=zh_cn';
                                    }
                                    await Navigator.of(context!).pushNamed("dapp_browser",arguments: {"url":url,"title":'Dappso'});


                                    _DApps = Global.profile.latestDApps;
                                    if(_DApps != null && _DApps!.length > 0){
                                      _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                    }
                                    setState(() {
                                      _collectDApps = Global.profile.collectDApps;

                                      if(_collectDApps != null && _collectDApps!.length > 0){
                                        _collectDApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                      }
                                    });
                                    setState(() {});
                                  },
                                )
                              ]
                            ),
                          ),

                      ],
                    ),
                    if(user?.account?.type == "1" || user?.network?.isSupportDApp() == false) BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(color: ColorStyle.white.withAlpha(100),),
                    ),
                    if(user?.account?.type == "1"|| user?.network?.isSupportDApp() == false) Align(
                      child: Text(LanguageLocalizations.of(context).cannot_access),
                    )
                  ],
                ),
              ),
            ),
          );
        }
    );

  }


  void toBrowser(DApp? dapp) async {
    await Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":dapp?.url,"title":dapp?.name,"dapp":dapp});
    setState(() {
      _collectDApps = Global.profile.collectDApps;
      if(_collectDApps != null && _collectDApps!.length > 0){
        _collectDApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
      }
    });
  }

  Widget _createDAppsView(List<DApp?>? list,String hintText){
    if(list != null && list.length > 5){
      list = list.sublist(0,5).toList();
    }
    return Container(
      height: 120,
      margin: EdgeInsets.only(left: 15,right: 15),
      alignment: Alignment.center,
      child: list != null && list.length > 0 ? Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: list.map((e){
          int index = list!.indexOf(e);
          if(index > 4)return Container();
          return GestureDetector(
            child: Container(
              width: (MediaQuery.of(context).size.width - 30) / 5,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    child: CachedNetworkImage(
                      fit: BoxFit.cover,
                      width: 40,
                      height: 40,
                      imageUrl: e?.image ?? "",
                      placeholder: (context, url) => Image.asset("images/icon_dapp_default.png"),
                      errorWidget: (context, url, error) => Image.asset("images/icon_dapp_default.png"),
                    ),
                    borderRadius: BorderRadius.circular(5),
                  ),

                  Container(height: 5,),
                  Text(e?.name ?? "",style: TextStyle(fontSize: 11),maxLines: 1,),

                ],
              ),
            ),
            onTap: (){
              toBrowser(e);
            },
          );
        }).toList(),
      ) : Container(
        child: Column(
          children: [
            Image.asset("images/icon_no_collect.png"),
            Text(hintText)
          ],
        ),
      ),
    );
  }

  Future<void> getPageData() async {
    try{
      var result = await Api(context).dappInfo(Global.profile.currentAccount?.address);

      setState(() {
        if(result["bannerList"] != null){
          (result["bannerList"] as List).forEach((element) {
            _bannerList.add(element);
          });
        }
        _chainList = result["chainList"];
        _categoryList = result["typeList"];
        _chainList.forEach((element) {
          if(element["chainNum"] == Global.profile.currentNetwork?.chainNum){
            chainIndex = _chainList.indexOf(element);
          }
        });
        _categoryList.insert(0, _chainList[chainIndex]);
        categoryIndex = 0;
        chainName = _chainList[chainIndex]["shortName"];
        setCategoryData();
      });
    }catch(e){
    }

  }

  void refreshPage() async {
    setState(() {
      _collectDApps = Global.profile.collectDApps;

      if(_collectDApps != null && _collectDApps!.length > 0){
        _collectDApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
      }
    });

    if(_chainList.length > 0){
      _chainList.forEach((element) {
        if(element["chainNum"] == Global.profile.currentNetwork?.chainNum){
          chainIndex = _chainList.indexOf(element);
        }
      });
      _categoryList[0] = _chainList[chainIndex];
      categoryIndex = 0;
      chainName = _chainList[chainIndex]["shortName"];
      setCategoryData();
    }
    FocusScope.of(context!).requestFocus(_blankNode);
  }

  void setCategoryData(){
    var list = _categoryList[0]["list"] as List;
    _categoryList.forEach((element) {
      if(element["typeId"] != null){
        element["list"] = [];
      }
    });
    list.forEach((element) {
      print(element);
      _categoryList.forEach((e) {
        var types = element["typeIds"].toString().split(",");
        if(e["typeId"] != null && types.contains(e["typeId"].toString())){
          (e["list"] as List).add(element);
        }
      });
    });
    print(_categoryList[1]);
    print(_categoryList[2]);
    setState(() {

    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);

    _collectDApps = Global.profile.collectDApps;
    if(_collectDApps != null && _collectDApps!.length > 0){
      _collectDApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
    }
    setState(() {});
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
