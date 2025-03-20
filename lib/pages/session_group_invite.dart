import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupInviteScreen extends StatefulWidget {

  SessionGroupInviteScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupInviteScreenState();

}

class _SessionGroupInviteScreenState extends State<SessionGroupInviteScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;

  String? searchText;
  Session? currentSession;

  List<dynamic> userList = [];
  List<Session> sessions = [];
  List<Session> selectedSessions = [];

  @override
  void initState() {
    currentSession = widget.arguments?["session"];
    userList = widget.arguments?["userList"];
    getSessions();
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
          title: LanguageLocalizations.of(context).invite_new_member,
          returnValue: refresh,
          actions: [
            GestureDetector(
              child: Container(
                child: Text(LanguageLocalizations.of(context).finish,style: TextStyle(color: ColorStyle.themeColor),),
                height: double.infinity,
                alignment: Alignment.center,
                color: ColorStyle.pageBackgroundColor,
                padding: EdgeInsets.only(left: 15,right: 15),
              ),
              onTap: () async {
                if(selectedSessions.length < 1){
                  return;
                }
                try{
                  showLoading(context);
                  List<String?> list = [];
                  List<dynamic> ul = [];
                  selectedSessions.forEach((element) {
                    list.add(element.contact);
                    var user = {};
                    user["address"] = element.contact;
                    user["nickName"] = element.name;
                    user["avatar"] = element.avatar;
                    // user["avatarBytes"] = element.avatarBytes;
                    ul.add(user);
                  });
                  await Api().chatGroupUserAdd(Global.profile.currentAccount?.address, currentSession?.chatId, list);
                  userList.addAll(ul);
                  await DBManager.saveGroupAllContact("${Global.profile.currentAccount!.address! + currentSession!.chatId.toString()}", userList, Global.profile.currentAccount!.address!);
                  await getGroupInfo();
                  selectedSessions.clear();
                  refresh = true;
                  setState(() {});
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(true);
                }catch(e){
                  Navigator.of(context).pop();
                  print(e);
                }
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(
                  child: Container(
                    margin: EdgeInsets.only(left: 15,right: 15,top: 10,bottom: 10),
                    padding: EdgeInsets.only(left: 15,right: 15),
                    decoration: BoxDecoration(
                      color: ColorHolder.card,
                      borderRadius: BorderRadius.circular(10)
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search,color: ColorStyle.hintTextColor,),
                        Container(width: 5,),
                        Expanded(
                            child: SmartTextField(
                              hideLine: true,
                              hintText: LanguageLocalizations.of(context).search_member_name,
                              onChanged: (value){
                                setState(() {
                                  searchText = value;
                                });
                              },
                            )
                        )
                      ],
                    ),
                  ),
                ),

                Expanded(
                    child: ListView.builder(
                      itemCount: sessions.length,
                      itemBuilder: (context,index){
                        Session session = sessions[index];
                        bool have = false;
                        userList.forEach((element) {
                          if(element["address"] == session.contact){
                            have = true;
                          }
                        });
                        if(have){
                          return Container();
                        }
                        if(!TextUtils.isEmpty(searchText)){
                          if(!session.contact!.contains(searchText!) && !session.name!.contains(searchText!) ){
                            return Container();
                          }
                        }
                        return GestureDetector(
                          child: Container(
                            height: 70,
                            padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                            decoration: BoxDecoration(
                                color: ColorStyle.cardBackgroundColor,
                                border: Border(bottom: BorderSide(width: 1,color: ColorStyle.lineColor))
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  child: Container(
                                    child: SessionAvatar(session,width: 44,height: 44,radius: 10),
                                    width: 44,
                                    height: 44,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                Container(width: 15,),
                                Expanded(
                                    child: Container(
                                      padding: EdgeInsets.fromLTRB(0, 15, 15, 15),
                                      child: Column(
                                        children: [
                                          Text(session.name ?? "",style: Constant.boldText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                                          Expanded(child: Container()),
                                          Text(TextUtils.simplifyAddress(session.contact),style: Constant.subText,),
                                        ],
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                      ),
                                    )
                                ),
                                if(selectedSessions.contains(session)) Image.asset("icon_selected.png".getAsset()),
                                if(!selectedSessions.contains(session)) Image.asset("icon_select.png".getAsset())
                              ],
                            ),
                          ),
                          onTap: (){
                            if(selectedSessions.contains(session)){
                              selectedSessions.remove(session);
                            }else{
                              selectedSessions.add(session);
                            }
                            setState(() {});
                          },
                        );
                      },
                    )
                ),



              ],
            ),
          ),
        )
    );

  }


  Future<void> getSessions() async {
    sessions.clear();
    List<Object?>? list = await DBManager.getSessions(Global.profile.currentAccount!.address!);
    list?.forEach((element) async {
      if(element is String){
        Session session = Session.fromJson(jsonDecode(element));
        session.createColor();
        if(session.type == 2){
          print("session: " + jsonEncode(session));
          if(TextUtils.isEmpty(session.avatar)){
            if(session.contact != null){
              await DBManager.saveSessionObject(session);
              // session.avatarBytes = base64Decode(session.avatar!);
            }
          }else{
            // session.avatarBytes = base64Decode(session.avatar!);
          }
          sessions.add(session);
          setState(() {});
        }
      }
    });
  }



  Future<void> getGroupInfo() async {
    try{
      var result = await Api(context).chatGroupInfo(Global.profile.currentAccount?.address, currentSession?.chatId);
      setState(() {
        currentSession?.memberNumber = result["joinNum"];
        currentSession?.name = result["name"];
        currentSession?.des = result["des"];
        currentSession?.backImg = result["backImg"];
        currentSession?.groupMaster = result["owner"];
        if(!TextUtils.isEmpty(result["avatar"])){
          currentSession?.avatar = result["avatar"];
        }
        currentSession?.event = 2;
      });
      WebSocketManager.sendSessionNotification(currentSession);
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }

}




