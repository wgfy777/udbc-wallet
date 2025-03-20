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
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:uuid/uuid.dart';

import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SearchFriendScreen extends StatefulWidget {

  SearchFriendScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SearchFriendScreenState();

}

class _SearchFriendScreenState extends State<SearchFriendScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  String imageUrl = "";
  List<dynamic> searchResults = [];


  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 100),(){
      search();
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
        appBar: Appbar(
          title: LanguageLocalizations.of(context).search,
          backgroundColor: ColorStyle.white
        ).init(context),
        backgroundColor: ColorStyle.lineColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            color: Colors.white,
            child: searchResults.length > 0 ? ListView.builder(
                itemCount: searchResults.length,
                padding: EdgeInsets.zero,
                itemBuilder: (context,index){
                  var item = searchResults[index];
                  if(item["address"] == Global.profile.currentAccount?.address){
                    return Container();
                  }
                  return Container(
                    height: 90,
                    color: ColorStyle.white,
                    // margin: EdgeInsets.only(bottom: 1),
                    padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                    child: Row(
                      children: [
                        if(item["avatar"].toString().startsWith("http")) ClipRRect(
                          child: Container(
                            width: 50,
                            height: 50,
                            child: CachedNetworkImage(
                              fit: BoxFit.cover,
                              imageUrl: item["avatar"],
                              placeholder: (context, url) => Icon(Icons.image),
                              errorWidget: (context, url, error) => Icon(Icons.image),
                            ),
                            color: ColorStyle.gray,
                          ),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        if(TextUtils.isNumber(item["avatar"]) && item["chatType"] == 2) ClipRRect(
                          child: Container(
                            width: 50,
                            height: 50,
                            child: Image.asset("images/avatar/Number="+item["avatar"] + ".png"),
                          ),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        if(TextUtils.isEmpty(item["avatar"]) && item["chatType"] == 2) ClipRRect(
                          child: Container(
                            width: 50,
                            height: 50,
                            child: RandomAvatar(item["address"]),
                          ),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        if(!item["avatar"].toString().startsWith("http") && item["chatType"] == 1) Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: ColorStyle.themeColor,
                            borderRadius: BorderRadius.circular(50)
                          ),
                          alignment: Alignment.center,
                          child: Text("${item["name"].substring(0,1)}",style: TextStyle(color: ColorStyle.white,fontSize: 20,fontWeight: FontWeight.normal),),
                        ),
                        Container(width: 15,),
                        Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(bottom: BorderSide(width: 1,color: ColorStyle.lineColor))
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(item["name"],style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal),),
                                        if(!TextUtils.isEmpty(item["address"]))Container(height: 5,),
                                        if(!TextUtils.isEmpty(item["address"]))Text(TextUtils.simplifyAddress(item["address"]),style: Constant.subText,),
                                      ],
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                    ),
                                  ),
                                  if(item["verify"] == 0) MainButton(item["isJoin"] == 1 ? LanguageLocalizations.of(context).chat : item["chatType"] == 2 ? LanguageLocalizations.of(context).say_hello : LanguageLocalizations.of(context).join_community,
                                    borderRadius: BorderRadius.circular(50),
                                    height: 36,
                                    onTap: () async {
                                      Session? session = await DBManager.getSession(Global.profile.currentAccount!.address!, item["chatId"] ?? -99 );
                                      if(session == null){
                                        session = Session();
                                        try{
                                          session.name = item["name"];
                                          session.avatar = item["avatar"];
                                          if(item["chatType"] == 1){
                                            var groupInfo = await Api().chatGroupInfo(Global.profile.currentAccount?.address, item["chatId"]);
                                            session.contact = null;
                                            session.memberNumber = groupInfo["joinNum"];
                                            session.groupMaster = groupInfo["owner"];
                                            session.avatar = groupInfo["avatar"];
                                            session.backImg = groupInfo["backImg"];
                                          }else{
                                            session.contact = item["address"];
                                          }
                                          session.owner = Global.profile.currentAccount?.address;
                                          session.lastMessage = "";
                                          // session.avatarBytes = item["avatarBytes"];
                                          session.type = item["chatType"];
                                          session.chatId = item["chatId"];
                                          session.time = DateTime.now().millisecondsSinceEpoch;
                                          Color color = Color.fromARGB(
                                            255,
                                            Random.secure().nextInt(200),
                                            Random.secure().nextInt(200),
                                            Random.secure().nextInt(200),
                                          );
                                          session.color = color.value;
                                        }catch(e){

                                        }
                                      }
                                      if(item["isJoin"] == 0){
                                        try{
                                          showLoading(context);
                                          var chatId = await Api(context).chatJoin(Global.profile.currentAccount?.address,chatType: item["chatType"],toAddress:  item["address"],chatId:  item["chatId"]);
                                          session.lastMessage = LanguageLocalizations.of(context).hello;
                                          session.chatId = chatId;
                                          if(session.type == 2){
                                            await WebSocketManager.sendTextMessage(LanguageLocalizations.of(context).hello, session);
                                          }
                                          await DBManager.saveSessionObject(session);
                                          Navigator.of(context).pop();
                                        }catch(e){
                                          Navigator.of(context).pop();
                                        }
                                      }
                                      WebSocketManager.sendSessionNotification(session);
                                      Navigator.of(context).pop();
                                      Navigator.of(context).pop();
                                      // Navigator.pushNamedAndRemoveUntil(
                                      //     context,
                                      //     'session',
                                      //     ModalRoute.withName('/'),arguments:  {"session":session}
                                      // );
                                    },
                                  ),


                                  if(item["verify"] == 1) MainButton(LanguageLocalizations.of(context).apply_join,
                                    borderRadius: BorderRadius.circular(50),
                                    height: 36,
                                    onTap: () async {
                                      Session? session = await DBManager.getSession(Global.profile.currentAccount!.address!, item["chatId"] ?? -99 );
                                      if(session == null){
                                        session = Session();
                                        try{
                                          session.name = item["name"];
                                          session.avatar = item["avatar"];
                                          if(item["chatType"] == 1){
                                            var groupInfo = await Api().chatGroupInfo(Global.profile.currentAccount?.address, item["chatId"]);
                                            session.contact = null;
                                            session.memberNumber = groupInfo["joinNum"];
                                            session.groupMaster = groupInfo["owner"];
                                            session.avatar = groupInfo["avatar"];
                                            session.backImg = groupInfo["backImg"];
                                          }else{
                                            session.contact = item["address"];
                                          }
                                          session.owner = Global.profile.currentAccount?.address;
                                          session.lastMessage = "";
                                          // session.avatarBytes = item["avatarBytes"];
                                          session.type = item["chatType"];
                                          session.chatId = item["chatId"];
                                          session.time = DateTime.now().millisecondsSinceEpoch;
                                          Color color = Color.fromARGB(
                                            255,
                                            Random.secure().nextInt(200),
                                            Random.secure().nextInt(200),
                                            Random.secure().nextInt(200),
                                          );
                                          session.color = color.value;
                                        }catch(e){

                                        }
                                      }
                                      session.owner = Global.profile.currentAccount?.address;
                                      if(item["isJoin"] != 1){
                                        try{
                                          showLoading(context);
                                          await Api(context).groupApply(Global.profile.currentAccount?.address,session?.chatId);
                                          Navigator.of(context).pop();
                                          showConfirmDialog(context, LanguageLocalizations.of(context).apply_join_send,confirm: LanguageLocalizations.of(context).roger,hideCancel: true,callback: (){
                                            Navigator.of(context).pop();
                                          });
                                        }catch(e){
                                          Navigator.of(context).pop();
                                        }
                                      }else{
                                        session.time = DateTime.now().millisecondsSinceEpoch;
                                        session.lastMessage = "";
                                        await DBManager.saveSessionObject(session);
                                        WebSocketManager.sendSessionNotification(session);
                                        Navigator.pushNamedAndRemoveUntil(
                                            context,
                                            'session',
                                            ModalRoute.withName('/'),arguments:  {"session":session}
                                        );
                                      }

                                    },
                                  ),
                                ],
                              ),
                            )
                        ),




                      ],
                    ),
                  );
                }
            ) : EmptyDataView(context,text: LanguageLocalizations.of(context).search_unable_user),
          ),
        )
    );

  }


  void search() async {

    try{
      showLoading(context);
      var result = await Api(context).chatSearch(Global.profile.currentAccount?.address, widget.arguments?["text"]);
      (result as List).forEach((item) async  {
        // if(TextUtils.isEmpty(item["avatar"])){
        //   if(!TextUtils.isEmpty(item["address"])){
        //     item["avatar"] = await WebSocketManager.createAvatar(item["address"]);
        //     item["avatarBytes"] = base64Decode(item["avatar"]);
        //   }
        // }
        setState(() {
          searchResults = result;
        });
      });

      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
    }

  }

}
