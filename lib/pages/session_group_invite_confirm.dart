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
import 'package:FlutterProject/widgets/smart_button.dart';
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


class SessionGroupInviteConfirmScreen extends StatefulWidget {

  SessionGroupInviteConfirmScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupInviteConfirmScreenState();

}

class _SessionGroupInviteConfirmScreenState extends State<SessionGroupInviteConfirmScreen> with WidgetsBindingObserver {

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
          title: LanguageLocalizations.of(context).invite_join_group,
          returnValue: refresh,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        extendBodyBehindAppBar: true,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                Container(height: 150,),

                ClipRRect(
                  child: Container(
                    width: 60,
                    height: 60,
                    child: SessionAvatar(session,width: 60,height: 60,),
                  ),
                  borderRadius: BorderRadius.circular(5),
                ),

                Container(height: 20,),

                Text(_groupInfo != null ? _groupInfo["name"] : "",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),

                Container(height: 5,),

                Text(_groupInfo != null ? _groupInfo["joinNum"].toString() + LanguageLocalizations.of(context).people : "",style: TextStyle(color: ColorStyle.subTextColor),),

                Container(height: 20,),

                Text(LanguageLocalizations.of(context).join_the_group_chat,style: TextStyle(fontSize: 16),),



                if(_groupInfo != null && session?.groupVerify == 0) Container(
                  width: double.infinity,
                  height: 50,
                  child: MainButton(_groupInfo["isJoin"] == 1 ? LanguageLocalizations.of(context).chat :LanguageLocalizations.of(context).join,onTap: () async {
                    session?.owner = Global.profile.currentAccount?.address;
                    await DBManager.saveSessionObject(session!);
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
                  },borderRadius: BorderRadius.circular(50)),
                  margin: EdgeInsets.only(left: 50,right: 50,top: 30,bottom: 30),
                ),

                if(_groupInfo != null && session?.groupVerify == 1) Container(
                  width: double.infinity,
                  height: 50,
                  child: MainButton(LanguageLocalizations.of(context).apply_join,onTap: () async {
                    session?.owner = Global.profile.currentAccount?.address;
                    if(_groupInfo["isJoin"] != 1){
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
                      session?.time = DateTime.now().millisecondsSinceEpoch;
                      session?.lastMessage = "";
                      await DBManager.saveSessionObject(session!);
                      WebSocketManager.sendSessionNotification(session);
                      Navigator.pushNamedAndRemoveUntil(
                          context,
                          'session',
                          ModalRoute.withName('/'),arguments:  {"session":session}
                      );
                    }
                  },borderRadius: BorderRadius.circular(50)),
                  margin: EdgeInsets.only(left: 50,right: 50,top: 30,bottom: 30),
                ),

                Container(
                  margin: EdgeInsets.all(25),
                  child: Text(LanguageLocalizations.of(context).join_group_tip,style: TextStyle(fontSize: 13),),
                ),


              ],
            )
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
      session?.groupVerify = result["verify"];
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


