import 'dart:async';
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
import 'package:FlutterProject/common/widget.dart';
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
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/bottom_sheet.dart';
import '../common/message_manager.dart';
import '../common/style/common_style.dart';
import '../models/contact.dart';
import '../models/message.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_button.dart';
import '../widgets/smart_text_field.dart';


class SessionInfoScreen extends StatefulWidget {

  SessionInfoScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionInfoScreenState();

}

class _SessionInfoScreenState extends State<SessionInfoScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;
  Session? session;
  Message? message;
  List<String?> momentImages = [];

  bool topping = false;

  @override
  void initState() {
    session = widget.arguments?["session"];
    topping = session?.level == 99;
    super.initState();
    getMoments();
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
        backgroundColor: ColorStyle.cardBackgroundColor,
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
                  height: 90,
                  margin: EdgeInsets.only(bottom: 15),
                  padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                  color: ColorStyle.pageBackgroundColor,
                  child: Row(
                    children: [
                      ClipRRect(
                        child: SessionAvatar(session),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      Container(width: 15,),
                      Expanded(
                          child: Column(
                            children: [
                              Text("${session?.name}",style: TextStyle(fontSize: 20,fontWeight: FontWeight.w500),),
                              Container(height: 5,),
                              // Text(TextUtils.simplifyAddress(session?.contact),style: Constant.subText,),
                              RichText(
                                text: TextSpan(
                                  style: TextStyle(fontSize: 16,color: ColorStyle.hintTextColor),
                                  children: [
                                    TextSpan(
                                      style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black),
                                      text: session?.contact?.substring(0,6)
                                    ),
                                    TextSpan(
                                        text: session?.contact?.substring(6,18)
                                    ),
                                    TextSpan(
                                        text: '\n'
                                    ),
                                    TextSpan(
                                        style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black),
                                        text: session?.contact?.substring(18,24)
                                    ),
                                    TextSpan(
                                        text: session?.contact?.substring(24,session!.contact!.length!-6)
                                    ),
                                    TextSpan(
                                        style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black),
                                        text: session?.contact?.substring(session!.contact!.length!-6,session!.contact!.length)
                                    ),
                                  ]
                                ),
                              ),
                            ],
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                          )
                      ),

                    ],
                  ),
                ),

                // Container(
                //   margin: EdgeInsets.only(bottom: 15),
                //   child: TabItem(title: LanguageLocalizations.of(context).moments,
                //       icon: Image.asset("images/icon_moments.png",color: ColorStyle.white,),
                //       leftSubWidget: momentPreviews(),
                //       height: 70,
                //       onTap: (){
                //
                //     Contact contact = Contact();
                //     contact.address = session?.contact;
                //     contact.nickname = session?.getNickname();
                //     contact.avatar = session?.avatar;
                //     Navigator.of(context).pushNamed("moments_of_user",arguments: {"contact":contact});
                //   }),
                // ),

                if(session?.contact != Global.profile.currentAccount?.address)Container(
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
                if(session?.contact != Global.profile.currentAccount?.address)Container(
                  margin: EdgeInsets.only(top: 15),
                  child: TabItem(
                    title: LanguageLocalizations.of(context).remark,
                    rightSubTitle: session?.nickname ?? "",
                    onTap: (){
                      showEnterText(context,content: session?.nickname ?? "",title: LanguageLocalizations.of(context).modify_remark,checkEmpty: false,onConfirm: (value) async {

                        try{
                          showLoading(context);
                          await Api().chatUserRemark(Global.profile.currentAccount?.address, session?.chatId, session?.contact, value);
                          setState(() {
                            session?.nickname = value;
                            DBManager.saveSessionObject(session!);
                          });
                          Navigator.of(context).pop();
                        }catch(e){
                          Navigator.of(context).pop();
                        }
                      });
                    },
                  ),
                ),
                if(session?.contact != Global.profile.currentAccount?.address)Container(
                  margin: EdgeInsets.only(bottom: 15,top: 15),
                  color: ColorStyle.cardBackgroundColor,
                  child: Column(
                    children: [
                      Container(
                        child: TabItem(title: LanguageLocalizations.of(context).share_card,onTap: () {
                          showShareToSession(context,onSelected: (value) async {
                            Message message = Message();
                            message.from = value?.owner;
                            message.to = value?.contact;
                            message.cmd = 11;
                            message.chatId = value?.chatId;
                            message.groupId = value?.contact;
                            message.msgType = 9;
                            message.chatType = value?.type;
                            message.createTime = DateTime.now().millisecondsSinceEpoch;
                            // message.avatar = value?.avatar;
                            message.msgId = Uuid().v1();
                            // message.avatarBytes = value?.avatarBytes;
                            message.content = session?.contact;
                            message.extras["nickname"] = Global.profile.currentAccount?.name;
                            message.extras["chatId"] = value?.chatId;
                            WebSocketManager.sendMessage(message);
                            value?.setLastMessage(message, context);
                            await DBManager.saveMessageObject(message);
                            await DBManager.saveSessionObject(value!);
                            WebSocketManager.sendSessionNotification(value);
                            Navigator.pushNamedAndRemoveUntil(
                                context,
                                'session',
                                ModalRoute.withName('/'),arguments:  {"session":value}
                            );

                          });
                        },),
                      ),
                      Container(height: 1,color: ColorStyle.lineColor,margin: EdgeInsets.only(left: 0),),

                      Container(
                        child: TabItem(title: LanguageLocalizations.of(context).clear_chat_record,onTap: (){

                          bool? check = false;
                          var view = StatefulBuilder(builder: (c,state){
                            return Container(
                              alignment: Alignment.center,
                              padding: EdgeInsets.all(15),
                              child: Column(
                                children: [
                                  Text(LanguageLocalizations.of(context).sure_clear_chat_record),
                                  Container(height: 10,),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Checkbox(value: check, onChanged: (value){
                                        state(() {
                                          check = value;
                                        });
                                      }),
                                      Text(sprintf(LanguageLocalizations.of(context).simultaneously_delete_message,[session?.getName(context)]),style: TextStyle(fontSize: 14)),
                                    ],
                                  )
                                ],
                              ),
                            );
                          });
                          showConfirmModalBottomSheet(context,LanguageLocalizations.of(context).sure_clear_chat_record,customWidget: view,callback: () async {
                            await DBManager.removeContactMessages(Global.profile.currentAccount!.address!, session!.chatId!);
                            await DBManager.saveSessionObject(session!);
                            setState(() {
                              session?.lastMessage = "";
                              session?.messageNickname = "";
                              session?.event = 2;
                              WebSocketManager.sendSessionNotification(session);
                              refresh = true;
                            });
                            if(check == true){
                              Map<String,dynamic>? extras = {};
                              extras["clear"] = true;
                              MessageManager.sendMessage(context, "", session,msgType: 27,extras: extras,save: false);
                            }
                          });


                        },),
                      ),
                      Container(height: 1,color: ColorStyle.lineColor,margin: EdgeInsets.only(left: 0),),

                      Container(
                        child: TabItem(title: LanguageLocalizations.of(context).auto_clear,
                          rightSubTitle: getDateStr(),
                          onTap: (){
                            showAutoClearHistory(context, LanguageLocalizations.of(context).select_auto_clear_history,session?.autoClearDays,(value)async{
                              try{
                                showLoading(context);
                                await Api(context).chatConfig(Global.profile.currentAccount?.address, session?.chatId,clearDays: value);
                                Navigator.of(context).pop();
                              }catch(e){
                                Navigator.of(context).pop();
                                print(e);
                              }
                              setState(() {
                                session?.autoClearDays = value;
                              });
                              DBManager.saveSessionObject(session!);
                              session?.event = 2;
                              WebSocketManager.sendSessionNotification(session);
                              refresh = true;
                            });
                        },),
                      ),
                    ],
                  ),
                ),


                if(session?.contact != Global.profile.currentAccount?.address && session?.join == true) Container(
                  height: 50,
                  width: double.infinity,
                  color: ColorStyle.pageBackgroundColor,
                  child: SmartButton(
                    child: Text(LanguageLocalizations.of(context).delete_session,style: TextStyle(color: ColorStyle.red),),
                    onPressed:  (){
                      showDeleteSession(context,LanguageLocalizations.of(context).sure_delete_session,(value) async {
                        try{
                          await Api().chatSessionDel(Global.profile.currentAccount?.address, session?.chatId);
                        }catch(e){
                          print(e);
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
                          await DBManager.removeChatIdSession(Global.profile.currentAccount!.address!,session!.chatId!);
                        }
                        WebSocketManager.sendSessionNotification(session);
                        Navigator.of(context).pop(true);
                      });
                    } ,
                  ),
                ),
                Container(height: 15),

                if(session?.contact != Global.profile.currentAccount?.address) Container(
                  height: 50,
                  width: double.infinity,
                  color: ColorStyle.pageBackgroundColor,
                  child: SmartButton(
                    child: Text(LanguageLocalizations.of(context).chat,),
                    onPressed:  (){
                      Navigator.pushNamedAndRemoveUntil(
                          context,
                          'session',
                          ModalRoute.withName('/'),arguments:  {"session":session}
                      );
                    } ,
                  ),
                ),




              ],
            ),
          ),
        )
    );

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

  Widget momentPreviews(){
    int index = 0;
    return Row(
      children: momentImages.map((e) {
        if(index > 3) return Container();
        index++;
        return Container(
          margin: EdgeInsets.only(right: 5),
          child: CachedNetworkImage(
            width: 36,
            height: 36,
            imageUrl: e!,
            fit: BoxFit.cover,
            placeholder: (context, url) => Icon(Icons.image),
            errorWidget: (context, url, error) => Icon(Icons.image),
          ),
        );
      }).toList(),
    );
  }


  Future<void> getMoments() async {

    try{
      var result = await Api(context).friendCircleOfUser(address: Global.profile.currentAccount?.address,
        userAddress: session?.contact,
        pageNum: 1,
      );

      result?.list?.forEach((element) {
        element?.imageList?.forEach((element) {
          momentImages.add(element);
        });
      });
      setState(() {

      });
    }catch(e){
      print(e);
    }

  }

}




