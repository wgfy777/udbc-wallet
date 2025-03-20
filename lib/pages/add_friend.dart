import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:uuid/uuid.dart';

import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/websocket_manager.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class AddFriendScreen extends StatefulWidget {

  @override
  State createState() => new _AddFriendScreenState();

}

class _AddFriendScreenState extends State<AddFriendScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  String imageUrl = "";
  String? searchText;
  List<String> _bannerList = [];
  List<dynamic> _groupList = [];
  List<dynamic> _groupItemList = [];
  int groupIndex = 0;


  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 100),(){
      getPageData();
    });
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 50,),

                Container(
                  padding: EdgeInsets.only(left: 15,right: 15),
                  child: Row(
                    children: [
                      Expanded(
                          child: Container(
                            child: SmartTextField(
                              hintText: LanguageLocalizations.of(context).enter_nickname_or_address,
                              hideLine: true,
                              textInputType: TextInputType.streetAddress,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (value){
                                if(value != null && value.isNotEmpty){
                                  Navigator.of(context).pushNamed("search_friend",arguments: {"text":searchText});
                                }
                              },
                              onChanged: (value){
                                searchText = value;
                              },
                            ),
                            decoration: BoxDecoration(
                              color: ColorHolder.card,
                              borderRadius: BorderRadius.circular(50)
                            ),
                            padding: EdgeInsets.only(left: 15,right: 15),
                          )
                      ),
                      GestureDetector(
                        onTap: (){
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: EdgeInsets.only(left: 20,right: 20),
                          child: Text(LanguageLocalizations.of(context).cancel,style: TextStyle(color: ColorHolder.text),),
                        ),
                      )
                    ],
                  ),
                ),


                // Container(
                //   width: MediaQuery.of(context).size.width - 30,
                //   height: (MediaQuery.of(context).size.width - 30) / 3.4,
                //   margin: EdgeInsets.only(top: 20,bottom: 10,left: 15,right: 15),
                //   decoration: BoxDecoration(
                //     borderRadius: BorderRadius.circular(15),
                //     color: ColorHolder.card
                //   ),
                //   child: ClipRRect(
                //     borderRadius: BorderRadius.circular(15),
                //     child: Swiper(
                //       itemBuilder: (BuildContext context,int index){
                //         return Container(
                //           child: CachedNetworkImage(
                //             fit: BoxFit.cover,
                //             width: double.infinity,
                //             height: double.infinity,
                //             imageUrl: _bannerList[index],
                //             placeholder: (context, url) => Container(color: ColorStyle.themeDarkColor,),
                //             errorWidget: (context, url, error) => Container(color: ColorStyle.themeDarkColor,),
                //           ),
                //         );
                //       },
                //       itemCount: _bannerList.length,
                //       autoplay: _bannerList.length > 1,
                //       pagination: SwiperPagination(
                //
                //       ),
                //       onIndexChanged: (value){
                //
                //       },
                //     ),
                //   ),
                // ),

                Container(height: 20,),

                Row(
                  children: _groupList.map((e){
                    return GestureDetector(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(15, 8, 15, 8),
                        margin: EdgeInsets.only(left: 15),
                        decoration: BoxDecoration(
                            color: _groupList.indexOf(e) == groupIndex ? ColorStyle.themeColor : ColorStyle.white,
                            borderRadius: BorderRadius.circular(10)
                        ),
                        child: Text(e["typeName"],style: TextStyle(color: _groupList.indexOf(e) == groupIndex ? ColorStyle.white : ColorStyle.black),),
                      ),
                      onTap: (){
                        setState(() {
                          groupIndex = _groupList.indexOf(e);
                          _groupItemList = e["list"];
                          // _groupItemList = ["",""];
                        });
                      },
                    );
                  }).toList(),
                ),

                Container(height: 5,),

                Expanded(
                    child: _groupItemList.length > 0 ? ListView.builder(
                        itemCount: _groupItemList.length,
                        padding: EdgeInsets.zero,
                        itemBuilder: (context,index){
                          var item = _groupItemList[index];
                          return Container(
                            height: 70,
                            width: double.infinity,
                            padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                            decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: ColorStyle.lineColor,width: 1))
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                ClipRRect(
                                  child: CachedNetworkImage(
                                    fit: BoxFit.cover,
                                    width: 40,
                                    height: 40,
                                    imageUrl: item["avatar"],
                                    placeholder: (context, url) => Container(color: ColorStyle.themeDarkColor,),
                                    errorWidget: (context, url, error) => Container(color: ColorStyle.themeDarkColor,),
                                  ),
                                  borderRadius: BorderRadius.circular(5),
                                ),

                                Container(width: 10,),

                                Expanded(
                                    child: Column(
                                      children: [
                                        Text(item["name"],style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18),),
                                        if(!TextUtils.isEmpty(item["des"]))Text(item["des"]),
                                      ],
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                    )
                                ),

                                MainButton(item["isJoin"] == 0 ? LanguageLocalizations.of(context).join : LanguageLocalizations.of(context).chat,
                                  borderRadius: BorderRadius.circular(50),
                                  height: 36,
                                  onTap: () async {
                                    Session? session = await DBManager.getSession(Global.profile.currentAccount!.address!, item["chatId"]);
                                    if(session == null){
                                      session = Session();
                                      try{
                                        session.name = item["name"];
                                        session.avatar = item["avatar"];
                                        session.contact = item["ownerAddress"];
                                        session.owner = Global.profile.currentAccount?.address;
                                        session.lastMessage = "";
                                        session.chatId = item["chatId"];
                                        session.memberNumber = item["joinNum"];
                                        session.type = 1;
                                        session.time = DateTime.now().millisecondsSinceEpoch;
                                        await DBManager.saveSessionObject(session);
                                      }catch(e){

                                      }
                                    }
                                    if(item["isJoin"] == 0){
                                      try{
                                        showLoading(context);
                                        var chatId = await Api(context).chatJoin(Global.profile.currentAccount?.address,chatType: 1,toAddress:  item["address"],chatId:  item["chatId"]);
                                        session.chatId = item["chatId"];
                                        await DBManager.saveSessionObject(session);
                                        Navigator.of(context).pop();
                                      }catch(e){
                                        Navigator.of(context).pop();
                                      }
                                    }
                                    WebSocketManager.sendSessionNotification(session);
                                    Navigator.of(context).pop();
                                    Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        'session',
                                        ModalRoute.withName('/'),arguments:  {"session":session}
                                    );

                                  },
                                ),




                              ],
                            ),
                          );
                        }
                    ) : EmptyDataView(context),
                )



              ],
            ),
          ),
        )
    );

  }

  void getPageData() async {
    showLoading(context);
    try{
      var result = await Api(context).chatCategoryGroup(Global.profile.currentAccount?.address);

      setState(() {
        (result["bannerList"] as List).forEach((element) {
          _bannerList.add(element);
        });
        _groupList = result["groupList"];
        if(_groupList.isNotEmpty){
          _groupItemList = _groupList[0]["list"];
        }
      });
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
    }

  }

}
