import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'dart:ui';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/notice.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:popup_menu/popup_menu.dart';
import 'package:provider/provider.dart';
import 'package:flutter/widgets.dart';

import '../common/api.dart';
import '../common/bottom_sheet.dart';
import '../common/db_manager.dart';
import '../common/session_manager.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../models/account.dart';
import '../models/event_bus.dart';
import '../models/message.dart';
import '../models/session.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/smart_button.dart';


class ChatScreen extends StatefulWidget {

  @override
  State createState() => _ChatScreenState();

}

class _ChatScreenState extends State with RouteAware, WidgetsBindingObserver,AutomaticKeepAliveClientMixin,TickerProviderStateMixin   {


  List<Session> sessions = [];
  GlobalKey menuKey = GlobalKey();
  PopupMenu? menu;
  Account? currentAccount = Global.profile.currentAccount;

  late WebSocketMessageListener webSocketMessageListener;

  @override
  void initState() {
    // DBManager.removeAllSession();
    webSocketMessageListener = (object) async {
      if(object is Session){
        print("object is Session");
        print(object.event);
        print(jsonEncode(object));
        
        Session? session;
        sessions.forEach((element) {
          if(element.chatId == object.chatId){
            session = element;
          }
        });

        switch(object.event){
          case 1:
          case 2:
            if(session != null){
              if(!TextUtils.isEmpty(object.name)){
                session?.name = object.name;
              }
              if(object.time == null){
                object.time = DateTime.now().millisecondsSinceEpoch;
              }
              session?.time = object.time;
              session?.lastMessage = object.lastMessage;
              session?.memberNumber = object.memberNumber;
              session?.messageNickname = object.messageNickname;
              session?.unreadCount = object.unreadCount;
              session?.level = object.level;
              session?.autoClearDays = object.autoClearDays;
              session?.reminder = object.reminder;
              if(!TextUtils.isEmpty(object.contact)){
                session?.contact = object.contact;
              }
              session?.online = object.online;
              session?.groupVerify = object.groupVerify;
              session?.groupAdmins = object.groupAdmins;
              session?.lastLoginTime = object.lastLoginTime;
              session?.mute = object.mute;
              session?.join = object.join;
              // if(session?.avatarBytes == null){
              //   if(!TextUtils.isEmpty(session?.avatar) && !session!.avatar!.startsWith("https")){
              //     session?.avatarBytes = base64Decode(session!.avatar!);
              //   }
              // }
              sessions[sessions.indexOf(session!)] = session!;
            }else{
              sessions.insert(0, object);
              // SessionManager.loadGroupInfo(session);
            }
            break;
          case 3:
            sessions.remove(session);
            break;
          case 4:
            sessions.forEach((element) {
              element.unreadCount = 0;
              element.lastMessage = "";
              element.messageNickname = "";

              DBManager.saveSessionObject(element);
            });
            break;
          case 5:
            getGroupApplyList(setupTime: true);
            break;
          case 6:
            session?.mute = object.mute;
            if(session!= null){
              print("save-SessionObject111");
              DBManager.saveSessionObject(session!);
            }
            break;
          case 7:
            getEnvelopeInfo(setupTime: true);
            break;
        }

        sessions.sort((a, b) => b.time!.compareTo(a.time!));
        sessions.sort((a, b) => b.level!.compareTo(a.level!));
        updateUnreadCount();
        Global.sessions = sessions;
        setState(() {});
      }
    };
    WebSocketManager.addMessageListener(webSocketMessageListener);
    Future.delayed(Duration(milliseconds: 100),(){
      getSessions();
      getNoticeInfo();
      getGroupApplyList();
      getEnvelopeInfo();
      Global.profile.currentAccount?.getMomentsMsgCount();
    });
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void updateUnreadCount(){
    int unreadCount = 0;
    sessions.forEach((element) {
      unreadCount = (element.unreadCount ?? 0) + unreadCount;
    });
    Global.profile.currentAccount?.unreadCount = unreadCount;
    // print("未读数量4 ${unreadCount}");
    Provider.of<UserModel>(context, listen: false).account = Global.profile.currentAccount;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    routeObserver.unsubscribe(this);
    WebSocketManager.removeMessageListener(webSocketMessageListener);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<UserModel>(
        builder: (BuildContext? context, UserModel? user, Widget? child) {
          if(currentAccount != user?.account){
            currentAccount = user?.account;
            getSessions();
            getNoticeInfo();
            getGroupApplyList();
            getEnvelopeInfo();
          }
      return Scaffold(
        body: GestureDetector(
          onTap: (){
            menu?.dismiss();
            menu = null;
          },
          child: Container(
            margin: EdgeInsets.only(top: 0),
            width: double.infinity,
            height: double.infinity,
            color: ColorHolder.background,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Container(height: 35,),

                    Container(
                      padding: EdgeInsets.all(15),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          GestureDetector(
                            child: Container(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    child: AccountAvatar(user?.account),
                                    decoration: BoxDecoration(
                                        color: ColorStyle.white,
                                        borderRadius: BorderRadius.circular(50),
                                        border: Border.all(color: ColorStyle.lineColor,width: 2)
                                    ),
                                  ),
                                  Container(width: 8,),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Column(
                                            children: [
                                              Text(subString(user?.account?.name, 10) ?? "",style: TextStyle(fontWeight: FontWeight.normal,fontSize: 14),),
                                              if(user?.account?.type == "1") Text(LanguageLocalizations.of(context).observer_wallet,style: TextStyle(color: ColorHolder.blue),),
                                            ],
                                          ),
                                          Image.asset("icon_arrow_down.png".getAsset())

                                        ],
                                      ),
                                      Row(
                                        children: [
                                          // Text(TextUtils.simplifyAddress2(user?.account?.getAddress()),style: TextStyle(fontSize: 12,color: ColorHolder.subText),),
                                          Text(LanguageLocalizations.of(context).switching_identities,style: TextStyle(fontSize: 12,color: ColorHolder.subText),),
                                        ],
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                            onTap: (){
                              selectAccount();
                            },
                          ),
                          ValueListenableBuilder<bool>(
                            valueListenable: Global.chatLoadingNotifier,
                            builder: (context, isLoading, child) {
                              return isLoading ? Align(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(LanguageLocalizations.of(context).loading,style: TextStyle(color: ColorHolder.text,fontSize: 16),),
                                    SizedBox(width: 5,),
                                    SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          color: ColorStyle.tbRed,
                                          strokeWidth: 2,
                                          backgroundColor: Colors.grey[200],
                                        )
                                    )
                                  ],
                                ),
                                alignment: Alignment.center,
                              ) : SizedBox.shrink();
                            },
                          ),
                          Align(
                            child: GestureDetector(
                              key: menuKey,
                              child: Container(
                                width: 30,
                                height: 30,
                                alignment: Alignment.center,
                                child: Stack(
                                  children: [
                                    Align(
                                      child: Image.asset("images/icon_add.png",color: ColorHolder.icon,),
                                      alignment: Alignment.center,
                                    ),
                                    if(user != null && user.account != null && user.account!.momentsNewsCount != null && user.account!.momentsNewsCount! > 0)Positioned(
                                        top: 1,
                                        right: 1,
                                        child: Container(
                                          child: Text("${user.account?.momentsNewsCount ?? ''}",style: TextStyle(color: ColorStyle.white,fontSize: 8),),
                                          constraints: BoxConstraints(minHeight: 16, minWidth: 16),
                                          decoration: BoxDecoration(
                                            color: ColorStyle.red,
                                            borderRadius: BorderRadius.circular(50),
                                          ),
                                          padding: EdgeInsets.all(3),
                                          alignment: Alignment.center,
                                        )
                                    )
                                  ],
                                ),
                              ),
                              onTap: (){
                                showAppbarMenu();
                              },
                            ),
                            alignment: Alignment.centerRight,
                          )
                        ],
                      ),
                    ),

                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(topRight: Radius.circular(0),topLeft: Radius.circular(0)),
                        child: Container(
                          color: ColorStyle.pageBackgroundColor,
                          child: sessions.length > 0 ? ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: sessions.length,
                              itemBuilder: (context,index){
                                Session session = sessions[index];
                                if(session.type == 21){
                                  session.lastMessage = LanguageLocalizations.of(context).group_apply_notice;
                                  session.name = LanguageLocalizations.of(context).have_group_apply_notice;
                                }
                                if(session.type == 22){
                                  session.lastMessage = LanguageLocalizations.of(context).wallet_pay;
                                  session.name = LanguageLocalizations.of(context).envelope_expired_notice;
                                }
                                // if(session.type == 21){
                                //   if(session.unreadCount == 0){
                                //     return Container();
                                //   }
                                // }
                                session.key = GlobalKey();
                                return SmartButton(
                                  key: session.key,
                                  height: 70,
                                  backgroundColor: session.level == 99 ? ColorHolder.buttonGray : ColorHolder.buttonWhite,
                                  focusColor: session.level == 99 ? ColorHolder.buttonGrayOn : ColorHolder.buttonWhiteOn,
                                  child: Container(
                                    height: 70,
                                    padding: EdgeInsets.fromLTRB(15, 0, 0, 0),
                                    child: Row(
                                      children: [
                                        Stack(
                                          children: [
                                            ClipRRect(
                                              child: Container(
                                                child: SessionAvatar(session,width: 50,height: 50,radius: 10),
                                                width: 50,
                                                height: 50,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            // if (session.getAutoClearDays() != 0) Positioned(
                                            //   child: Image.asset("images/icon_auto_clear_${session.getAutoClearDays()}.png"),
                                            //   right: 0,
                                            //   bottom: 0,
                                            // )
                                            if (session.type == 1) Positioned(
                                              child: Image.asset("images/img_group.png",width: 20,height: 20),
                                              right: 0,
                                              bottom: 0,
                                            )
                                          ],
                                        ),
                                        Container(width: 15,),
                                        Expanded(
                                            child: Container(
                                              padding: EdgeInsets.fromLTRB(0, 10, 15, 10),
                                              decoration: BoxDecoration(
                                                  border: Border(bottom: BorderSide(color: ColorStyle.lineColor,width: 1))
                                              ),
                                              child: Column(
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(child: Text(session.getName(context) ?? "",style: TextStyle(
                                                          color: session.type == 1 ? ColorHolder.text : (TextUtils.isEmpty(session.nickname) ? ColorHolder.text:ColorHolder.text ),
                                                          fontWeight: FontWeight.w500,
                                                          fontFamily: Global.fontFamily,
                                                          fontSize: 16
                                                      ),maxLines: 1,overflow: TextOverflow.ellipsis,)),
                                                      Container(width: 20,),
                                                      Text(createTime(session.time ?? 0),style: Constant.subText,),
                                                    ],
                                                  ),
                                                  Expanded(child: Container()),
                                                  Row(
                                                    children: [
                                                      Expanded(child: Text(( !TextUtils.isEmpty(session.messageNickname) ? (session.messageNickname! + "：") : "") + session.getLastMessage(),style:
                                                        TextStyle(
                                                            color: TextUtils.isEmpty(session.lastMessage) && session.getAutoClearDays() > 0 ? ColorHolder.subText : ColorHolder.subText,fontFamily: Global.fontFamily),
                                                            maxLines: 1,overflow: TextOverflow.ellipsis,
                                                          )
                                                      ),
                                                      Container(width: 50,),
                                                      if(session.unreadCount != null && session.unreadCount! > 0)Container(
                                                        child: Text(session.unreadCount == null || session.unreadCount == 0  ? ""  : (session.unreadCount! > 99 ? "99+" : "${session.unreadCount}"),style: TextStyle(color: ColorStyle.white,fontSize: 10),),
                                                        constraints: BoxConstraints(minHeight: 20, minWidth: 20),
                                                        decoration: BoxDecoration(
                                                          color: ColorStyle.red,
                                                          borderRadius: BorderRadius.circular(50),
                                                        ),
                                                        padding: EdgeInsets.all(3),
                                                        alignment: Alignment.center,
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            )
                                        )
                                      ],
                                    ),
                                  ),
                                  onLongPress : () {
                                    showMessageMenu(session);
                                  },
                                  onPressed: () async {
                                    if(Global.chatLoading){
                                      return;
                                    }
                                    if(session.type == 20){
                                      setState(() {
                                        session.unreadCount = 0;
                                      });
                                      updateUnreadCount();
                                      Global.sessions = sessions;
                                      await DBManager.saveSessionObject(session);
                                      await Navigator.of(context).pushNamed("notice");
                                      return;
                                    }
                                    if(session.type == 21){
                                      setState(() {
                                        session.unreadCount = 0;
                                      });
                                      updateUnreadCount();
                                      Global.sessions = sessions;
                                      await DBManager.saveSessionObject(session);
                                      await Navigator.of(context).pushNamed("session_group_apply",arguments: {"session":session});
                                      return;
                                    }
                                    if(session.type == 22){
                                      setState(() {
                                        session.unreadCount = 0;
                                      });
                                      updateUnreadCount();
                                      Global.sessions = sessions;
                                      await DBManager.saveSessionObject(session);
                                      await Navigator.of(context).pushNamed("wallet_notice",arguments: {"session":session});
                                      return;
                                    }
                                    await Navigator.of(context).pushNamed('session',arguments:  {"session":session});
                                    session.unreadCount = 0;
                                    if(sessions.contains(session)){
                                      await DBManager.saveSessionObject(session);
                                      WebSocketManager.sendSessionNotification(session);
                                    }
                                  },
                                );
                              }
                          ) : EmptyDataView(context!),
                        ),
                      ),
                    ),

                  ],
                ),
                if(user?.account?.type == "1" || user?.network?.isSupportChat() == false) BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(color: ColorStyle.white.withAlpha(100),),
                ),
                if(user?.account?.type == "1"|| user?.network?.isSupportChat() == false) Align(
                  child: Align(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset("images/img_cant.png",width: 50,height: 50,),
                        SizedBox(height: 20,),
                        Text(LanguageLocalizations.of(context).observe_cant_use_chat)
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      );
    });
  }





  void showAppbarMenu(){
    var size = 30.0;
    menu = PopupMenu(
        config: MenuConfig(
          itemHeight: 50,
          itemWidth: 150,
          type: MenuType.list,
          backgroundColor: ColorHolder.themeLight,
          lineColor: ColorStyle.lineColor,
        ),
        items: [
          MenuItem(title: LanguageLocalizations.of(context).add_friend,image: Container(
            width: size,
            height: size,
            child: Image.asset("images/icon_add_friend.png",color: Colors.white,),
          ),textStyle: TextStyle(color: Colors.white)),
          MenuItem(title: LanguageLocalizations.of(context).create_group_chat,image: Container(
            width: size,
            height: size,
            child: Image.asset("images/icon_create_group_chat.png",color: Colors.white),
          ),textStyle: TextStyle(color: Colors.white)),
          MenuItem(title: LanguageLocalizations.of(context).scan,image: Container(
            width: size,
            height: size,
            child: Image.asset("images/icon_chat_scan.png",color: Colors.white),
          ),textStyle: TextStyle(color: Colors.white)),

          // MenuItem(title: LanguageLocalizations.of(context).contacts_book,image: Container(
          //   width: size,
          //   height: size,
          //   child: Image.asset("images/icon_contacts_book.png",color: ColorStyle.white),
          // ),textStyle: TextStyle(color: ColorStyle.white)),
          // MenuItem(title: LanguageLocalizations.of(context).moments,image: Container(
          //   width: size,
          //   height: size,
          //   child: Stack(
          //     children: [
          //       Align(
          //         child: Image.asset("images/icon_ins.png",color: ColorStyle.white),
          //         alignment: Alignment.center,
          //       ),
          //
          //       if(Global.profile.currentAccount != null && Global.profile.currentAccount != null && Global.profile.currentAccount!.momentsNewsCount != null && Global.profile.currentAccount!.momentsNewsCount! > 0)Positioned(
          //           top: 2,
          //           right: 2,
          //           child: Container(
          //             child: Text("${Global.profile.currentAccount!.momentsNewsCount}",style: TextStyle(color: ColorStyle.white,fontSize: 8),),
          //             constraints: BoxConstraints(minHeight: 16, minWidth: 16),
          //             decoration: BoxDecoration(
          //               color: ColorStyle.red,
          //               borderRadius: BorderRadius.circular(50),
          //             ),
          //             padding: EdgeInsets.all(3),
          //             alignment: Alignment.center,
          //           )
          //       )
          //     ],
          //   ),
          // ),textStyle: TextStyle(color: ColorStyle.white)),

        ],
        onClickMenu: (item) async {
          if(item.menuTitle == LanguageLocalizations.of(context).add_friend){
            Navigator.of(context).pushNamed("add_friend");
          }
          if(item.menuTitle == LanguageLocalizations.of(context).create_group_chat){
            createGroupChat();
          }
          if(item.menuTitle == LanguageLocalizations.of(context).scan){
            toScanQRCode(context);
          }
          if(item.menuTitle == LanguageLocalizations.of(context).contacts_book){
            Navigator.of(context).pushNamed("contacts_book");
          }
          if(item.menuTitle == LanguageLocalizations.of(context).moments){
            Navigator.of(context).pushNamed("moments");
          }
        },
        onDismiss: (){

        },
        context: context);

    menu?.show(widgetKey: menuKey);
  }


  void showMessageMenu(Session session){
    menu = PopupMenu(
        config: MenuConfig(
          itemHeight: 50,
          itemWidth: 90,
          type: MenuType.grid,
          backgroundColor: ColorHolder.card,
          lineColor: ColorStyle.lineColor,
        ),
        items: [
          MenuItem(title: session.level == 99 ? LanguageLocalizations.of(context).cancel_topping : LanguageLocalizations.of(context).topping,textStyle: TextStyle(fontSize: 14)),
          MenuItem(title: LanguageLocalizations.of(context).delete,textStyle: TextStyle(fontSize: 14)),
        ],
        onClickMenu: (item) async {
          if(item.menuTitle == LanguageLocalizations.of(context).delete){
            sessions.remove(session);
            await DBManager.removeSession(session.id!);
            await DBManager.removeContactMessages(Global.profile.currentAccount!.address!,session.chatId!);
            setState(() {});
            updateUnreadCount();
          }
          if(item.menuTitle == LanguageLocalizations.of(context).topping || item.menuTitle == LanguageLocalizations.of(context).cancel_topping){
            session.level = session.level != 99 ? 99 : 0;
            await DBManager.saveSessionObject(session);
            session.event = 2;
            WebSocketManager.sendSessionNotification(session);
            setState(() {});
          }

        },
        onDismiss: (){

        },
        context: context);

    menu?.show(widgetKey: session.key);
  }

  Future<void> getSessions() async {
    sessions.clear();
    // List<Object?>? list = await DBManager.getAllSessions();
    List<Object?>? list = await DBManager.getSessions(currentAccount!.address!);
    // List<Object?>? list = await DBManager.getSessions("0xf69cddbf35bf0417954debe68db0372acda85656");
    list?.forEach((element) {
      if(element is String){
        Session session = Session.fromJson(jsonDecode(element));
        if (session.time == null) {
          session.time = DateTime.now().millisecondsSinceEpoch;
        }
        if(session.owner == null){
          DBManager.removeSession(session.id!);
        }
        session.createColor();
        if(session.id == null){
          DBManager.removeChatIdSession(Global.profile.currentAccount!.address!,session.chatId!);
        }else{

          bool have = false;
          sessions.forEach((element) {
            if(element.chatId == session.chatId){
              have = true;
            }
          });
          if(!have){
            sessions.add(session);
          }
          if(session.type == 1){
            getMute(session.chatId);
          }
        }
      }
    });


    for(int i = 0;i<sessions.length;i++){
      await sessions[i].autoClearMessage();
      await sessions[i].updateLastMessage();
    }
    sessions.sort((a, b) => b.time!.compareTo(a.time!));
    sessions.sort((a, b) => b.level!.compareTo(a.level!));
    Global.sessions = sessions;
    setState(() {});
    updateUnreadCount();
  }


  void createGroupChat() async {
    var _context = context;
    showSelectContact(_context,onSelect: (list) async {
      try{
        showLoading(_context);
        List<String?> addressList = [];
        String groupName = "";
        list?.forEach((element) {
          addressList.add(element?.contact);
          if(addressList.length < 4){
            groupName = groupName + element!.name! + ",";
          }
        });
        groupName = groupName.substring(0,groupName.length-1);
        var result = await Api(_context).chatGroupCreate(Global.profile.currentAccount?.address, addressList,name: groupName);
        Session session = Session();
        session.name = groupName;
        session.chatId = result["chatId"];
        session.memberNumber = result["joinNum"];
        session.avatar = result["avatar"];
        session.type = result["chatType"];
        session.lastMessage = "";
        session.owner = Global.profile.currentAccount?.address;
        session.time = DateTime.now().millisecondsSinceEpoch;
        Color color = Color.fromARGB(
          255,
          Random.secure().nextInt(200),
          Random.secure().nextInt(200),
          Random.secure().nextInt(200),
        );
        session.color = color.value;
        await DBManager.saveSessionObject(session);
        sessions.insert(0, session);
        Navigator.of(context).pop();
        setState(() {});
      }catch(e){
        Navigator.of(context).pop();
        print(e);
      }
    },mixCount: 2,maxCount: 99);
  }


  String createTime(int time){
    var today = timestampToYMD(DateTime.now().millisecondsSinceEpoch);
    var date = timestampToYMD(time);
    if(today == date){
      return timestampToHM(time);
    }
    var dateTime = DateTime.now();
    dateTime = dateTime.subtract(Duration(days: 1));
    var yesterday = timestampToYMD(dateTime.millisecondsSinceEpoch);
    if(yesterday == date){
      return LanguageLocalizations.of(context).yesterday + " " +timestampToHM(time);
    }
    return timestampToYMDHM(time);
  }

  void getGroupApplyList({bool setupTime = false}) async {
    try{
      var result = await Api().groupApplyList(Global.profile.currentAccount!.address!);
      Session? session;
      sessions.forEach((element) {
        if(element.type == 21){
          session = element;
        }
      });
      if(session == null){
        session = new Session();
        session?.time = DateTime.now().millisecondsSinceEpoch;
      }
      if(setupTime){
        session?.unreadCount = (session?.unreadCount ?? 0)+1;
      }
      session?.lastMessage = LanguageLocalizations.of(context).group_apply_notice;
      session?.name = LanguageLocalizations.of(context).have_group_apply_notice;
      session?.type = 21;
      session?.owner = Global.profile.currentAccount?.address;
      session?.chatId = -2;
      session?.avatar = null;
      await DBManager.saveSessionObject(session!);
      WebSocketManager.sendSessionNotification(session);
    }catch(e){
      print(e);
    }
  }

  void getEnvelopeInfo({bool setupTime = false}) async {
    try{
      var result = await Api().envelopeExpiredCount(Global.profile.currentAccount!.address!);
      Session? session;
      sessions.forEach((element) {
        if(element.type == 22){
          session = element;
        }
      });
      if(session == null){
        session = new Session();
        session?.time = DateTime.now().millisecondsSinceEpoch;
        session?.unreadCount = result;
      }
      if(setupTime){
        session?.unreadCount = (session?.unreadCount ?? 0)+1;
      }
      session?.lastMessage = LanguageLocalizations.of(context).wallet_pay;
      session?.name = LanguageLocalizations.of(context).envelope_expired_notice;
      session?.type = 22;
      session?.owner = Global.profile.currentAccount?.address;
      session?.chatId = -3;
      session?.avatar = null;
      await DBManager.saveSessionObject(session!);
      WebSocketManager.sendSessionNotification(session);
    }catch(e){
      print(e);
    }
  }

  void getNoticeInfo() async {
    try{
      var result = await Api().getNoticeInfo(Global.profile.currentAccount!.address!);
      Session? session;
      sessions.forEach((element) {
        if(element.type == 20){
          session = element;
        }
      });
      if(session == null){
        session = new Session();
      }
      session?.time = DateTime.parse(result["lastSendTime"]).millisecondsSinceEpoch;
      session?.lastMessage = result["name"];
      session?.unreadCount = result["notReadCount"];
      // session?.name = LanguageLocalizations.of(context).notice;
      session?.name = 'TOKENBUFF';
      session?.type = 20;
      session?.owner = Global.profile.currentAccount?.address;
      session?.chatId = -1;
      session?.avatar = null;
      await DBManager.saveSessionObject(session!);
      WebSocketManager.sendSessionNotification(session);



      bool isHavetbGroup = false;
      sessions.forEach((element) {
        if(element.chatId == 5342){
          isHavetbGroup = true;
        }
      });
      if(!isHavetbGroup){
        print('加群');
        try{
          await Api(context).chatJoin(Global.profile.currentAccount?.address,chatType: 1,chatId: 5342);
          var result = await Api().chatGroupInfo(Global.profile.currentAccount?.address, 5342);
          Session? ns = Session();
          ns?.groupMaster = result["owner"];
          ns?.avatar = result["avatar"];
          ns?.memberNumber = result["joinNum"];
          ns?.backImg = result["backImg"];
          ns?.des = result["des"];
          ns?.chatId = result["chatId"];
          ns?.name = result["name"];
          ns?.type = 1;
          ns?.time = DateTime.now().millisecondsSinceEpoch;
          await DBManager.saveSessionObject(ns!);
          WebSocketManager.sendSessionNotification(ns);
        }catch(e){

        }
      }
    }catch(e){
      print(e);
    }
  }


  void getMute(int? chatId) async {
    try{
      var result = await Api().getGroupUserMute(Global.profile.currentAccount!.address!,Global.profile.currentAccount!.address!,chatId);
      Session? session;
      sessions.forEach((element) {
        if(element.chatId == chatId){
          session = element;
        }
      });
      if(session != null){
        session?.mute = result == 1;
        session?.event = 2;
        await DBManager.saveSessionObject(session!);
        WebSocketManager.sendSessionNotification(session);
      }
    }catch(e){
      print(e);
    }
  }


  void selectAccount(){
    showSelectAccount( context, onSelect: (value) async {
      // print("selectAccount:"+ value!.getAddress()!);
      await DBManager.saveAccount(value);
      Provider.of<UserModel>(context, listen: false).account = value;
      WebSocketManager.login(context);
    });
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  bool get wantKeepAlive => true;



}
