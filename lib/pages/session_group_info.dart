import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/chat_group_avatar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupInfoScreen extends StatefulWidget {

  SessionGroupInfoScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupInfoScreenState();

}

class _SessionGroupInfoScreenState extends State<SessionGroupInfoScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;

  Session? session;

  dynamic _groupInfo;
  List<dynamic>? _userList;

  @override
  void initState() {
    session = widget.arguments?["session"];
    _userList = widget.arguments?["userList"];
    Future.delayed(Duration(milliseconds: 100),(){
      getGroupInfo();
    });
    super.initState();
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
          backgroundColor: ColorStyle.transparent,
          returnValue: refresh,
        ).init(context),
        backgroundColor: ColorStyle.editTextBackgroundColor,
        extendBodyBehindAppBar: true,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Stack(
              children: [
                SessionAvatar(session,width: MediaQuery.of(context).size.width,height: MediaQuery.of(context).size.width),
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(color: ColorStyle.black.withAlpha(50),),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Container(height: 100,),

                    Container(
                      height: 90,
                      margin: EdgeInsets.only(bottom: 15),
                      padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                      child: Row(
                        children: [

                          ClipRRect(
                            child: Container(
                              width: 60,
                              height: 60,
                              child: SessionAvatar(session,width: 60,height: 60,),
                            ),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          Container(width: 15,),
                          Expanded(
                              child: Column(
                                children: [
                                  Text(LanguageLocalizations.of(context).community_name,style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold,color: ColorStyle.white),),
                                  Container(height: 5,),
                                  Text(_groupInfo != null ? _groupInfo["name"] : "",style: TextStyle(color: ColorStyle.white,fontSize: 14),),
                                ],
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                              )
                          ),
                          
                          if(_groupInfo != null) GestureDetector(
                            onTap: () async {
                              if(_groupInfo["isJoin"] != 1){
                                try{
                                  showLoading(context);
                                  var chatId = await Api(context).chatJoin(Global.profile.currentAccount?.address,chatType: 1,toAddress:  null,chatId:session?.chatId);
                                  session?.time = DateTime.now().millisecondsSinceEpoch;
                                  session?.lastMessage = "";
                                  await DBManager.saveSessionObject(session!);
                                  WebSocketManager.sendSessionNotification(session);
                                  Navigator.of(context).pop();
                                }catch(e){
                                  Navigator.of(context).pop();
                                }
                              }
                              Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  'session',
                                  ModalRoute.withName('/'),arguments:  {"session":session}
                              );
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: ColorStyle.themeColor,
                                borderRadius: BorderRadius.circular(60),
                              ),
                              padding: EdgeInsets.fromLTRB(20, 5, 20, 5),
                              child: Text(_groupInfo["isJoin"] == 1 ? LanguageLocalizations.of(context).chat :LanguageLocalizations.of(context).join,style: TextStyle(color: ColorStyle.white,fontSize: 14),),
                            ),
                          )


                        ],
                      ),
                    ),

                    Container(
                      margin: EdgeInsets.all(15),
                      child: Text(_groupInfo != null ? _groupInfo["des"] : "",style: TextStyle(color: ColorStyle.white),),
                    ),

                    Container(
                      margin: EdgeInsets.all(15),
                      child: Row(
                        children: [

                          Expanded(child: Text(_groupInfo != null ? sprintf(LanguageLocalizations.of(context).user_in_here,[_groupInfo["joinNum"].toString()]) : "",style: TextStyle(color: ColorStyle.white),),),

                          Container(
                            height: 30,
                            width: 100,
                            child: Stack(
                              children: _userList!= null ? _userList!.map((e) {
                                var item = e;
                                if(_userList!.indexOf(e) == 4)return Positioned(
                                    left: _userList!.indexOf(e) * 15,
                                    child: Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: ColorStyle.gray,
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              color: ColorStyle.black.withAlpha(150),
                                              borderRadius: BorderRadius.circular(20)
                                            ),
                                            width: 5,
                                            height: 5,
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                              color: ColorStyle.black.withAlpha(150),
                                              borderRadius: BorderRadius.circular(20)
                                            ),
                                            width: 5,
                                            height: 5,
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                              color: ColorStyle.black.withAlpha(150),
                                              borderRadius: BorderRadius.circular(20)
                                            ),
                                            width: 5,
                                            height: 5,
                                          ),
                                        ],
                                      ),
                                    )
                                );
                                if(_userList!.indexOf(e) > 3)return Container();
                                return Positioned(
                                    left: _userList!.indexOf(e) * 15,
                                    child: Container(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [

                                          if(item["avatar"].startsWith("http") == true) ClipRRect(
                                            child: CachedNetworkImage(
                                              width: 30,
                                              height: 30,
                                              imageUrl: "${item["avatar"]}",
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) => Icon(Icons.image),
                                              errorWidget: (context, url, error) => Icon(Icons.image),
                                            ),
                                            borderRadius: BorderRadius.circular(30),
                                          ),

                                          if(TextUtils.isEmpty(item["avatar"]) ||item["avatar"].startsWith("http") == true) ClipRRect(
                                            borderRadius: BorderRadius.circular(30),
                                            child: RandomAvatar(item["address"], height: 30, width: 30),
                                          ),


                                        ],
                                      ),
                                    )
                                );
                              }).toList() : [],
                            ),
                          )

                        ],
                      ),
                    ),

                    Container(height: 20,),

                    Expanded(child: Container(color: ColorStyle.white,)),


                  ],
                )
              ],
            ),
          ),
        )
    );

  }


  void getGroupInfo() async {
    try{
      showLoading(context);
      var userList = await Api(context).chatGroupUserList(Global.profile.currentAccount?.address, session?.chatId);
      var result = await Api(context).chatGroupInfo(Global.profile.currentAccount?.address, session?.chatId);
      session?.groupMaster = result["owner"];
      session?.groupAdmins = result["admins"];
      setState(() {
        _groupInfo = result;
        _userList = userList;
      });
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }


}


