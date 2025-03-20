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
import '../widgets/chat_group_avatar.dart';
import '../widgets/smart_text_field.dart';


class GroupChatListScreen extends StatefulWidget {

  GroupChatListScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _GroupChatListScreenState();

}

class _GroupChatListScreenState extends State<GroupChatListScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  List<dynamic> groupList = [];
  List<Session?> sessions = [];


  @override
  void initState() {
    super.initState();
    groupList = widget.arguments?["groupList"];
    getSessions();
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
          title: LanguageLocalizations.of(context).group_chat,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: ListView.builder(
                itemCount: sessions.length,
                itemBuilder: (c,i){
                  var session = sessions[i];
                  return Container(
                    child: Column(
                      children: [
                        SmartButton(
                          height: 70,
                          child: Container(
                            padding: EdgeInsets.all(15),
                            child: Row(
                              children: [
                                if(session?.avatar?.startsWith("http") == true) ClipRRect(
                                  child: CachedNetworkImage(
                                    width: 40,
                                    height: 40,
                                    imageUrl: session!.avatar!,
                                    fit: BoxFit.cover,
                                    fadeInDuration: Duration(milliseconds: 250),
                                    fadeOutDuration: Duration(milliseconds: 250),
                                    placeholder: (context, url) => Container(color: ColorStyle.gray,),
                                    errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
                                  ),
                                  borderRadius: BorderRadius.circular(40),
                                ),

                                if(TextUtils.isEmpty(session?.avatar) || session?.avatar?.startsWith("http") == false) ClipRRect(
                                  borderRadius: BorderRadius.circular(40),
                                  child: ChatGroupAvatar(session: session,width: 40,height: 40,),
                                ),
                                Container(width: 10,),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(session?.getName(context) ?? "",maxLines: 1,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),),
                                    Text("ID:${session?.chatId}",),
                                  ],
                                )
                              ],
                            ),
                          ),
                          onPressed: () async {
                            await Navigator.of(context).pushNamed('session',arguments:  {"session":session});
                            session?.unreadCount = 0;
                            await DBManager.saveSessionObject(session!);
                            WebSocketManager.sendSessionNotification(session);
                          },
                        ),
                        Container(height: 1,color: ColorStyle.lineColor,)
                      ],
                    ),
                  );
                }
            ),
          ),
        )
    );

  }


  void getSessions() async {
    for(var i = 0;i<groupList.length;i++){
      var item = groupList[i];
      var session = await DBManager.getSessionByCurrentUser(item["chatId"]);
      if(session == null){
        session = Session();
        session.name = item["name"];
        session.chatId = item["chatId"];
        session.avatar = item["avatar"];
        session.type = item["chatType"];
        session.time = DateTime.now().millisecondsSinceEpoch;
        session.memberNumber = item["joinNum"];
        session.owner = Global.profile.currentAccount?.address;
        await DBManager.saveSessionObject(session);
        WebSocketManager.sendSessionNotification(session);
      }
      sessions.add(session);
    }
    setState(() {
      sessions = sessions;
    });
  }


}
