import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/nft.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../models/coin.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class ContactsBookScreen extends StatefulWidget {


  @override
  State createState() => new _ContactsBookScreenState();

}

class _ContactsBookScreenState extends State<ContactsBookScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  List<dynamic> groupList = [];
  List<dynamic> friendList = [];


  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 100),(){
      getContacts();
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
          title: LanguageLocalizations.of(context).contacts_book,
          actions: [
            GestureDetector(
              child: Image.asset("images/icon_search.png",color: ColorStyle.black,),
              onTap: () async {
                await Navigator.of(context).pushNamed("contacts_search",arguments: {"contacts":friendList});

              },
            )
          ]
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              children: [
                SmartButton(
                  height: 70,
                  onPressed: () async {
                    await Navigator.of(context).pushNamed('group_chat_list',arguments:  {"groupList":groupList});
                  },
                  child: Container(
                    child: Row(
                      children: [
                        Image.asset("images/icon_group_chat.png"),
                        Container(width: 10,),
                        Text(LanguageLocalizations.of(context).group_chat,)
                      ],
                    ),
                    padding: EdgeInsets.all(15),
                  ),
                ),
                Container(height: 10,color: ColorStyle.lineColor,),
                Expanded(
                    child: ListView.builder(
                        itemCount: friendList.length,
                        itemBuilder: (c,i){
                          var item = friendList[i];
                          if(item["chatType"] == 1)return Container();
                          return Container(
                            child: Column(
                              children: [
                                SmartButton(
                                  height: 70,
                                  child: Container(
                                    padding: EdgeInsets.all(15),
                                    child: Row(
                                      children: [
                                        if(item["avatar"].startsWith("http") == true) ClipRRect(
                                          child: CachedNetworkImage(
                                            width: 40,
                                            height: 40,
                                            imageUrl: item["avatar"],
                                            fit: BoxFit.cover,
                                            fadeInDuration: Duration(milliseconds: 250),
                                            fadeOutDuration: Duration(milliseconds: 250),
                                            placeholder: (context, url) => Container(color: ColorStyle.gray,),
                                            errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
                                          ),
                                          borderRadius: BorderRadius.circular(40),
                                        ),

                                        if(TextUtils.isEmpty(item["avatar"]) || item["avatar"].startsWith("http") == false) ClipRRect(
                                          borderRadius: BorderRadius.circular(40),
                                          child: RandomAvatar(item["address"], height: 40, width: 40),
                                        ),
                                        Container(width: 10,),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item["name"],maxLines: 1,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),),
                                            Text(TextUtils.simplifyAddress(item["address"]),),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                  onPressed: () async {
                                    var session = await DBManager.getSessionByCurrentUser(item["chatId"]);
                                    if(session == null){
                                      session = Session();
                                      session.name = item["name"];
                                      session.chatId = item["chatId"];
                                      session.avatar = item["avatar"];
                                      session.type = item["chatType"];
                                      session.time = DateTime.now().millisecondsSinceEpoch;
                                      session.owner = Global.profile.currentAccount?.address;
                                      session.contact = item["address"];
                                      await DBManager.saveSessionObject(session);
                                      WebSocketManager.sendSessionNotification(session);
                                    }
                                    await Navigator.of(context).pushNamed('session',arguments:  {"session":session});
                                    session.unreadCount = 0;
                                    await DBManager.saveSessionObject(session);
                                    WebSocketManager.sendSessionNotification(session);
                                  },
                                ),
                                Container(height: 1,color: ColorStyle.lineColor,)
                              ],
                            ),
                          );
                        }
                    )
                )
              ],
            ),
          ),
        )
    );

  }



  Future<void> getContacts() async {
    try{
      showLoading(context);
      var result = await Api(context).chatFriendBook(Global.profile.currentAccount?.address);
      setState(() {
        groupList = result["groupList"];
        friendList = result["list"];
      });
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      // showError(context, e.toString());
    }
  }


}
