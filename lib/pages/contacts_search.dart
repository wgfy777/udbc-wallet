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


class ContactsSearchScreen extends StatefulWidget {

  ContactsSearchScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _ContactsSearchScreenState();

}

class _ContactsSearchScreenState extends State<ContactsSearchScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  List<dynamic> contacts = [];
  List<Session?> sessions = [];
  String? searchText;


  @override
  void initState() {
    super.initState();
    contacts = widget.arguments?["contacts"];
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
        backgroundColor: ColorStyle.white,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              children: [
                Container(height: 50,),
                Container(
                  margin: EdgeInsets.only(left: 15),
                  child: Row(
                    children: [
                      Expanded(
                          child: Container(
                            child: Row(
                              children: [
                                Expanded(
                                  child: SmartTextField(
                                    hintText: LanguageLocalizations.of(context).search,
                                    hideLine: true,
                                    textInputType: TextInputType.text,
                                    textInputAction: TextInputAction.go,
                                    onChanged: (value){
                                      setState(() {
                                        searchText = value;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                            decoration: BoxDecoration(
                                color: ColorStyle.editBackgroundColor,
                                borderRadius: BorderRadius.circular(50)
                            ),
                            padding: EdgeInsets.only(left: 15),
                          )
                      ),
                      SmartButton(
                        text: LanguageLocalizations.of(context).cancel,
                        onPressed: (){
                          Navigator.of(context!).pop();
                        },
                      )

                    ],
                  ),
                ),
                Container(height: 10,),
                Expanded(
                    child: ListView.builder(
                        itemCount: sessions.length,
                        padding: EdgeInsets.zero,
                        itemBuilder: (c,i){
                          var item = sessions[i];
                          if(TextUtils.isEmpty(searchText))return Container();
                          if(!jsonEncode(item).toLowerCase().contains(searchText!.toLowerCase()))return Container();
                          return Container(
                            child: Column(
                              children: [
                                SmartButton(
                                  child: Container(
                                    padding: EdgeInsets.all(15),
                                    child: Row(
                                      children: [
                                        if(item?.avatar?.startsWith("http") == true) ClipRRect(
                                          child: CachedNetworkImage(
                                            width: 40,
                                            height: 40,
                                            imageUrl: item!.avatar!,
                                            fit: BoxFit.cover,
                                            fadeInDuration: Duration(milliseconds: 250),
                                            fadeOutDuration: Duration(milliseconds: 250),
                                            placeholder: (context, url) => Container(color: ColorStyle.gray,),
                                            errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
                                          ),
                                          borderRadius: BorderRadius.circular(40),
                                        ),

                                        if(TextUtils.isEmpty(item?.avatar) || item?.avatar?.startsWith("http") == false) ClipRRect(
                                          borderRadius: BorderRadius.circular(40),
                                          child: item?.type == 2 ? RandomAvatar(item!.contact!, height: 40, width: 40) : ChatGroupAvatar(session: item,width: 40,height: 40,),
                                        ),
                                        Container(width: 10,),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item?.getName(context) ?? "",maxLines: 1,overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),),
                                            if(!TextUtils.isEmpty(item?.contact))Text(TextUtils.simplifyAddress(item?.contact)),
                                            if(TextUtils.isEmpty(item?.contact))Text("ID:${item?.chatId}"),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                  onPressed: () async {
                                    await Navigator.of(context).pushNamed('session',arguments:  {"session":item});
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


  void getSessions() async {
    for(var i = 0;i<contacts.length;i++){
      var item = contacts[i];
      var session = await DBManager.getSessionByCurrentUser(item["chatId"]);
      if(session == null){
        session = Session();
        session.name = item["name"];
        session.chatId = item["chatId"];
        session.avatar = item["avatar"];
        session.type = item["chatType"];
        session.memberNumber = item["joinNum"];
        session.time = DateTime.now().millisecondsSinceEpoch;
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
