import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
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
import 'package:FlutterProject/models/message.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/bottom_sheet.dart';
import '../common/message_manager.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupSetupScreen extends StatefulWidget {

  SessionGroupSetupScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupSetupScreenState();

}

class _SessionGroupSetupScreenState extends State<SessionGroupSetupScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;

  Session? session;
  bool verify = false;
  bool topping = false;
  bool? reminder = false;
  bool? disableAddFriend = false;

  List<dynamic> _userList = [];

  @override
  void initState() {
    session = widget.arguments?["session"];
    topping = session?.level == 99;
    reminder = session?.reminder;
    disableAddFriend = session?.disableAddFriend;
    verify = session?.groupVerify == 1;
    getGroupInfo();
    getUserInfoList();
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
          title: LanguageLocalizations.of(context).chat_info,
          returnValue: refresh
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [

                Container(
                  color: ColorStyle.pageBackgroundColor,
                  padding: EdgeInsets.only(top: 10),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      mainAxisSpacing:10,
                    ),
                    itemCount: (_userList.length > 13 ? 13 : _userList.length) + 2,
                    itemBuilder: (context,index){
                      if(index == (_userList.length > 13 ? 13 : _userList.length)+1){
                        if(session?.groupMaster != Global.profile.currentAccount?.address && (session?.groupAdmins?.toString().contains(Global.profile.currentAccount!.address!) == false)){
                          return Container();
                        }
                        return GestureDetector(
                          onTap: () async {
                            var result = await Navigator.of(context).pushNamed("session_group_remove",arguments: {"session":session,"userList":_userList});
                            if(result == true){
                              setState(() {});
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                            child: Column(

                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(height: 5,),
                                ClipRRect(
                                  child: Container(
                                    color: ColorStyle.themeDarkColor,
                                    child: Image.asset("images/icon_group_remove.png",width: 48),
                                  ),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                Container(height: 5,),
                                Expanded(child: Text("",style: TextStyle(fontSize: 14),)),



                              ],
                            ),
                          ),
                        );
                      }
                      if(index == (_userList.length > 13 ? 13 : _userList.length)){

                        return GestureDetector(
                          onTap: () async {
                            var result = await Navigator.of(context).pushNamed("session_group_invite",arguments: {"session":session,"userList":_userList});
                            if(result == true){
                              await getGroupInfo();
                              setState(() {});
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                            child: Column(

                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(height: 5,),
                                ClipRRect(
                                  child: Container(
                                      color: ColorStyle.themeDarkColor,
                                      child: Image.asset("images/icon_group_add.png",width: 48,)
                                  ),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                Container(height: 5,),
                                Expanded(child: Text("",style: TextStyle(fontSize: 14),)),

                              ],
                            ),
                          ),
                        );
                      }
                      dynamic item = _userList[index];
                      return GestureDetector(
                        onTap: (){
                          Session? userSession;
                          Global.sessions?.forEach((element) {
                            if(element.contact == item["address"] && element.type == 2){
                              userSession = element;
                            }
                          });
                          if(userSession != null){
                            Navigator.of(context).pushNamed("session_info",arguments: {"session":userSession});
                          }else{
                            Message message = Message();
                            message.from = item["address"];
                            message.fromName = item["nickName"];
                            message.avatar = item["avatar"];
                            Navigator.of(context).pushNamed("session_group_user_info",arguments: {"session":session,"message":message});
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                          child: Column(

                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(height: 4,),

                              if(!TextUtils.isEmpty(item["avatar"]) && item["avatar"].startsWith("http") == true) ClipRRect(
                                child: CachedNetworkImage(
                                  width: 48,
                                  height: 48,
                                  imageUrl: "${item["avatar"]}",
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Icon(Icons.image),
                                  errorWidget: (context, url, error) => Icon(Icons.image),
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              if(TextUtils.isEmpty(item["avatar"]) == false && item["avatar"].startsWith("http") == false) ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: ClipRRect(
                                  child: Image.asset(
                                    "images/avatar/Number=${item["avatar"]}.png",
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                  ),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                              ),
                              if(TextUtils.isEmpty(item["avatar"]) && item["avatar"].startsWith("http") == false) ClipRRect(
                                child: RandomAvatar(item["address"], height: 48, width: 48),
                                borderRadius: BorderRadius.circular(5),
                              ),

                              Container(height: 4,),
                              Expanded(child: Text(item["userRemark"] ?? item["nickName"],style: TextStyle(fontSize: 13),maxLines: 1,overflow: TextOverflow.ellipsis,)),



                            ],
                          ),
                        ),
                      );
                    },
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                  ),
                ),

                GestureDetector(
                  onTap: () async {
                    var result = await Navigator.of(context).pushNamed("session_group_user_list",arguments: {"session":session,"userList":_userList});
                  },
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    color: ColorStyle.pageBackgroundColor,
                    alignment: Alignment.center,
                    child: Text(LanguageLocalizations.of(context).see_more + "(${_userList.length}) >"),
                  ),
                ),

                Container(
                  height: 10,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),

                // Container(
                //   color: ColorStyle.white,
                //   padding: EdgeInsets.only(left: 15,right: 15),
                //   child: TabItem(title: LanguageLocalizations.of(context).cover, tap: (){
                //     Navigator.of(context).pushNamed("session_group_info",arguments: {"session":session});
                //   }),
                // ),
                // Container(
                //   height: 1,
                //   width: double.infinity,
                //   color: ColorStyle.lineColor,
                // ),



                Container(
                  color: ColorStyle.white,
                  child: TabItem(title: LanguageLocalizations.of(context).name,rightSubTitle: "${session?.memberNumber != null ? session?.name : ""}", onTap: () async {

                    var result = await Navigator.of(context).pushNamed("session_group_edit_name",arguments: {"session":session});
                    if(result == true){
                      setState(() {
                        refresh = true;
                      });
                    }
                  }),
                ),


                Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),

                // 群头像
                Container(
                  color: ColorStyle.white,
                  child: TabItem(title: LanguageLocalizations.of(context).group_image_head,rightSubWidget: SessionAvatar(session,width: 30,height: 30,radius: 4), onTap: () async {

                    if(session?.groupMaster != Global.profile.currentAccount?.address){
                      showError(context,LanguageLocalizations.of(context).only_manage_options);
                      return;
                    }

                    var image = await ImagePicker().pickImage(source: ImageSource.gallery);
                    if(image?.path != null){
                      File file = File(image!.path);
                      try{
                        showLoading(context);
                        var result = await Api(context).upLoadFile(file, Global.profile?.currentAccount?.address);
                        await Api(context).chatGroupUpdate(Global.profile.currentAccount?.address, session?.chatId,avatar: result['url']);
                        session?.avatar = result['url'];
                        await DBManager.saveSessionObject(session!);
                        setState(() {});
                        Navigator.of(context).pop();
                      }catch(e){

                        Navigator.of(context).pop();
                      }

                    }
                  }),
                ),
                Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),


                Container(
                  color: ColorStyle.white,
                  child: TabItem(title: LanguageLocalizations.of(context).group_qr_code,rightSubWidget: Icon(Icons.qr_code,color: ColorStyle.subTextColor,), onTap: () async {
                    Navigator.of(context).pushNamed("session_group_qrcode",arguments: {"session":session});

                  }),
                ),

                Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),

                Container(
                  color: ColorStyle.white,
                  child: TabItem(title: LanguageLocalizations.of(context).my_group_nickname,rightSubTitle: session?.nickname ?? Global.profile.currentAccount?.name, onTap: () async {
                    showEnterText(context,content: session?.nickname ?? Global.profile.currentAccount?.name,title: LanguageLocalizations.of(context).modify_group_nickname,onConfirm: (value) async {
                      try{
                        showLoading(context);
                        await Api().chatUserRemark(Global.profile.currentAccount?.address, session?.chatId, session?.contact, value);
                        setState(() {
                          _userList.forEach((element) {
                            if(element["address"] == Global.profile.currentAccount?.address){
                              element["userRemark"] = value;
                            }
                          });
                          session?.nickname = value;
                          DBManager.saveSessionObject(session!);
                        });
                        Navigator.of(context).pop();
                      }catch(e){
                        Navigator.of(context).pop();
                      }
                    });
                  }),
                ),

                Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),

                if(session?.groupMaster == Global.profile.currentAccount?.address || (session?.groupAdmins?.toString().contains(Global.profile.currentAccount!.address!) == true))Container(
                  color: ColorStyle.white,
                  child: TabItem(title: LanguageLocalizations.of(context).notice, onTap: () async {
                    Navigator.of(context).pushNamed("session_group_notice_edit",arguments: {"session":session});
                  }),
                ),


                if(session?.groupMaster == Global.profile.currentAccount?.address)Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),

                if(session?.groupMaster == Global.profile.currentAccount?.address)Container(
                  color: ColorStyle.white,
                  child: TabItem(title: LanguageLocalizations.of(context).group_admin, onTap: () async {
                    if(_userList.isEmpty)return;
                    var result = await Navigator.of(context).pushNamed("session_group_manage",arguments: {"session":session,"userList":_userList});
                    if(result == true){
                      getGroupInfo();
                    }
                  }),
                ),

                if(session?.groupMaster == Global.profile.currentAccount?.address)Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),

                // Container(
                //   height: 1,
                //   width: double.infinity,
                //   color: ColorStyle.lineColor,
                // ),
                //
                // Container(
                //   color: ColorStyle.white,
                //   padding: EdgeInsets.only(left: 15,right: 15),
                //   child: TabItem(title: LanguageLocalizations.of(context).introduction, tap: () async {
                //     Navigator.of(context).pushNamed("session_group_info",arguments: {"session":session,"userList":_userList});
                //   }),
                // ),

                if(session?.groupMaster == Global.profile.currentAccount?.address)Container(
                  height: 10,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),


                // if(session?.groupMaster == Global.profile.currentAccount?.address)Container(
                //   color: ColorStyle.white,
                //   child: SwitchTabItem(switchValue: verify,title: LanguageLocalizations.of(context).open_group_verify, onCharged: (value) async {
                //     try{
                //       showLoading(context);
                //       await Api().groupVerifyOpen(Global.profile.currentAccount?.address, session?.chatId, value == true ? 1 : 0);
                //       Navigator.of(context).pop();
                //       session?.groupVerify = value == true ? 1 : 0;
                //       await DBManager.saveSessionObject(session!);
                //       session?.event = 2;
                //       WebSocketManager.sendSessionNotification(session);
                //       setState(() {
                //         verify = value;
                //       });
                //     }catch(e){
                //       Navigator.of(context).pop();
                //     }
                //
                //   }),
                // ),

                // Container(
                //   height: 10,
                //   width: double.infinity,
                //   color: ColorStyle.lineColor,
                // ),


                Container(
                  color: ColorStyle.white,
                  child: SwitchTabItem(switchValue: topping,title: LanguageLocalizations.of(context).topping, onCharged: (value) async {
                    session?.level = value ? 99 : 0;
                    await DBManager.saveSessionObject(session!);
                    session?.event = 2;
                    WebSocketManager.sendSessionNotification(session);
                    setState(() {
                      topping = value;
                    });
                  }),
                ),

                if(session?.isManager() == true)Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),
                if(session?.isManager() == true)Container(
                  color: ColorStyle.white,
                  child: SwitchTabItem(switchValue: disableAddFriend,title: LanguageLocalizations.of(context).no_adding_friends, onCharged: (value)async {
                    try{
                      showLoading(context);
                      await Api(context).chatGroupUpdate(Global.profile.currentAccount?.address, session?.chatId,addFriend: value == true ? 0:1);
                      await DBManager.saveSessionObject(session!);
                      setState(() {
                        disableAddFriend = value;
                        session?.disableAddFriend = disableAddFriend;
                      });
                      Navigator.of(context).pop();
                    }catch(e){
                      Navigator.of(context).pop();
                      print(e);
                    }
                    DBManager.saveSessionObject(session!);
                    session?.event = 2;
                    WebSocketManager.sendSessionNotification(session);
                  }),
                ),

                Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),
                Container(
                  color: ColorStyle.white,
                  child: SwitchTabItem(switchValue: reminder,title: LanguageLocalizations.of(context).message_not_disturb, onCharged: (value){
                    setState(() {
                      reminder = value;
                      session?.reminder = reminder;
                    });
                    DBManager.saveSessionObject(session!);
                    session?.event = 2;
                    WebSocketManager.sendSessionNotification(session);
                  }),
                ),

                Container(
                  height: 10,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),



                Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),


                Container(
                  color: ColorStyle.white,
                  child: TabItem(title: LanguageLocalizations.of(context).clear_history_message,
                    onTap: (){
                      bool? check = false;
                      var view = StatefulBuilder(builder: (c,state){
                        return Container(
                          color: ColorStyle.cardBackgroundColor,
                          alignment: Alignment.center,
                          padding: EdgeInsets.all(15),
                          child: Column(
                            children: [
                              Text(LanguageLocalizations.of(context).sure_delete_chat_history),
                              if(session?.isManager() == true)Container(height: 10,),
                              if(session?.isManager() == true)Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Checkbox(value: check, onChanged: (value){
                                    state(() {
                                      check = value;
                                    });
                                  }),
                                  Text(LanguageLocalizations.of(context).simultaneously_delete_messages_all_members,style: TextStyle(fontSize: 14)),
                                ],
                              )
                            ],
                          ),
                        );
                      });
                      showConfirmModalBottomSheet(context,LanguageLocalizations.of(context).sure_delete_chat_history,customWidget: view,callback: () async {
                        await DBManager.removeContactMessages(Global.profile.currentAccount!.address!, session!.chatId!);
                        await DBManager.saveSessionObject(session!);
                        setState(() {
                          session?.lastMessage = "";
                          session?.messageNickname = "";
                          refresh = true;
                        });
                        session?.event = 2;
                        WebSocketManager.sendSessionNotification(session);
                        if(session?.isManager() == true){
                          if(check == true){
                            Map<String,dynamic>? extras = {};
                            extras["clear"] = true;
                            MessageManager.sendMessage(context, "", session,msgType: 27,extras: extras,save: false);
                          }
                        }
                      });
                    },),
                ),


                Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),

                if(session?.isManager() == true)Container(
                  color: ColorStyle.white,
                  child: TabItem(title: LanguageLocalizations.of(context).auto_clear,
                    rightSubTitle: getDateStr(),
                    onTap: (){
                      showAutoClearHistory(context, LanguageLocalizations.of(context).select_auto_clear_history,session?.autoClearDays,(value) async {
                        if(session?.isManager() == true){
                          try{
                            showLoading(context);
                            await Api(context).chatGroupUpdate(Global.profile.currentAccount?.address, session?.chatId,crearDays: value);
                            Navigator.of(context).pop();
                          }catch(e){
                            Navigator.of(context).pop();
                            print(e);
                          }
                        }
                        setState(() {
                          session?.autoClearDays = value;
                          session?.otherAutoClearDays = value;
                        });
                        DBManager.saveSessionObject(session!);
                        session?.event = 2;
                        WebSocketManager.sendSessionNotification(session);
                        refresh = true;

                      });
                    },),
                ),



                Container(
                  height: 10,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),



                if(session?.join == true && session?.groupMaster != Global.profile.currentAccount?.address) Container(
                  height: 50,
                  width: double.infinity,
                  color: ColorStyle.pageBackgroundColor,
                  child: SmartButton(
                    child: Text(LanguageLocalizations.of(context).exit,style: TextStyle(color: ColorStyle.red),),
                    onPressed:  (){
                      showDeleteSession(context,LanguageLocalizations.of(context).sure_exit_group,(value) async {
                        try{
                          if(session?.type == 1){
                            await Api().chatGroupExit(Global.profile.currentAccount?.address, session?.chatId);
                          }else{
                            await Api().chatSessionDel(Global.profile.currentAccount?.address, session?.chatId);
                          }
                          session?.join = false;
                          if(value == true){
                            setState(() {
                              session?.lastMessage = "";
                              session?.messageNickname = "";
                              refresh = true;
                            });
                            session?.event = 3;
                            await DBManager.removeContactMessages(Global.profile.currentAccount!.address!, session!.chatId!);
                            await DBManager.removeSession(session!.id!);
                          }
                          WebSocketManager.sendSessionNotification(session);
                          Navigator.of(context).pop(true);
                        }catch(e){
                          print(e);
                        }

                      });
                    } ,
                  ),
                ),

                Container(
                  height: 1,
                  width: double.infinity,
                  color: ColorStyle.lineColor,
                ),


              ],
            ),
          ),
        )
    );

  }


  Future<void> getGroupInfo() async {
    try{
      var result = await Api(context).chatGroupInfo(Global.profile.currentAccount?.address, session?.chatId);
      setState(() {
        session?.memberNumber = result["joinNum"];
        session?.name = result["name"];
        session?.des = result["des"];
        session?.backImg = result["backImg"];
        session?.groupMaster = result["owner"];
        session?.groupAdmins = result["admins"];
        session?.groupVerify = result["verify"];
        session?.disableAddFriend = result["addFriend"] == 0;
        session?.otherAutoClearDays = result["crearDays"];
        if(!TextUtils.isEmpty(result["avatar"])){
          session?.avatar = result["avatar"];
        }
        session?.event = 2;
      });
      WebSocketManager.sendSessionNotification(session);
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }



  void getUserInfoList() async {
    var result = await DBManager.getGroupAllContact("${Global.profile.currentAccount!.address! + session!.chatId.toString()}", Global.profile.currentAccount!.address!);
    if(result != null){
      setState(() {
        _userList = jsonDecode(result);
      });
    }

    List userList = await Api(context).chatGroupUserList(Global.profile.currentAccount?.address, session?.chatId);
    userList.forEach((element){
      DBManager.saveGroupContact(element["address"], element);
    });
    setState(() {
      _userList = userList;
    });
    await DBManager.saveGroupAllContact("${Global.profile.currentAccount!.address! + session!.chatId.toString()}", userList, Global.profile.currentAccount!.address!);
  }

  void saveGroupContact(dynamic element) async {
    await DBManager.saveGroupContact(element["address"], element);
  }


  String getDateStr(){
    switch(session?.autoClearDays){
      case 0:
        return LanguageLocalizations.of(context).no_clear;
      case 1:
        return LanguageLocalizations.of(context).one_day;
      case 3:
        return LanguageLocalizations.of(context).three_day;
      case 7:
        return LanguageLocalizations.of(context).one_week;
      case 30:
        return LanguageLocalizations.of(context).one_month;
    }
    return "";
  }

}



