import 'dart:async';
import 'dart:convert';
import 'package:FlutterProject/common/dapp_service.dart';
import 'package:FlutterProject/common/encrypt_utils.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/coin.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:FlutterProject/models/nft.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:popup_menu/popup_menu.dart';
import 'package:provider/provider.dart';
import 'package:flutter/widgets.dart';

import '../common/api.dart';
import '../common/bottom_sheet.dart';
import '../common/db_manager.dart';
import '../common/local_notification.dart';
import '../common/style/common_style.dart';
import '../common/websocket_manager.dart';
import '../models/account.dart';
import '../models/transfer_record.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/push/firebase_push.dart';
import '../widgets/smart_text_field.dart';


class InformationScreen extends StatefulWidget {

  _InformationScreenState walletScreenState = _InformationScreenState();

  @override
  State createState() => walletScreenState;

}

class _InformationScreenState extends State with RouteAware, WidgetsBindingObserver,AutomaticKeepAliveClientMixin,TickerProviderStateMixin   {

  TextEditingController _searchTextEditingController = TextEditingController();
  FocusNode _blankNode = FocusNode();
  String? searchText;
  GlobalKey flexibleSpaceKey = GlobalKey();
  double flexibleSpaceHeight = 70;
  List<dynamic> _bannerList = [];
  List<dynamic> _newsList = [];
  List<dynamic> _noticeList = [];
  bool _showAsset = true;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      var renderBox = flexibleSpaceKey.currentContext?.findRenderObject() as RenderBox;
      if(renderBox != null){
        setState(() {
          flexibleSpaceHeight = renderBox.size.height - 48;
        });
      }
    });
    _loadPageData();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserModel>(
        builder: (BuildContext? context, UserModel? user, Widget? child) {
          return Scaffold(
            backgroundColor: ColorHolder.background,
            body: GestureDetector(
              onTap: (){
                FocusScope.of(context!).requestFocus(_blankNode);
              },
              child: Column(
                children: [
                  Container(height: 32,),
                  Expanded(
                      child: RefreshIndicator(
                        color: ColorHolder.theme,
                        onRefresh: () async {
                          await _loadPageData();
                        },
                        child:  ListView.builder(
                            itemCount: 1,
                            padding: EdgeInsets.zero,
                            itemBuilder: (context,index){
                              return Column(
                                children: [
                                  Container(
                                    margin: EdgeInsets.all(Constant.pagePadding),
                                    child: GestureDetector(
                                      child: Container(
                                        decoration: BoxDecoration(
                                            color: ColorHolder.card,
                                            borderRadius: BorderRadius.circular(50)
                                        ),
                                        child: Row(
                                          children: [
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
                                                  }
                                                },
                                                onChanged: (value){
                                                  searchText = value;
                                                },
                                              ),
                                            ),
                                            Container(width: 20,),
                                            GestureDetector(
                                              child: Image.asset("images/icon_scan.png"),
                                              onTap: () async {
                                                var result = await Navigator.of(context!).pushNamed("scan");
                                                if(result != null){
                                                  setState(() {
                                                    searchText = result.toString();
                                                    _searchTextEditingController.text = searchText!;
                                                  });
                                                }
                                              },
                                            )
                                          ],
                                        ),
                                        padding: EdgeInsets.only(left: 15,right: 15),
                                      ),
                                      onTap: () async{
                                        await Navigator.of(context!).pushNamed("dapp_history",arguments: {});
                                      },
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                        color: ColorHolder.background,
                                        borderRadius: BorderRadius.only(topLeft: Radius.circular(10),topRight: Radius.circular(10))
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(LanguageLocalizations.of(context).total_asset_valuation),
                                            Container(width: 8,),
                                            GestureDetector(
                                              child: Image.asset(_showAsset ? "images/icon_eye_close.png" : "images/icon_eye_open.png",width: 16,color: ColorHolder.icon,),
                                              onTap: (){
                                                setState(() {
                                                  _showAsset = !_showAsset;
                                                });
                                              },
                                            )
                                          ],
                                        ),
                                        Container(height: 10,),
                                        Text(_showAsset ? (user?.account?.balance ?? "") : TextUtils.copyToLength((user?.account?.balance ?? "0").length -1, "*")  ,style: TextStyle(fontSize: 28,fontWeight: FontWeight.bold),),
                                        // Text("+15.3562（+23.32%）",style: TextStyle(color: Colors.green),),
                                        Container(height: 25,),
                                        Row(
                                          children: [

                                            topTabItem("images/icon_scan.png", LanguageLocalizations.of(context).scan_code, () async {
                                              toScanQRCode(context!);
                                            }),
                                            topTabItem("images/icon_transfer_out.png", LanguageLocalizations.of(context).transfer_account, () async {
                                              await Navigator.of(context!).pushNamed("transfer_account_operation");
                                            }),
                                            topTabItem("images/icon_transfer_in.png", LanguageLocalizations.of(context).payment, () {
                                              Navigator.of(context!).pushNamed("collection_address");
                                            },color: ColorStyle.themeColor),

                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    child: Container(
                                      color: ColorHolder.background,
                                      margin: EdgeInsets.only(top: 5,bottom: 5),
                                      padding: EdgeInsets.only(top: 10,bottom: 10,left: 15,right: 10),
                                      child: Row(
                                        children: [
                                          Image.asset("images/icon_notice.png"),
                                          Expanded(child: Container(
                                            margin: EdgeInsets.fromLTRB(10, 0, 10, 0),
                                            child: Text(_noticeList.isNotEmpty ? _noticeList[0]["title"] : "",maxLines: 1,),
                                          )),
                                          Icon(Icons.navigate_next,color: ColorStyle.subTextColor,),
                                        ],
                                      ),
                                    ),
                                    onTap: () async {
                                      await Navigator.of(context).pushNamed("system_notices");
                                    },
                                  ),
                                  Container(
                                    color: ColorStyle.pageBackgroundColor,
                                    padding: EdgeInsets.all(15),
                                    width: double.infinity,
                                    height: (MediaQuery.of(context).size.width - 30) * 0.29 + 30,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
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
                                  Container(
                                    color: ColorStyle.pageBackgroundColor,
                                    margin: EdgeInsets.only(top: 5,bottom: 5),
                                    padding: EdgeInsets.all(15),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(LanguageLocalizations.of(context).hot_news,style: TextStyle(fontWeight: FontWeight.bold),),
                                        Container(height: 10,),
                                        Container(
                                          margin: EdgeInsets.only(top: 5,bottom: 5),
                                          child: ListView.builder(
                                              itemCount: _newsList.length,
                                              padding: EdgeInsets.zero,
                                              physics: NeverScrollableScrollPhysics(),
                                              shrinkWrap: true,
                                              itemBuilder: (context,index){
                                                var item = _newsList[index];
                                                return GestureDetector(
                                                  child: Container(
                                                    padding: EdgeInsets.only(top: 10,bottom: 10),
                                                    decoration: BoxDecoration(
                                                      color: ColorStyle.pageBackgroundColor,
                                                    ),
                                                    child: Column(
                                                      mainAxisSize: MainAxisSize.min,
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(item["title"],overflow: TextOverflow.ellipsis,maxLines: 2,),
                                                        Container(height: 5,),
                                                        Text(timestampToYMDHM(item["createTime"]),style: Constant.subText,),
                                                      ],
                                                    ),
                                                  ),
                                                  onTap: (){
                                                    Navigator.of(context).pushNamed("system_news_detail",arguments: {"id":item["newsId"]});
                                                  },
                                                );
                                              }
                                          ),
                                        ),
                                        SmartButton(
                                          height: 44,
                                          margin: EdgeInsets.only(top: 10),
                                          text: LanguageLocalizations.of(context).see_more,
                                          borderRadius: BorderRadius.circular(50),
                                          side: MaterialStateProperty.all(BorderSide(color: ColorStyle.lineColor),),
                                          onPressed: (){
                                            Navigator.of(context).pushNamed("system_news");
                                          },
                                        )
                                      ],
                                    ),
                                  ),

                                  Container(
                                    color: ColorStyle.pageBackgroundColor,
                                    margin: EdgeInsets.only(top: 5,bottom: 5),
                                    padding: EdgeInsets.all(15),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(LanguageLocalizations.of(context).cooperative_merchants,style: TextStyle(fontWeight: FontWeight.bold),),
                                        Container(
                                          margin: EdgeInsets.only(top: 15,bottom: 5),
                                          child: GridView.builder(
                                              itemCount: 6,
                                              padding: EdgeInsets.zero,
                                              shrinkWrap: true,
                                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4,childAspectRatio: 2.4,mainAxisSpacing: 10),
                                              itemBuilder: (context,index){
                                                return Image.asset("images/img_merchant.png");
                                              }
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                ],
                              );
                            }),
                      )
                  )
                ],
              ),
            ),
          );
        }
    );
  }


  Future<void> _loadPageData() async {

    try{

      var bannerListRequest = Api(context).bannerList(Global.profile.currentAccount?.getAddress(), "index");
      var newsListRequest = Api(context).getNewsList(Global.profile.currentAccount?.getAddress(), 1,3);
      var noticeListRequest = Api(context).getNoticeList(Global.profile.currentAccount?.getAddress(), 1,5);

      var bannerList = await bannerListRequest;
      var newsList = await newsListRequest;
      var noticeList = await noticeListRequest;

      setState(() {
        _bannerList = bannerList;
        _noticeList = noticeList["list"];
        _newsList = newsList["list"];
      });

    }catch(e){
      print(e);
    }

  }


  Widget topTabItem(String image,String title,GestureTapCallback onTap,{Color? color}){
    return Expanded(
        child: GestureDetector(
            child: Container(
              color: ColorHolder.background,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                        color: ColorHolder.buttonGray,
                        borderRadius: BorderRadius.circular(50)
                    ),
                    child: Image.asset(image,color: ColorHolder.icon,),
                  ),
                  Container(height: 6,),
                  Text(title,),
                ],
              ),
            ),
            onTap: onTap
        )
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
    _searchTextEditingController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;


}


