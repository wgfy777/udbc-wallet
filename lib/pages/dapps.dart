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
import '../common/bottom_sheet.dart';
import '../common/dapp_service.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../models/dapp.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/smart_text_field.dart';


class DAPPsScreen extends StatefulWidget {

  _DAPPsScreenState? DAPPsScreenState;

  @override
  State createState() => DAPPsScreenState = _DAPPsScreenState();

  void refresh(){
    DAPPsScreenState?.refreshPage();
  }

}

class _DAPPsScreenState extends State with RouteAware, WidgetsBindingObserver,AutomaticKeepAliveClientMixin,TickerProviderStateMixin   {

  TextEditingController _searchTextEditingController = TextEditingController();
  SwiperController _pageSwiperController = SwiperController();
  FocusNode _blankNode = FocusNode();
  String? searchText;
  List<dynamic> _bannerList = [];
  List<DApp?>? _collectDApps;
  List<DApp?>? _latestDApps;
  List<dynamic> _chainList = [];
  List<dynamic> _categoryList = [];
  List<dynamic> _categoryItemList = [];
  int chainIndex = 0;
  int categoryIndex = 0;
  String? chainName;
  PopupMenu? menu;
  GlobalKey menuKey = GlobalKey();
  GlobalKey flexibleSpaceKey = GlobalKey();
  double flexibleSpaceHeight = 334;
  List<dynamic> nodeList = [];


  List<DApp?>? _DApps = Global.profile.latestDApps;

  @override
  void initState() {
    super.initState();
    _collectDApps = Global.profile.collectDApps;
    _latestDApps = Global.profile.latestDApps;
    getNodeList();
    if(_DApps != null && _DApps!.length > 0){
      _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
    }
    if(Platform.isAndroid || Platform.isIOS){
      // if(_collectDApps == null){
      //   Global.profile.collectDApps = [];
      //   DApp dapp = DApp();
      //   dapp.name = "AET WORLD";
      //   dapp.image = "https://i.postimg.cc/DZnyLq0v/AET-Logo.png";
      //   dapp.url = "https://aetworld.cc/";
      //   Global.profile.collectDApps?.add(dapp);
      //   Global.saveProfile();
      //   _collectDApps = Global.profile.collectDApps;
      // }

    }
    if(Platform.isAndroid || Platform.isIOS){
      getPageData();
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
            backgroundColor: ColorStyle.white,
            body: GestureDetector(
              onTap: (){
                FocusScope.of(context!).requestFocus(_blankNode);
              },
              child: Stack(
                children: [

                  Container(
                      width: double.infinity,
                      height: double.infinity,
                      child: NestedScrollView(
                        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
                          return [
                            SliverAppBar(
                              automaticallyImplyLeading: false,
                              pinned: true,
                              floating: true,
                              expandedHeight: (MediaQuery.of(context).size.width - 30) / 3.4 + 100 + MediaQuery.of(context).padding.top + 50,
                              backgroundColor: ColorStyle.white,
                              elevation: 0,
                              flexibleSpace: Material(
                                color: ColorStyle.white,
                                child: FlexibleSpaceBar(
                                  collapseMode: CollapseMode.pin,
                                  background: Container(
                                    // color: Colors.red,
                                    child: Column(
                                      key: flexibleSpaceKey,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(height: MediaQuery.of(context).padding.top,),
                                        Container(
                                          margin: EdgeInsets.all(Constant.pagePadding),
                                          child: Column(
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    child: Text("DApp",style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),),
                                                  ),
                                                  Expanded(child: Container()),

                                                  // Container(width: 10,),

                                                  // GestureDetector(
                                                  //   child: Image.asset("images/icon_me.png",color: ColorStyle.white),
                                                  //   onTap: (){
                                                  //     Navigator.of(context!).pushNamed("settings");
                                                  //   },
                                                  // ),
                                                  // 切换链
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
                                                          NetworkIcon(user?.network,width: 24,height: 24),
                                                          Container(width: 6,),
                                                          GestureDetector(
                                                            child: Row(
                                                              children: [
                                                                Container(
                                                                  width: 10,
                                                                  height: 10,
                                                                  decoration: BoxDecoration(
                                                                      color: getNodeSpeedColor(user?.network?.currentNode!= null ? user?.network?.currentNode["status"] - 1 : 3),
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
                                                  // Container(width: 10,),
                                                  // // 节点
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
                                                  //                 color: getNodeSpeedColor(user?.network?.currentNode!= null ? user?.network?.currentNode["status"] - 1 : 3),
                                                  //                 borderRadius: BorderRadius.circular(10),
                                                  //                 border: Border.all(width: 1,color: ColorStyle.white)
                                                  //             ),
                                                  //           ),
                                                  //         ),
                                                  //         SizedBox(width: 5,),
                                                  //         if(Global.profile.currentNetwork != null && Global.profile.currentNetwork!.currentNode != null) Text(Global.profile.currentNetwork!.currentNode['delayTime'].toString() + ' ms',style: TextStyle(fontSize: 12),),
                                                  //         if(Global.profile.currentNetwork == null || Global.profile.currentNetwork!.currentNode == null) Text('-- ms',style: TextStyle(fontSize: 12),),
                                                  //       ],
                                                  //     ),
                                                  //   ),
                                                  //   onTap: () async {
                                                  //     showSelectNode(context,nodeList,onSelect: (value){
                                                  //       setState(() {
                                                  //         user?.network?.currentNode = value;
                                                  //         Global.profile.currentNetwork?.rpcUrl = value["rpcUrl"];
                                                  //         Global.profile.currentNetwork?.currentNode = value;
                                                  //       });
                                                  //       getCoinsBalance();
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
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          margin: EdgeInsets.only(left: Constant.pagePadding,right: Constant.pagePadding,bottom: Constant.pagePadding),
                                          child: GestureDetector(
                                            child: Container(
                                              child: Row(
                                                children: [
                                                  GestureDetector(
                                                    child: Image.asset("images/icon_search.png",color: ColorStyle.black,),
                                                    onTap: () async {
                                                    },
                                                  ),
                                                  Container(width: 10,),
                                                  Expanded(
                                                    child: SmartTextField(
                                                      hintText: LanguageLocalizations.of(context).search_dapp_or_url,
                                                      hideLine: true,
                                                      enabled: false,
                                                      controller: _searchTextEditingController,
                                                      textInputType: TextInputType.streetAddress,
                                                      textInputAction: TextInputAction.newline,
                                                      onSubmitted: (value) async {
                                                        if(value != null && value.isNotEmpty){
                                                          if(searchText?.startsWith("http") != true){
                                                            searchText = "https://${searchText}";
                                                          }
                                                          await Navigator.of(context!).pushNamed("dapp_browser",arguments: {"url":searchText});
                                                          refreshPage();
                                                        }
                                                      },
                                                      onChanged: (value){
                                                        searchText = value;
                                                      },
                                                    ),
                                                  ),
                                                  Container(width: 20,),
                                                  GestureDetector(
                                                    child: Image.asset("images/icon_scan.png",color: ColorStyle.black,),
                                                    onTap: () async {
                                                      var result = await Navigator.of(context!).pushNamed("scan");
                                                      if(result != null){
                                                        setState(() async {

                                                          await Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":result});
                                                          _DApps = Global.profile.latestDApps;
                                                          if(_DApps != null && _DApps!.length > 0){
                                                            _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                                          }
                                                          setState(() {});
                                                          // searchText = result.toString();
                                                          // _searchTextEditingController.text = searchText!;
                                                        });
                                                      }
                                                    },
                                                  )
                                                ],
                                              ),
                                              decoration: BoxDecoration(
                                                  color: ColorStyle.pageBackgroundColor,
                                                  borderRadius: BorderRadius.circular(50),
                                                  border: Border.all(width: 1,color: Color(0x26000000))
                                              ),
                                              padding: EdgeInsets.only(left: 15,right: 15),
                                            ),
                                            onTap: () async{
                                              await Navigator.of(context!).pushNamed("dapp_history",arguments: {});
                                              refreshPage();
                                            },
                                          ),
                                        ),
                                        if(_bannerList.length > 0) Container(
                                          width: MediaQuery.of(context).size.width - 30,
                                          height: (MediaQuery.of(context).size.width - 30) / 3.4,
                                          margin: EdgeInsets.only(top: 0,bottom: 0,left: 15,right: 15),
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(15),
                                              color: ColorStyle.gray
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(15),
                                            child: Swiper(
                                              itemBuilder: (BuildContext context,int index){
                                                var item = _bannerList[index];
                                                return Container(
                                                  child: GestureDetector(
                                                    child: CachedNetworkImage(
                                                      fit: BoxFit.cover,
                                                      width: double.infinity,
                                                      height: double.infinity,
                                                      imageUrl: item["image"],
                                                      placeholder: (context, url) => Container(color: ColorStyle.themeDarkColor,),
                                                      errorWidget: (context, url, error) => Container(color: ColorStyle.themeDarkColor,),
                                                    ),
                                                    onTap: () async {
                                                      if(!TextUtils.isEmpty(item["url"])){
                                                        await Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":item["url"],"title":item["name"],"image":item["image"]});
                                                        refreshPage();
                                                      }
                                                    },
                                                  ),
                                                );
                                              },
                                              itemCount: _bannerList.length,
                                              autoplay: _bannerList.length > 1,
                                              pagination: SwiperPagination(
                                                  builder: DotSwiperPaginationBuilder(
                                                    color: ColorStyle.hintTextColor.withAlpha(100),
                                                    activeColor: ColorStyle.themeLightColor,
                                                  )
                                              ),
                                              onIndexChanged: (value){

                                              },
                                            ),
                                          ),
                                        ),
                                        // Container(height: 10,),
                                        // if(Platform.isAndroid || Platform.isIOS) Row(
                                        //   children: [
                                        //     Container(width: 15,),
                                        //     Text(LanguageLocalizations.of(context).collect,style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),),
                                        //     Expanded(child: Container()),
                                        //     GestureDetector(
                                        //       onTap: ()async {
                                        //         await Navigator.of(context!).pushNamed("dapp_list",arguments: {"list":_collectDApps});
                                        //         refreshPage();
                                        //       },
                                        //       child: Container(
                                        //         padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                                        //         child: Row(
                                        //           children: [
                                        //             Text(LanguageLocalizations.of(context).view_all,style: TextStyle(color: ColorStyle.themeColor),),
                                        //           ],
                                        //         ),
                                        //       ),
                                        //     )
                                        //   ],
                                        // ),
                                        // if(Platform.isAndroid || Platform.isIOS) _createDAppsView(_collectDApps,LanguageLocalizations.of(context).not_collected),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              bottom: PreferredSize(
                                preferredSize: Size.fromHeight(48),
                                child: Container(
                                  padding: EdgeInsets.only(left: 15,right: 15),
                                  decoration: BoxDecoration(
                                    color: ColorStyle.pageBackgroundColor,
                                      border: Border(bottom: BorderSide(color: ColorStyle.lineColor,width: 1))
                                    // borderRadius: BorderRadius.only(topLeft: Radius.circular(10),topRight: Radius.circular(10))
                                  ),
                                  child: Row(
                                    children: _categoryList.map((e){
                                      return Container(
                                        padding: EdgeInsets.only(right: 18),
                                          child: GestureDetector(
                                            child: Container(
                                              padding: EdgeInsets.fromLTRB(0, 8, 0, 0),
                                              alignment: Alignment.bottomCenter,
                                              decoration: BoxDecoration(
                                                color: ColorStyle.pageBackgroundColor,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  // if(_categoryList.indexOf(e)  == 0) DropdownButtonHideUnderline(
                                                  //   child: DropdownButton2<String>(
                                                  //     isExpanded: false,
                                                  //     dropdownStyleData: DropdownStyleData(
                                                  //       width: 200,
                                                  //       decoration: BoxDecoration(
                                                  //         borderRadius: BorderRadius.circular(10),
                                                  //         color: ColorStyle.cardBackgroundColor
                                                  //       ),
                                                  //     ),
                                                  //     style: TextStyle(color: ColorStyle.black),
                                                  //     iconStyleData: IconStyleData(
                                                  //       iconEnabledColor: ColorStyle.themeColor,
                                                  //     ),
                                                  //     customButton: Container(
                                                  //       child: Row(
                                                  //         crossAxisAlignment: CrossAxisAlignment.center,
                                                  //         mainAxisAlignment: MainAxisAlignment.center,
                                                  //         children: [
                                                  //           Text(chainName ?? "",maxLines: 1,style: TextStyle(fontSize: 16,color: ColorStyle.white,fontWeight: _categoryList.indexOf(e) == categoryIndex ? FontWeight.bold : FontWeight.normal),),
                                                  //           Icon(Icons.arrow_drop_down,),
                                                  //         ],
                                                  //       ),
                                                  //     ),
                                                  //     items: _chainList.map((e) {
                                                  //       return DropdownMenuItem<String>(
                                                  //         value: e["shortName"],
                                                  //         child: Text(e["shortName"],style: TextStyle(fontSize: 15),),
                                                  //       );
                                                  //     }).toList(),
                                                  //     onChanged: (String? value) {
                                                  //       setState(() {
                                                  //         chainName = value;
                                                  //         categoryIndex = 0;
                                                  //         _pageSwiperController.move(categoryIndex);
                                                  //         _chainList.forEach((element) {
                                                  //           if(element["shortName"] == value){
                                                  //             _categoryList[0] = element;
                                                  //           }
                                                  //         });
                                                  //         setCategoryData();
                                                  //       });
                                                  //     },
                                                  //     value: chainName,
                                                  //     buttonStyleData: const ButtonStyleData(
                                                  //       padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                                                  //       height: 40,
                                                  //       width: 200,
                                                  //     ),
                                                  //     menuItemStyleData: const MenuItemStyleData(
                                                  //       height: 40,
                                                  //     ),
                                                  //   ),
                                                  // ),
                                                  // if(_categoryList.indexOf(e)  != 0) Text(e["name"],style: TextStyle(fontSize: 16,fontWeight: _categoryList.indexOf(e) == categoryIndex ? FontWeight.bold : FontWeight.normal)),
                                                  if(_categoryList.indexOf(e)  == 0) Text(LanguageLocalizations.of(context).all,style: TextStyle(fontSize: 16,color: _categoryList.indexOf(e) == categoryIndex ? Colors.black : ColorStyle.subLightTextColor)),
                                                  if(_categoryList.indexOf(e)  != 0) Text(e["name"],style: TextStyle(fontSize: 16,color: _categoryList.indexOf(e) == categoryIndex ? Colors.black : ColorStyle.subLightTextColor)),
                                                  Container(height: 10,),
                                                  Container(width: 34,height: 2,color: _categoryList.indexOf(e) == categoryIndex ? ColorStyle.black : ColorStyle.pageBackgroundColor,)
                                                ],
                                              ),
                                            ),
                                            onTap: (){
                                              setState(() {
                                                categoryIndex = _categoryList.indexOf(e);
                                                // _pageSwiperController.index = categoryIndex;
                                                _pageSwiperController.move(categoryIndex);
                                                // _groupItemList = e["list"];
                                                // _groupItemList = ["",""];
                                              });
                                            },
                                          )
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            )
                          ];
                        },
                        body: Column(
                          children: [
                            if(_categoryList.length > 0) Expanded(
                                child: Swiper(
                                  controller: _pageSwiperController,
                                  itemCount: _categoryList.length,
                                  onIndexChanged: (index){
                                    setState(() {
                                      categoryIndex = index;
                                    });
                                  },
                                  autoplay: false,
                                  loop: false,
                                  duration: 1,
                                  itemBuilder: (BuildContext context,int index){
                                    var item = _categoryList[index];
                                    var list = item["list"] as List;
                                    return list.length > 0 ? ListView.builder(
                                        itemCount: list.length,
                                        padding: EdgeInsets.zero,
                                        itemBuilder: (context,index){
                                          var item = list[index];
                                          return SmartButton(
                                            height: 65,
                                            child: Container(
                                              height: 65,
                                              width: double.infinity,
                                              padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                                              decoration: BoxDecoration(
                                                  // border: Border(bottom: BorderSide(color: ColorStyle.lineColor,width: 1))
                                              ),
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Row(
                                                    mainAxisSize: MainAxisSize.max,
                                                    children: [
                                                      ClipRRect(
                                                        child: CachedNetworkImage(
                                                          fit: BoxFit.cover,
                                                          width: 40,
                                                          height: 40,
                                                          imageUrl: item["image"],
                                                          placeholder: (context, url) => Container(color: ColorStyle.gray,),
                                                          errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
                                                        ),
                                                        borderRadius: BorderRadius.circular(5),
                                                      ),

                                                      Container(width: 15,),

                                                      Expanded(
                                                        child: Column(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Text(item["name"],style: TextStyle(fontSize: 15),),
                                                                // SizedBox(width: 4,),
                                                                // if(item["chainImages"] != null) Stack(
                                                                //   children: (item["chainImages"] as List).map((e) {
                                                                //     return Align(
                                                                //       alignment: Alignment.centerRight,
                                                                //       child: Container(
                                                                //         margin: EdgeInsets.only(left: (item["chainImages"] as List).indexOf(e) * 15),
                                                                //         child: CachedNetworkImage(
                                                                //             width: 20,
                                                                //             height: 20,
                                                                //             imageUrl: e
                                                                //         ),
                                                                //       ),
                                                                //     );
                                                                //   }).toList(),
                                                                // )
                                                              ],
                                                            ),
                                                            SizedBox(height: 4,),
                                                            Row(
                                                              children: [
                                                                Text(item["remark"],style: Constant.subText,maxLines: 1,overflow: TextOverflow.ellipsis,textAlign: TextAlign.left,),
                                                              ],
                                                            )
                                                          ],
                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                        )
                                                      ),

                                                      Container(width: 15,),




                                                    ],
                                                  ),
                                                ],
                                              )
                                            ),
                                            onPressed: () async {
                                              toBrowser(DApp.fromJson(item));
                                            },
                                          );
                                        }
                                    ) : EmptyDataView(context!);
                                  },
                                )
                            )

                          ],
                        ),
                      )
                  ),
                  if(user?.account?.type == "1" || user?.network?.isSupportDApp() == false) BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(color: ColorStyle.white.withAlpha(100),),
                  ),
                  if(user?.account?.type == "1"|| user?.network?.isSupportDApp() == false) Align(
                    child: Align(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.asset("images/img_cant.png",width: 50,height: 50,),
                          SizedBox(height: 20,),
                          Text(LanguageLocalizations.of(context).observe_cant_use_dapp)
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          );
        }
    );

  }

  void selectNetworkAndNode(){
    showSelectNetworkAndNode(context,nodeList, onSelect: (value) async {
      Provider.of<UserModel>(context, listen: false).network = value;
      Global.saveProfile();
      await getNodeList();
      getPageData();
      DappService.reload();

    }, onSelectNode: (value) async {
      setState(() {
        Provider.of<UserModel>(context, listen: false).network?.currentNode = value;
        Global.profile.currentNetwork?.rpcUrl = value["rpcUrl"];
        Global.profile.currentNetwork?.currentNode = value;
      });
      Global.saveProfile();
    });
  }


  void toBrowser(DApp? dapp) async {
    await Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":dapp?.url,"title":dapp?.name,"dapp":dapp});
    refreshPage();
    setState(() {
      _collectDApps = Global.profile.collectDApps;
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
    if(Global.profile.dappCategoryList != null){
      setState(() {
        _categoryList = Global.profile.dappCategoryList!;
      });
    }

    try{
      if(Global.profile.dappBannerList != null){
        setState(() {
          _bannerList = Global.profile.dappBannerList!;
        });
      }
      var result = await Api(context).dappInfo(Global.profile.currentAccount?.address);

      setState(() {
        if(result["bannerList"] != null){
          _bannerList.clear();
          (result["bannerList"] as List).forEach((element) {
            _bannerList.add(element);
          });
        }
        Global.profile.dappBannerList = _bannerList;
        _chainList = result["chainList"];
        _categoryList = result["typeList"];
        _chainList.forEach((element) {
          if(element["chainNum"] == Global.profile.currentNetwork?.chainNum){
            chainIndex = _chainList.indexOf(element);
          }
        });
        _categoryList.insert(0, _chainList[chainIndex]);
        // categoryIndex = 0;
        chainName = _chainList[chainIndex]["shortName"];
        setCategoryData();
      });
    }catch(e){
    }

  }

  void refreshPage() async {
    getPageData();
    // setState(() {
    //   _collectDApps = Global.profile.collectDApps;
    // });
    // if(_chainList.length > 0){
    //   _chainList.forEach((element) {
    //     if(element["chainNum"] == Global.profile.currentNetwork?.chainNum){
    //       chainIndex = _chainList.indexOf(element);
    //     }
    //   });
    //   _categoryList[0] = _chainList[chainIndex];
    //   categoryIndex = 0;
    //   chainName = _chainList[chainIndex]["shortName"];
    //   // setCategoryData();
    // }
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
    Global.profile.dappCategoryList = _categoryList;
    // print(_categoryList[1]);
    // print(_categoryList[2]);
    setState(() {

    });
  }


  void selectAccount(){
    showSelectAccount( context, onSelect: (value) async {
      // print("selectAccount:"+ value!.getAddress()!);
      await DBManager.saveAccount(value);
      Provider.of<UserModel>(context, listen: false).account = value;
      WebSocketManager.login(context);
      DappService.reload();
      // await getCoins();
    });
  }

  void selectNetwork(){
    showSelectNetwork(context, onSelect: (value) async {
      Provider.of<UserModel>(context, listen: false).network = value;
      Global.saveProfile();
      await getNodeList();
      // refreshPage();
      getPageData();
      DappService.reload();
    });
  }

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);

    _collectDApps = Global.profile.collectDApps;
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
