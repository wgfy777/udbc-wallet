import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/file_utils.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/chat_left_view.dart';
import 'package:FlutterProject/widgets/chat_right_view.dart';
import 'package:FlutterProject/widgets/media_thumbnail.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:popup_menu/popup_menu.dart';
import 'package:scroll_to_index/scroll_to_index.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';
import 'package:permission_handler/permission_handler.dart';

import '../common/bottom_sheet.dart';
import '../common/call_manager.dart';
import '../common/custom_cache_manager.dart';
import '../common/image_utils.dart';
import '../common/message_manager.dart';
import '../common/recorder.dart';
import '../common/video_utils.dart';
import '../common/web3_wallet.dart';
import '../models/coin.dart';
import '../models/transfer_record.dart';
import '../widgets/bar_pulse.dart';
import '../widgets/smart_audio_player.dart';
import '../common/style/common_style.dart';
import '../models/account.dart';
import '../models/message.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';
import '../widgets/smart_video_player.dart';
import 'package:image/image.dart' as Img;

enum Event {
  LongClick,
  Click,
  ShowMenu,
  PlayAudio,
  PlayVideo,
  Refresh,
  Resend,
  UserInfo,
  QuoteClick,
}

class SessionScreen extends StatefulWidget {

  SessionScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionScreenState();

}

class _SessionScreenState extends State<SessionScreen> with WidgetsBindingObserver {
  GlobalKey menuKey = GlobalKey();
  FocusNode _blankNode = FocusNode();
  FocusNode _enterTextNode = FocusNode();
  AutoScrollController _scrollController = new AutoScrollController(keepScrollOffset: false);
  TextEditingController messageController = TextEditingController();
  final TextEditingController _controller = TextEditingController();
  List<Message> messages = [];
  int bottomIndex = 0;
  bool isHoldTalk = false;
  late Recorder recorder = Recorder();
  late SmartAudioPlayer smartAudioPlayer = SmartAudioPlayer();
  String? enterText;
  String? audioPath;
  String? photoPath;
  Session? cardSession;
  bool? isRecording = false;
  bool? isRecordCancelActivate = false;
  bool? isRecordSendActivate = true;
  PopupMenu? menu;
  Session? session;
  var emojiSet = defaultEmojiSet.sublist(0,1);
  int startRecordTime = 0;
  int currentTime = 0;
  late Timer _timer;
  GlobalKey listViewKey = GlobalKey();
  double listViewHeight = 0;
  double listViewContentHeight = 0;
  List<dynamic>? callUser;
  Message? quoteMessage;
  bool showMoreCheckbox = false;


  late WebSocketMessageListener webSocketMessageListener;

  var dataLoading = false;

  @override
  void initState() {
    // DBManager.removeAllMessages();
    session = widget.arguments?["session"];
    session?.unreadCount = 0;
    Global.currentSession = session;
    DBManager.saveSessionObject(session!);
    WidgetsBinding.instance.addObserver(this);
    if(session?.type == 2){
      getUserInfo();
    }else if(session?.type == 1){
      getGroupInfo();
      getGroupNotice();
    }
    Future.delayed(Duration(milliseconds: 100),() async {
      getMessages();
    });

    _scrollController.addListener(() async {
      print(_scrollController.offset.toString() + " " +_scrollController.position.maxScrollExtent.toString());
      if(_scrollController.position.maxScrollExtent - _scrollController.offset <= MediaQuery.of(context).size.height * 2){
        // if(_scrollController.offset <= MediaQuery.of(context).size.height * 2){
        if(!dataLoading){
          dataLoading = true;
          await getMessages(loadMore: true);
          dataLoading = false;
        }
      }
    });

    webSocketMessageListener = (message) async {
      if(message is Message){
        if(message.chatId != session?.chatId)return;
        switch(message.msgType){
          case 11:
            messages.forEach((element) {
              if(element.msgId == message.msgId){
                print(message.msgId);
                element.revoke = true;
                setState(() {
                  element = element;
                });
                return;
              }
            });
            break;
          case 17:
          case 18:
            break;
          case 27:
            var msgIds = message.extras["msgIds"];
            var clear = message.extras["clear"];
            if(clear == true){
              messages.clear();
            }else{
              if(!TextUtils.isEmpty(msgIds)){
                var ids = msgIds.toString().split(",");
                ids.forEach((element) {
                  for(var i = messages.length -1;i > 0;i--){
                    var msg = messages[i];
                    if(msg.msgId == element){
                      messages.remove(i);
                    }
                  }
                });
              }
            }
            setState(() {});
            break;
          default:
            Message? item;
            messages.forEach((element) {
              if(element.msgId == message.msgId){
                item = element;
                element.status = message.status;
                element.createTime = message.createTime;
                element.progress = message.progress;
                element.envelopeOpened = message.envelopeOpened;
                setState(() {
                  element = element;
                });
                return;
              }
            });

            if(message.event == 2){
              if(item == null){
                return;
              }
            }


            if(item != null){
              return;
            }

            if(!message.isSelfSend()){
              if(message.status != 3){
                MessageManager.sendRead(message.chatId, message.msgId,msgType: 1);
              }
            }

            if(message.chatId == session?.chatId){
              session?.unreadCount = 0;
              session?.event = 2;
              WebSocketManager.sendSessionNotification(session);
              DBManager.saveSessionObject(session!);
            }

            addMessageToList(message);
            // messages.sort((a, b) => a.createTime!.compareTo(b.createTime!));
            if(TextUtils.isEmpty(message.avatar) || !message.avatar!.startsWith("http")){
              if(session?.type == 1){
                message.avatar = message.from;
              }else{
                if(message.from == session?.contact){
                  // message.avatarBytes = session?.avatarBytes;
                }
              }
            }
            setState(() {});
            SchedulerBinding.instance.addPostFrameCallback((_) {
              computeListViewContentHeight();
            });
            break;
        }
      }else if(message is Session){
        if(message.chatId == session?.chatId){
          session?.online = message.online;
          session?.notice = message.notice;
          session?.join = message.join;
        }
      }

    };
    WebSocketManager.addMessageListener(webSocketMessageListener);
    _timer = Timer.periodic(Duration(seconds: 1), (callback) async {
      setState(() {
        currentTime = DateTime.now().millisecondsSinceEpoch;
      });
      if(isRecording == true){
        if(currentTime - startRecordTime > 60000){
          audioPath = await recorder.stop();
          setState(() {
            isRecordCancelActivate = false;
            isRecording = false;
          });
          send(type: 4);
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      var renderBox = listViewKey.currentContext?.findRenderObject() as RenderBox;
      if(renderBox != null){
        setState(() {
          listViewHeight = renderBox.size.height;
          print("listViewHeight $listViewHeight");
        });
      }
    });
    if(!WebSocketManager.isConnected()){
      WebSocketManager.login(context);
    }
    super.initState();

  }

  @override
  void dispose() {
    recorder.dispose();
    smartAudioPlayer.dispose();
    _scrollController.dispose();
    _timer.cancel();
    Global.currentSession = null;
    WidgetsBinding.instance.removeObserver(this);
    WebSocketManager.removeMessageListener(webSocketMessageListener);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if(mounted){
        if(MediaQuery.of(context).viewInsets.bottom==0){
          // 关闭键盘
        }else{
          // 显示键盘
          // _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
          _scrollController.jumpTo(0);
        }
      }
    });
  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(
        appBar: Appbar(
            title:session?.getName(context) ?? LanguageLocalizations.of(context).session,
            titleWidget: session?.type == 2 ? Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(session?.getName(context) ?? LanguageLocalizations.of(context).session, style: TextStyle(color: ColorHolder.text, fontSize: 17)),
                Text(session?.online == 1 ? LanguageLocalizations.of(context).online : (session?.getLastLoginTime(context) ?? LanguageLocalizations.of(context).offline),style: TextStyle(fontSize: 14,color: session?.online == 1  ? ColorStyle.hintTextColor : ColorStyle.hintTextColor),),
              ],
            ) : null,
            backgroundColor: ColorStyle.pageBackgroundColor,
            actions: [
              GestureDetector(
                key: menuKey,
                child: Image.asset("images/icon_setting_setting.png",color: ColorHolder.icon,),
                onTap: () async {
                  dynamic result;
                  switch(session?.type){
                    case 1:
                      result = await Navigator.of(context).pushNamed("session_group_setup",arguments:{"session":session});
                      break;
                    case 2:
                      result = await Navigator.of(context).pushNamed("session_info",arguments: {"session":session});
                      break;
                  }
                  var s = await DBManager.getSession(Global.profile.currentAccount!.address!, session!.chatId!);
                  if(s == null){
                    Navigator.of(context).pop();
                  }
                  if(TextUtils.isEmpty(session?.lastMessage) == true){
                    messages.clear();
                  }
                  setState(() {
                    messages = messages;
                  });

                },
              ),
              Container(width: 15,)
            ]
        ).init(context),
        backgroundColor: ColorHolder.card,
        body: Container(
          color: ColorHolder.card.withAlpha(150),
          child: GestureDetector(
            onTap: () {
              FocusScope.of(context).requestFocus(_blankNode);
              setState(() {
                bottomIndex = 0;
              });
              menu?.dismiss();
              menu = null;
            },
            behavior: HitTestBehavior.translucent,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        ListView.builder(
                          key: listViewKey,
                          controller: _scrollController,
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          reverse: true,
                          // physics: ClampingScrollPhysics(),
                          itemCount: messages.length,
                          itemBuilder: (context,index){

                            Message? message = messages[index];
                            Message? previousMessage;
                            if(index != messages.length - 1) {
                              previousMessage = messages[index + 1];
                            }
                            return AutoScrollTag(
                              key: ValueKey(index),
                              controller: _scrollController,
                              index: index,
                              child: Column(
                                children: [
                                  Column(
                                    children: [
                                      if(previousMessage == null || message.createTime! - previousMessage.createTime! > 1000 * 60 * 2)Container(
                                        child: Text(createTime(message),style: Constant.subText,),
                                        margin: EdgeInsets.all(10),
                                      ),
                                      // if(message.shotTime)Container(
                                      //   child: Text(createTime(message),style: Constant.subText,),
                                      //   margin: EdgeInsets.all(10),
                                      // ),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if(showMoreCheckbox) GestureDetector(
                                            child: Container(
                                              width: 25,
                                              height: 25,
                                              decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(50),
                                                  border: Border.all(color: message.inListChecked ? ColorStyle.themeColor : ColorStyle.black ,width: 1),
                                                  color: message.inListChecked ? ColorStyle.themeColor : ColorStyle.transparent
                                              ),
                                              margin: EdgeInsets.only(top: 22.5,left: 15),
                                              child: Icon(Icons.done,color: message.inListChecked ? ColorStyle.white : ColorStyle.transparent,size: 14,),
                                              alignment: Alignment.center,
                                            ),
                                            onTap: (){
                                              setState(() {
                                                message.inListChecked = !message.inListChecked;
                                              });
                                            },
                                          ),
                                          Expanded(
                                              child: Column(
                                                children: [
                                                  if(message.from == Global.profile.currentAccount?.address) Container(
                                                    child: ChatRightView(message: message, chatRightViewEvent: (event,eventMessage) async {
                                                      switch(event){
                                                        case Event.LongClick:
                                                          showMessageMenu(message);
                                                          break;
                                                        case Event.Click:
                                                          switch(message.msgType){
                                                            case 10:
                                                              toTransactionDetail(context, message);
                                                              break;
                                                            case 19:
                                                              CallManager.openVoiceCall(context!,arguments: {"session":session,"invite":true});
                                                              break;
                                                            case 20:
                                                              CallManager.openVideoCall(context!,arguments: {"session":session,"invite":true});
                                                              break;
                                                            case 21:
                                                              showOpenEnvelope(context, message,session: session);
                                                              break;
                                                          }
                                                          break;
                                                        case Event.ShowMenu:
                                                          showMessageMenu(message);
                                                          break;
                                                        case Event.PlayAudio:
                                                          if(smartAudioPlayer.currentPath == message.path){
                                                            if(smartAudioPlayer.audioPlayer?.playing == true){
                                                              smartAudioPlayer.pause();
                                                            }else{
                                                              smartAudioPlayer.playFromNative(message.path,listenPlayerState: (state){
                                                                if(mounted){
                                                                  setState(() {
                                                                    message.playing = state.playing;
                                                                    switch(state.processingState){
                                                                      case ProcessingState.completed:
                                                                        message.playing = false;
                                                                        smartAudioPlayer.audioPlayer?.stop();
                                                                        break;
                                                                      case ProcessingState.idle:
                                                                        break;
                                                                      case ProcessingState.loading:
                                                                        break;
                                                                      case ProcessingState.buffering:
                                                                        break;
                                                                      case ProcessingState.ready:
                                                                        break;
                                                                    }
                                                                  });
                                                                }
                                                              });
                                                            }
                                                          }else{
                                                            smartAudioPlayer.playFromNative(message.path,listenPlayerState: (state){
                                                              if(mounted){
                                                                setState(() {
                                                                  message.playing = state.playing;
                                                                  switch(state.processingState){
                                                                    case ProcessingState.completed:
                                                                      message.playing = false;
                                                                      smartAudioPlayer.audioPlayer?.stop();
                                                                      break;
                                                                    case ProcessingState.idle:
                                                                      break;
                                                                    case ProcessingState.loading:
                                                                      break;
                                                                    case ProcessingState.buffering:
                                                                      break;
                                                                    case ProcessingState.ready:
                                                                      break;
                                                                  }
                                                                });
                                                              }
                                                            });
                                                          }
                                                          break;
                                                        case Event.PlayVideo:
                                                          break;
                                                        case Event.Refresh:
                                                          getMessages();
                                                          break;
                                                        case Event.Resend:
                                                          showConfirmDialog(context, LanguageLocalizations.of(context).please_check_network_resend,callback: (){
                                                            setState(() {
                                                              message.status = 0;
                                                            });
                                                            MessageManager.resendMessage(context, session, message,progressCallback:  (count, total){
                                                              if(mounted){
                                                                print("progress count $count total $total");
                                                                message.progress = (count * 100 / total);
                                                                setState(() {});
                                                              }
                                                            });
                                                          },title:LanguageLocalizations.of(context).message_send_failed,
                                                            confirm: LanguageLocalizations.of(context).resend,
                                                            icon: Container(
                                                                child: Icon(Icons.error,color: ColorStyle.red,size: 40,)
                                                            ),
                                                          );
                                                          break;
                                                        case Event.UserInfo:
                                                          Session? tempSession = Session();
                                                          tempSession.name = Global.profile.currentAccount?.name;
                                                          tempSession.contact = Global.profile.currentAccount?.address;
                                                          tempSession.avatar = Global.profile.currentAccount?.avatar;
                                                          // tempSession.avatarBytes = Global.profile.currentAccount?.avatarBytes;
                                                          tempSession.type = 2;
                                                          Navigator.of(context).pushNamed("session_info",arguments: {"session":tempSession});
                                                          break;
                                                        case Event.QuoteClick:
                                                          Message? qm;
                                                          messages.forEach((element) {
                                                            if(element.msgId == eventMessage.msgId){
                                                              qm = element;
                                                            }
                                                          });
                                                          if(qm != null){
                                                            _scrollController.scrollToIndex(messages.indexOf(qm!));
                                                          }
                                                          break;
                                                      }
                                                    }),
                                                    margin: EdgeInsets.only(left: showMoreCheckbox ? 0 : 30),
                                                  ),
                                                  if(message.from != null && message.from != Global.profile.currentAccount?.address) Container(
                                                    child: ChatLeftView(message: message,session: session, chatLeftViewEvent: (event,eventMessage) async {
                                                      switch(event){
                                                        case Event.LongClick:
                                                          showMessageMenu(message);
                                                          break;
                                                        case Event.Click:
                                                          switch(message.msgType){
                                                            case 10:
                                                              toTransactionDetail(context, message);
                                                              break;
                                                            case 19:
                                                              CallManager.openVoiceCall(context!,arguments: {"session":session,"invite":true});
                                                              break;
                                                            case 20:
                                                              CallManager.openVideoCall(context!,arguments: {"session":session,"invite":true});
                                                              break;
                                                            case 21:
                                                              showOpenEnvelope(context, message,session: session);
                                                              break;
                                                          }
                                                          break;
                                                        case Event.ShowMenu:
                                                          break;
                                                        case Event.PlayAudio:
                                                          if(smartAudioPlayer.currentPath == message.path){
                                                            if(smartAudioPlayer.audioPlayer?.playing == true){
                                                              smartAudioPlayer.stop();
                                                            }else{
                                                              smartAudioPlayer.playFromNative(message.path,listenPlayerState: (state){
                                                                if(mounted){
                                                                  setState(() {
                                                                    message.playing = state.playing;
                                                                    switch(state.processingState){
                                                                      case ProcessingState.completed:
                                                                        message.playing = false;
                                                                        smartAudioPlayer.audioPlayer?.stop();
                                                                        break;
                                                                      case ProcessingState.idle:
                                                                        break;
                                                                      case ProcessingState.loading:
                                                                        break;
                                                                      case ProcessingState.buffering:
                                                                        break;
                                                                      case ProcessingState.ready:
                                                                        break;
                                                                    }
                                                                  });
                                                                }
                                                              });
                                                            }
                                                          }else{
                                                            smartAudioPlayer.playFromNative(message.path,listenPlayerState: (state){
                                                              if(mounted){
                                                                setState(() {
                                                                  message.playing = state.playing;
                                                                  switch(state.processingState){
                                                                    case ProcessingState.completed:
                                                                      message.playing = false;
                                                                      smartAudioPlayer.audioPlayer?.stop();
                                                                      break;
                                                                    case ProcessingState.idle:
                                                                      break;
                                                                    case ProcessingState.loading:
                                                                      break;
                                                                    case ProcessingState.buffering:
                                                                      break;
                                                                    case ProcessingState.ready:
                                                                      break;
                                                                  }
                                                                });
                                                              }
                                                            });
                                                          }
                                                          break;
                                                        case Event.PlayVideo:
                                                          break;
                                                        case Event.Refresh:
                                                          getMessages();
                                                          break;
                                                        case Event.UserInfo:
                                                          if(session?.type == 1){
                                                            Session? userSession;
                                                            Global.sessions?.forEach((element) {
                                                              if(element.contact == message.from){
                                                                userSession = element;
                                                              }
                                                            });
                                                            if(userSession != null){
                                                              Navigator.of(context).pushNamed("session_info",arguments: {"session":userSession});
                                                            }else{
                                                              // var info = {};
                                                              // info["name"] = message.fromName;
                                                              // info["avatar"] = message.avatar;
                                                              // info["avatarBytes"] = message.avatarBytes;
                                                              // info["address"] = message.from;
                                                              // info["chatType"] = 2;
                                                              // info["isJoin"] = 0;
                                                              // info["chatId"] = null;
                                                              // addFriend(context, info);
                                                              Navigator.of(context).pushNamed("session_group_user_info",arguments: {"session":session,"message":message});
                                                            }
                                                          }else{
                                                            Navigator.of(context).pushNamed("session_info",arguments: {"session":session});
                                                          }
                                                          break;

                                                        case Event.QuoteClick:
                                                          Message? qm;
                                                          messages.forEach((element) {
                                                            if(element.msgId == eventMessage.msgId){
                                                              qm = element;
                                                            }
                                                          });
                                                          if(qm != null){
                                                            _scrollController.scrollToIndex(messages.indexOf(qm!));
                                                          }
                                                          break;
                                                        case Event.Resend:
                                                          // TODO: Handle this case.
                                                      }
                                                    }),
                                                    margin: EdgeInsets.only(right: showMoreCheckbox ? 0 : 0),
                                                  ),
                                                ],
                                              )
                                          ),
                                        ],
                                      ),

                                      if(index == 0) Container(
                                        alignment: Alignment.center,
                                        child: Text(session?.getClearMessage() ?? "",style: TextStyle(color: ColorStyle.subLightTextColor,fontSize: 12),),
                                      ),
                                      if(index == 0 && session?.type == 1 && session?.join == false) Container(
                                        alignment: Alignment.center,
                                        child: Text(LanguageLocalizations.of(context).you_exit_group,style: TextStyle(color: ColorStyle.subLightTextColor,fontSize: 12),),
                                      ),
                                      if(index == 0 && session?.type == 2 && session?.join == false) Container(
                                        alignment: Alignment.center,
                                        child: Text(LanguageLocalizations.of(context).not_your_friend,style: TextStyle(color: ColorStyle.subLightTextColor,fontSize: 12),),
                                      )

                                    ],
                                  ),
                                  // if(index == 0) Container(height: listViewContentHeight > listViewHeight || listViewContentHeight == 0 ? 0 : listViewHeight - listViewContentHeight)
                                ],
                              ),
                            );
                          },
                        ),
                        if(messages.length == 0)Container(
                          alignment: Alignment.center,
                          child: Text(session?.getClearMessage() ?? "",style: TextStyle(color: ColorStyle.subLightTextColor,fontSize: 12),),
                        ),
                        if(session?.type == 1 && session?.notice != null) GestureDetector(
                          onTap: (){
                            Navigator.of(context).pushNamed("session_group_notice",arguments: {"session":session});
                          },
                          child: Container(
                            padding: EdgeInsets.fromLTRB(15, 10, 15, 10),
                            color: ColorHolder.editTextBackground,
                            child: Row(
                              children: [
                                Image.asset("images/icon_session_notice.png",width: 30,height: 30,),
                                Expanded(child: Container(
                                  margin: EdgeInsets.fromLTRB(10, 0, 10, 0),
                                  child: Text(session?.notice["noticeTitle"],maxLines: 1,),
                                )),
                                Icon(Icons.navigate_next),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _bottomView(),
                ],
              ),
            ),
          ),
        )
    );

  }





  Widget _bottomView(){
    if(session?.join == false) {
      return Column(
        children: [
          Container(width: double.infinity,height: 0.5,color: ColorStyle.subLightTextColor,),
          Container(
            height: 60,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline,size: 18,),
                Container(width: 2,),
                Text(session?.type == 1 ? LanguageLocalizations.of(context).unable_to_send_messages : LanguageLocalizations.of(context).unable_send_messages ),
              ],
            ),
          ),
        ],
        mainAxisSize: MainAxisSize.min,
      );
    }
    if(showMoreCheckbox){
      return SmartButton(
        child: Container(
          width: double.infinity,
          height: 60,
          color: ColorStyle.white.withAlpha(100),
          child: Image.asset("images/icon_garbage.png"),
        ),
        onPressed: (){
          showDeleteChatMessage();
        },
      );
    }

    return Container(
      width: double.infinity,
      color: ColorHolder.card,
      padding: isRecording == false ? EdgeInsets.fromLTRB(10, 10, 10, 10) : EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          if(isRecording == true) Container (
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(height: 20,),
                if(isRecording == true && isRecordCancelActivate == false && isRecordSendActivate == false) Text(reckonTimestampToHMS(currentTime - startRecordTime) + " " + LanguageLocalizations.of(context).release_sending),
                if(isRecordCancelActivate == true)Text(LanguageLocalizations.of(context).let_go_cancel_send,style: TextStyle(color: ColorStyle.red),),
                if(isRecordSendActivate == true)Text(LanguageLocalizations.of(context).let_go_send_message),
                Container(height: 20,),
                Container(
                  height: 80,
                  child: Row(
                    children: [
                      Expanded(
                        child: DragTarget(
                          builder: (context, candidateData, rejectedData) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(isRecordCancelActivate == true ? 0 : 1),
                                  child: Image.asset(isRecordCancelActivate == true ? "images/icon_record_cancel_activate.png" :"images/icon_record_cancel.png",),
                                  decoration: BoxDecoration(
                                      color: ColorHolder.buttonGrayOn,
                                      borderRadius: BorderRadius.circular(50)
                                  ),
                                )
                              ],
                            );
                          },
                          onWillAccept: (data) {
                            return true;
                          },
                          onLeave: (data) {
                            setState(() {
                              isRecordCancelActivate = false;
                            });
                          },
                          onMove: (data) {
                            setState(() {
                              isRecordCancelActivate = true;
                            });
                          },
                        ),
                      ),

                    ],
                  ),
                ),
                Container(height: 20,),
              ],
            ),
          ),


          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Align(
                child: Row(
                  children: [
                    GestureDetector(
                      child: Container(
                        padding: EdgeInsets.only(left: 5,right: 5),
                        child: Image.asset(isHoldTalk ? "images/icon_chat_keyboard.png" : "images/icon_chat_record_voice.png",color: ColorHolder.icon,),
                        color: ColorHolder.card,
                      ),
                      onTap: (){
                        setState(() {
                          bottomIndex = 0;
                          isHoldTalk = !isHoldTalk;
                        });

                        if(!isHoldTalk){
                          Future.delayed(Duration(milliseconds: 50),(){
                            FocusScope.of(context).requestFocus(_enterTextNode);
                          });
                        }

                      },
                    ),
                    Container(width: 10,),
                    if(!isHoldTalk) Expanded(
                        child: Container(
                          padding: EdgeInsets.only(left: 10,right: 10),
                          child: TextField(
                            controller: messageController,
                            maxLines: null,
                            focusNode: _enterTextNode,
                            style: TextStyle(color: ColorHolder.text),
                            textInputAction: TextInputAction.newline,
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.only(top: 0,bottom: 2),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (value){

                            },
                            onChanged: (value){
                              if(!TextUtils.isEmpty(value)){
                                if(TextUtils.isEmpty(enterText) || enterText!.length < value.length ) {
                                  if(value.substring(value.length -1,value.length) == "@"){
                                    FocusScope.of(context).requestFocus(_blankNode);
                                    showCallUsers();
                                  }
                                }
                              }
                              if(TextUtils.isEmpty(value)){
                                callUser = null;
                              }else{
                                if(callUser != null){

                                  var texts = value.split(" @");
                                  var newUsers = [];

                                  print(value);
                                  print(enterText!.substring(0,enterText!.length -1));

                                  // if(!TextUtils.isEmpty(enterText)){
                                  //   if(enterText!.substring(0,enterText!.length -1) == value){
                                  //     var currentNames = "";
                                  //     callUser?.forEach((element) {
                                  //       currentNames = currentNames+ "@" + element["nickName"] + " ";
                                  //     });
                                  //     if(currentNames.length > 0){
                                  //       currentNames = currentNames.substring(0,currentNames.length-1);
                                  //     }
                                  //     var currentNamesList = currentNames.split(" @");
                                  //
                                  //     print(texts[texts.length-1]);
                                  //     print(currentNamesList[currentNamesList.length-1]);
                                  //
                                  //     if(texts[texts.length-1] != currentNamesList[currentNamesList.length-1]){
                                  //       callUser!.removeAt(callUser!.length -1);
                                  //       var newName = "";
                                  //       callUser?.forEach((element) {
                                  //         newName = newName+ "@" + element["nickName"] + " ";
                                  //       });
                                  //       if(newName.length > 0){
                                  //         newName = newName.substring(0,newName.length-1);
                                  //       }
                                  //       value = newName;
                                  //       setState(() {
                                  //         messageController.text = value;
                                  //         enterText = value;
                                  //       });
                                  //     }
                                  //   }
                                  // }

                                  texts.forEach((text) {
                                    callUser?.forEach((element) {
                                      if(text.contains(element["nickName"])){
                                        if(!newUsers.contains(element)){
                                          newUsers.add(element);
                                        }
                                      }
                                    });
                                  });
                                  callUser = newUsers;
                                  print(callUser?.toString());

                                }
                              }

                              setState(() {
                                enterText = value;
                              });
                            },
                          ),
                          decoration: BoxDecoration(
                            color: ColorHolder.background,
                            borderRadius: BorderRadius.circular(5),

                          ),
                        )
                    ),
                    if(isHoldTalk) Expanded(
                      child:GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        child: Draggable(
                          data: "record",
                          feedback: Container(),
                          child: Container(
                            padding: EdgeInsets.only(left: 10,right: 10),
                            child: TextField(
                              textAlign: TextAlign.center,
                              enabled: false,
                              decoration: InputDecoration(
                                  contentPadding: EdgeInsets.only(top: 0,bottom: 2),
                                  border: InputBorder.none,
                                  hintText: LanguageLocalizations.of(context).hold_talk,
                                  hintStyle: TextStyle(color: ColorHolder.text)
                              ),
                            ),
                            decoration: BoxDecoration(
                              color: isRecording == false ? ColorHolder.buttonWhite : ColorHolder.buttonWhiteOn,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          onDragEnd: (details) async {
                            print("onDragEnd");
                            audioPath = await recorder.stop();

                            if(isRecordCancelActivate == false){
                              setState(() {
                                isRecordCancelActivate = false;
                                isRecording = false;
                              });
                              send(type: 4);
                            }else{
                              setState(() {
                                isRecordCancelActivate = false;
                                isRecording = false;
                              });
                              audioPath = null;
                            }

                          },
                        ),
                        onPanDown: (details) async{
                          print("onPanDown");

                          PermissionStatus? status = await Permission.microphone.status;
                          if (!status.isGranted) {
                            Map<Permission, PermissionStatus> statuses = await [Permission.microphone].request();
                            status = statuses[Permission.microphone];
                          }else{
                            startRecordTime = DateTime.now().millisecondsSinceEpoch;
                            currentTime = DateTime.now().millisecondsSinceEpoch;
                            var recording = await recorder.start();
                            setState(() {
                              isRecording = true;
                            });
                          }
                        },
                        onTapUp: (details) async {
                          print("onTapUp");
                          // setState(() {
                          //   isRecording = false;
                          // });
                          audioPath = await recorder.stop();
                          setState(() {
                            isRecordCancelActivate = false;
                            isRecording = false;
                          });
                          send(type: 4);
                        },
                      ),
                    ),
                    Container(width: 10,),
                    GestureDetector(
                      child: Container(
                        color: ColorHolder.card,
                        margin: EdgeInsets.only(left: 5,right: 2.5),
                        child: Image.asset("images/icon_chat_emoji.png",color: bottomIndex == 4 ? ColorStyle.red : ColorHolder.icon,),
                      ),
                      onTap: (){
                        FocusScope.of(context).requestFocus(_blankNode);
                        if(bottomIndex == 4){
                          setState(() {
                            bottomIndex = 0;
                          });
                          return;
                        }
                        setState(() {
                          isHoldTalk = false;
                          bottomIndex = 4;
                        });
                      },
                    ),
                    Container(width: 10,),
                    if(TextUtils.isEmpty(enterText)) GestureDetector(
                      child: Container(
                        color: ColorHolder.card,
                        margin: EdgeInsets.only(left: 2.5,right: 5),
                        child: Image.asset("images/icon_chat_add.png",color: bottomIndex == 3 ? ColorStyle.red : ColorHolder.icon,),
                      ),
                      onTap: () async{
                        if(bottomIndex == 3){
                          setState(() {
                            bottomIndex = 0;
                          });
                          return;
                        }
                        setState(() {
                          bottomIndex = 3;
                        });
                      },
                    ),
                    if(!TextUtils.isEmpty(enterText)) MainButton(
                        LanguageLocalizations.of(context).send,
                        height: 36,
                        borderRadius: BorderRadius.circular(8),
                        fontSize: 12,
                        padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                        onTap: (){
                          smartAudioPlayer.stop();
                          Map<String,dynamic> extras = {};
                          int type = 1;
                          switch(bottomIndex){
                            case 1:
                              type = 4;
                              break;
                          }
                          if(callUser != null){
                            extras["callUsers"] = callUser;
                            type = 25;
                          }
                          if(quoteMessage != null){
                            extras["quoteMsgId"] = quoteMessage?.msgId;
                            type = 26;
                          }
                          send(type: type,extras: extras);
                        }
                    ),
                  ],
                ),
                alignment: Alignment.bottomCenter,
              ),
              if(isRecording == true) ClipPath(
                clipper: OvalTopBorderClipper(),
                child: Container(
                  height: 120,
                  width: double.infinity,
                  color: ColorStyle.subTextColor,
                  alignment: Alignment.center,
                  child: Container(
                    width: 50,
                    child: BarPulseLoading(height: 10,playing: true,),
                  ),
                ),
              ),
            ],
          ),

          if(quoteMessage != null) Container(
            width: double.infinity,
            child: Row(
              children: [
                Expanded(child: Text(getMessageText(quoteMessage),style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),),
                GestureDetector(
                  child: Container(
                    child: Icon(Icons.clear,color: ColorStyle.white,size: 16,),
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                        color: ColorStyle.subTextColor,
                        borderRadius: BorderRadius.circular(20)
                    ),
                  ),
                  onTap: (){
                    setState(() {
                      quoteMessage = null;
                    });
                  },
                )
              ],
            ),
            padding: EdgeInsets.all(10),
            margin: EdgeInsets.only(top: 5,bottom: 5),
            decoration: BoxDecoration(
              color: ColorStyle.lineColor,
              borderRadius: BorderRadius.circular(5),
            ),
          ),


          if(bottomIndex == 3) Container(
            width: double.infinity,
            color: ColorHolder.card,
            child: Column(
              children: [
                Container(height: 20,),


                GridView.count(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  shrinkWrap: true,
                  children: [
                    GestureDetector(
                      onTap: (){
                        showSelectPictureOrTakePhoto(context,(result) async {
                          photoPath = result?["path"];
                          bool? isPic = result?["isPic"];
                          // setState(() {
                          //   bottomIndex = 0;
                          // });
                          if(TextUtils.isEmpty(photoPath)){
                            return;
                          }
                          if(isPic == true){
                            showConfirmDialog(context, LanguageLocalizations.of(context).sure_send,customView: MediaThumbnail(path: photoPath,type: 6,),callback: (){
                              send(type: 6);
                            });
                          }else{
                            XFile? thumbnailPath = await VideoThumbnail.thumbnailFile(
                                video: photoPath!,
                                maxWidth: 200,
                                maxHeight: 500,
                                quality: 60);
                            showConfirmDialog(context, LanguageLocalizations.of(context).sure_send,customView: MediaThumbnail(path: thumbnailPath.path,type: 5,),callback: (){
                              send(type: 5);
                            });
                          }

                        },selectVideo: true,showCamera: false);
                      },
                      child: Container(
                        width: 80,
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: ColorHolder.card,
                                ),
                                child: Image.asset("images/icon_chat_image.png"),
                              ),
                            ),
                            Container(height: 5,),
                            Text(LanguageLocalizations.of(context).album,style: TextStyle(fontSize: 12),),
                          ],
                        ),
                      ),
                    ),
                    // GestureDetector(
                    //   onTap: () async {
                    //     var image = await ImagePicker().pickImage(source: ImageSource.camera);
                    //     photoPath = image?.path;
                    //     if(TextUtils.isEmpty(photoPath)){
                    //       return;
                    //     }
                    //     showConfirmDialog(context, LanguageLocalizations.of(context).sure_send,customView: MediaThumbnail(path: photoPath,type: 6,),callback: (){
                    //       send(type: 6);
                    //     });
                    //   },
                    //   child: Container(
                    //     width: 80,
                    //     child: Column(
                    //       children: [
                    //         ClipRRect(
                    //           borderRadius: BorderRadius.circular(10),
                    //           child: Container(
                    //             decoration: BoxDecoration(
                    //             ),
                    //             child: Image.asset("images/icon_chat_camera.png"),
                    //           ),
                    //         ),
                    //         Container(height: 5,),
                    //         Text(LanguageLocalizations.of(context).take_photo,style: TextStyle(fontSize: 12),),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                    if(session?.type == 2) GestureDetector(
                      onTap: () async {
                        var result = await Navigator.of(context).pushNamed("transfer_account_contact",arguments: {"session":session});
                        if(result == true){
                          getMessages();
                        }
                      },
                      child: Container(
                        width: 80,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                decoration: BoxDecoration(
                                ),
                                child: Image.asset("images/icon_chat_transfer.png"),
                              ),
                            ),
                            Container(height: 5,),
                            Text(LanguageLocalizations.of(context).transfer_account,style: TextStyle(fontSize: 12),),
                          ],
                        ),
                      ),
                    ),
                    if(session?.type == 1) GestureDetector(
                      onTap: () async {
                        var result = await Navigator.of(context).pushNamed("envelope_send",arguments: {"session":session});
                      },
                      child: Container(
                        width: 80,
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                decoration: BoxDecoration(
                                ),
                                child: Image.asset("images/icon_chat_redpack.png",),
                              ),
                            ),
                            Container(height: 5,),
                            Text(LanguageLocalizations.of(context).envelope,style: TextStyle(fontSize: 12),),
                          ],
                        ),
                      ),
                    ),
                    if(session?.type == 2)GestureDetector(
                      onTap: (){
                        CallManager.openVoiceCall(context!,arguments: {"session":session,"invite":true});
                      },
                      child: Container(
                        width: 80,
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                decoration: BoxDecoration(
                                ),
                                child: Image.asset("images/icon_chat_envelope.png"),
                              ),
                            ),
                            Container(height: 5,),
                            Text(LanguageLocalizations.of(context).voice_call,style: TextStyle(fontSize: 12),),
                          ],
                        ),
                      ),
                    ),
                    if(session?.type == 2)GestureDetector(
                      onTap: (){
                        CallManager.openVideoCall(context!,arguments: {"session":session,"invite":true});
                      },
                      child: Container(
                        width: 80,
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                decoration: BoxDecoration(
                                ),
                                child: Image.asset("images/icon_chat_voice.png"),
                              ),
                            ),
                            Container(height: 5,),
                            Text(LanguageLocalizations.of(context).video_call,style: TextStyle(fontSize: 12),),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: (){
                        showSelectContact( context,onSelect: (sessions){
                          cardSession = sessions?[0];
                          send(type: 9);
                        });
                      },
                      child: Container(
                        width: 80,
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),

                              child: Container(
                                decoration: BoxDecoration(
                                ),
                                child: Image.asset("images/icon_chat_card.png"),
                              ),
                            ),
                            Container(height: 5,),
                            Text(LanguageLocalizations.of(context).business_card,style: TextStyle(fontSize: 12),),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        String? path = await selectFile();
                        if(TextUtils.isEmpty(path) == false){
                          send(type: 3,filePath: path);
                        }
                      },
                      child: Container(
                        width: 80,
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                decoration: BoxDecoration(
                                ),
                                child: Image.asset("images/icon_chat_file.png"),
                              ),
                            ),
                            Container(height: 5,),
                            Text(LanguageLocalizations.of(context).file,style: TextStyle(fontSize: 12),),
                          ],
                        ),
                      ),
                    ),
                    if(session?.type == 1) GestureDetector(
                      onTap: () async {
                        showInfo(context,LanguageLocalizations.of(context).soon);
                      },
                      child: Container(
                        width: 80,
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                decoration: BoxDecoration(
                                ),
                                child: Image.asset("images/icon_chat_meet.png"),
                              ),
                            ),
                            Container(height: 5,),
                            Text(LanguageLocalizations.of(context).chat_group_meet,style: TextStyle(fontSize: 12),),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

              ],
            ),
          ),

          if(bottomIndex == 4) Container(
            height: 260,
            width: double.infinity,
            child: EmojiPicker(
              textEditingController: _controller,
              onEmojiSelected: (Category? category, Emoji emoji) {
                setState(() {
                  messageController.text = messageController.text + emoji.emoji;
                  enterText = messageController.text;
                });
              },
              onBackspacePressed: () {
                setState(() {
                  String originalText = messageController.text;
                  dynamic text;
                  if (originalText.isNotEmpty) {
                    text = originalText.characters.skipLast(1);
                    messageController.text = "$text";
                  }
                });
              },

              config: Config(
                height: 256,
                checkPlatformCompatibility: true,
                emojiSet: emojiSet,
                emojiViewConfig: EmojiViewConfig(
                  emojiSizeMax: 28 * (Platform.isIOS ?  1.20 : 1.0),
                  columns: 7,
                  backgroundColor: ColorHolder.background,
                ),
                categoryViewConfig: CategoryViewConfig(
                  initCategory: Category.SMILEYS,
                  indicatorColor: ColorHolder.buttonTheme,
                  iconColor: Colors.grey,
                  backgroundColor: ColorHolder.background,
                  extraTab: CategoryExtraTab.BACKSPACE,
                  iconColorSelected: ColorHolder.buttonTheme,
                  backspaceColor: ColorHolder.buttonTheme,
                ),
                bottomActionBarConfig: BottomActionBarConfig(
                    enabled: false
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }


  void showDeleteChatMessage(){
    List<Message> ms = [];
    bool? check = true;
    bool isSelfSend = false;
    if(session?.type == 2){
      isSelfSend = true;
    }
    messages.forEach((element) {
      if(element.inListChecked){
        ms.add(element);
        if(element.isSelfSend() || session?.isManager() == true){
          isSelfSend = true;
        }
      }
    });
    var view = StatefulBuilder(builder: (c,state){
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Checkbox(value: check, onChanged: (value){
            state(() {
              check = value;
            });
          }),
          if(session?.type == 2)
            Expanded(child: Text(sprintf(LanguageLocalizations.of(context).simultaneously_delete_message,[session?.getName(context)]),style: TextStyle(fontSize: 14),)),
          if(session?.type == 1)
            Expanded(child: Text(session?.isManager() == true ? LanguageLocalizations.of(context).simultaneously_delete_messages_all_members:LanguageLocalizations.of(context).simultaneously_delete_messages_members,style: TextStyle(fontSize: 14))),
        ],
      );
    });

    showConfirmDialog(context, ms.length == 1 ? LanguageLocalizations.of(context).confirm_delete_message :LanguageLocalizations.of(context).confirm_delete_messages,title: sprintf(LanguageLocalizations.of(context).delete_message_num,[ms.length.toString()]),customView: isSelfSend ? view : null,callback: (){
      var list = [];
      if(session?.type == 1){
        if(session?.isManager() == true){
          list = ms;
        }else{
          ms.forEach((element) {
            if(element.isSelfSend()){
              list.add(element);
            }
          });
        }
      }else{
        ms.forEach((element) {
          if(element.isSelfSend()){
            list.add(element);
          }
        });
      }
      var ids = "";
      ms.forEach((element) {
        ids = ids+ element.msgId! + ",";
      });
      if(check == true){
        Map<String,dynamic>? extras = {};
        extras["msgIds"] = ids;
        MessageManager.sendMessage(context, "", session,msgType: 27,extras: extras,save: false);
      }
      ms.forEach((element) {
        DBManager.removeMessage(element.id!);
        messages.remove(element);
      });
      if(messages.length > 0){
        session?.setMessageType(messages[0]);
        session?.messageNickname = messages[0].fromName;
      }else{
        session?.lastMessage = "";
        session?.messageNickname = "";
        session?.event = 2;
        WebSocketManager.sendSessionNotification(session);
      }
      setState(() {

      });

    });

  }

  void send({int type = 1,String? filePath,dynamic extras}) async{
    if(session?.mute == true){
      showError(context, LanguageLocalizations.of(context).you_banned_speak);
      return;
    }
    var text = messageController.text;
    if(text.length > 5000){
      showConfirmDialog(context, LanguageLocalizations.of(context).text_length_long,hideCancel: true);
      return;
    }
    setState(() {
      messageController.text = "";
      enterText = "";
    });
    Message message = new Message();
    message.extras = {};
    if(extras != null){
      message.extras = extras;
    }
    message.msgType = type;
    switch(type){
      case 1:
        if(text.isEmpty){
          return;
        }
        message.content = text;
        break;
      case 3:
        if(filePath == null){
          return;
        }
        message.msgType = 3;
        message.path = filePath;
        message.length = await FileUtils.getSize(filePath);
        break;
      case 4:
        if(audioPath == null){
          return;
        }
        message.msgType = 4;
        message.path = audioPath;
        message.duration = await smartAudioPlayer.getDurationFromNative(audioPath);
        break;
      case 5:
        if(photoPath == null){
          return;
        }
        message.msgType = 5;
        XFile? thumbnailPath = await VideoThumbnail.thumbnailFile(
            video: photoPath!,
            maxWidth: 200,
            maxHeight: 500,
            quality: 60);
        final bytes = File(thumbnailPath.path).readAsBytesSync();
        final image = Img.decodeImage(bytes);
        message.width = image?.width.toDouble();
        message.height = image?.height.toDouble();
        message.thumbnailPath = thumbnailPath.path;
        message.length = File(photoPath!).lengthSync();
        message.progress = 1;
        message.path = photoPath;
        break;
      case 6:
        if(photoPath == null){
          return;
        }
        File file = File(photoPath!);
        var tempFrontImage = await compressAndGetFile(File(photoPath!));
        photoPath = tempFrontImage?.path;
        final bytes = File(photoPath!).readAsBytesSync();
        final image = Img.decodeImage(bytes);
        message.width = image?.width.toDouble();
        message.height = image?.height.toDouble();
        message.msgType = 6;
        message.thumbnailPath = photoPath;
        message.length = bytes.length;
        message.progress = 1;
        message.path = photoPath;
        break;
      case 9:
        message.content = cardSession?.contact;
        message.extras["nickname"] = cardSession?.name;
        break;
      case 25:
        if(text.isEmpty){
          return;
        }
        message.content = text;
        callUser = null;
        break;
      case 26:
        if(text.isEmpty){
          return;
        }
        message.content = text;
        message.quoteMessage = quoteMessage;
        quoteMessage = null;
        break;
    }

    message.chatId = session?.chatId;
    message.fromName = Global.profile.currentAccount?.name;
    message.extras["chatId"] = message.chatId;
    message.extras["width"] = message.width;
    message.extras["height"] = message.height;
    message.extras["length"] = message.length;
    message.extras["duration"] = message.duration;
    message.extras["fileName"] = message.fileName;
    message.extras["fromName"] = Global.profile.currentAccount?.name;

    message.extras["userAvatar"] = Global.profile.currentAccount?.avatar;

    if(session?.type == 1){
      message.extras["userRemark"] = session?.nickname ?? Global.profile.currentAccount?.name;
    }
    message.cmd = 11;
    message.chatType = session?.type;
    message.from = Global.profile.currentAccount?.address;
    message.to = session?.contact;
    message.msgId = Uuid().v1();
    message.createTime = DateTime.now().millisecondsSinceEpoch;
    message.avatar = Global.profile.currentAccount?.avatar ?? null;
    // message.avatarBytes = Global.profile.currentAccount?.avatarBytes;
    if(!WebSocketManager.isConnected()){
      message.status = 2;
    }
    addMessageToList(message);
    if(type != 4){
      setState(() {
        bottomIndex = 0;
      });
    }
    session?.time = DateTime.now().millisecondsSinceEpoch;

    MessageManager.uploadFileAndSendMessage(context,  session, message,state: this);

    audioPath = null;
    photoPath = null;
  }


  void addMessageToList(Message message){
    setState(() {
      messages.insert(0,message);
    });
    SchedulerBinding.instance.addPostFrameCallback((_) {
      // _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      _scrollController.jumpTo(0);
    });
  }

  String createTime(Message message){
    var today = timestampToYMD(DateTime.now().millisecondsSinceEpoch);
    var date = timestampToYMD(message.createTime!);
    if(today == date){
      return timestampToHM(message.createTime!);
    }

    var dateTime = DateTime.now();
    dateTime = dateTime.subtract(Duration(days: 1));
    var yesterday = timestampToYMD(dateTime.millisecondsSinceEpoch);
    if(yesterday == date){
      return LanguageLocalizations.of(context).yesterday + " " +timestampToHM(message.createTime!);
    }
    return timestampToYMDHM(message.createTime!);
  }

  void showAppbarMenu(){
    menu = PopupMenu(
        config: MenuConfig(
          itemHeight: 50,
          itemWidth: 150,
          type: MenuType.list,
          backgroundColor: ColorStyle.white,

        ),
        items: [
          MenuItem(title: LanguageLocalizations.of(context).add_friend,textStyle: TextStyle(color: ColorStyle.black)),
          MenuItem(title: LanguageLocalizations.of(context).create_group_chat,textStyle: TextStyle(color: ColorStyle.black)),
          MenuItem(title: LanguageLocalizations.of(context).scan,textStyle: TextStyle(color: ColorStyle.black)),
        ],
        onClickMenu: (item) async {
          if(item.menuTitle == LanguageLocalizations.of(context).add_friend){
            Navigator.of(context).pushNamed("add_friend");
          }
          if(item.menuTitle == LanguageLocalizations.of(context).scan){
            var result = await Navigator.of(context).pushNamed("scan");
            if(result != null){
              if(result.toString().startsWith("http")){
                Navigator.of(context).pushNamed("webview", arguments: {
                  'title': "",
                  'url': result.toString()
                });
              }else if (result.toString().startsWith("0x")){
                Navigator.of(context).pushNamed("transfer_account_operation",arguments: {"address":result.toString()});
              }
            }
          }
        },
        onDismiss: (){

        },
        context: context);

    menu?.show(widgetKey: menuKey);
  }

  void computeListViewContentHeight(){
    double height = 0;
    // messages.forEach((element) {
    //   height = height + (element.itemKey.currentContext?.size?.height ?? 0);
    // });
    setState(() {
      listViewContentHeight = height;
    });
    print("listViewContentHeight $listViewContentHeight");
  }


  void showMessageMenu(Message message){
    menu = PopupMenu(
        config: MenuConfig(
          itemHeight: 50,
          type: MenuType.grid,
          backgroundColor: ColorHolder.editTextBackground,
          lineColor: ColorHolder.line,
        ),
        items: [
          MenuItem(title: LanguageLocalizations.of(context).delete,textStyle: TextStyle(fontSize: 12)),
          MenuItem(title: LanguageLocalizations.of(context).quote,textStyle: TextStyle(fontSize: 12)),
          MenuItem(title: LanguageLocalizations.of(context).multiple,textStyle: TextStyle(fontSize: 12)),
          // if(message.msgType == 1)MenuItem(title: LanguageLocalizations.of(context).all_select,textStyle: TextStyle(color: ColorStyle.black,fontSize: 14)),
          if(message.msgType == 1)MenuItem(title: LanguageLocalizations.of(context).copy,textStyle: TextStyle(fontSize: 12)),
          if(message.msgType == 3 || message.msgType == 5 || message.msgType == 6) MenuItem(title: LanguageLocalizations.of(context).relay,textStyle: TextStyle(fontSize: 12)),
          if(message.msgType == 3 || message.msgType == 5 || message.msgType == 6) MenuItem(title: LanguageLocalizations.of(context).save,textStyle: TextStyle(fontSize: 12)),
          if(message.qrcode != null) MenuItem(title: LanguageLocalizations.of(context).identify_qr_code,textStyle: TextStyle(fontSize: 12)),
          if(DateTime.now().millisecondsSinceEpoch - message.createTime! < 1000 * 60 * 3 && message.from == Global.profile.currentAccount?.address && message.msgType != 19 && message.msgType != 20) MenuItem(title: LanguageLocalizations.of(context).withdraw,textStyle: TextStyle(fontSize: 12)),
        ],
        onClickMenu: (item) async {
          if(item.menuTitle == LanguageLocalizations.of(context).delete){
            messages.forEach((element) {
              element.inListChecked = false;
            });
            message.inListChecked = true;
            showDeleteChatMessage();
          }
          if(item.menuTitle == LanguageLocalizations.of(context).copy){
            Clipboard.setData(ClipboardData(text:message.content!));
            showSuccess(context, LanguageLocalizations.of(context).copy_success);
          }
          if(item.menuTitle == LanguageLocalizations.of(context).quote){
            setState(() {
              quoteMessage = message;
            });
          }
          if(item.menuTitle == LanguageLocalizations.of(context).multiple){
            messages.forEach((element) {
              element.inListChecked = false;
            });
            setState(() {
              showMoreCheckbox = true;
            });
          }
          if(item.menuTitle == LanguageLocalizations.of(context).all_select){
            Clipboard.setData(ClipboardData(text:message.content!));
            showSuccess(context, LanguageLocalizations.of(context).copy_success);
          }
          if(item.menuTitle == LanguageLocalizations.of(context).relay){
            showShareToSession(context,title: LanguageLocalizations.of(context).relay_to,onSelected: (value) async {
              MessageManager.relay(context, message, value);
            });
          }
          if(item.menuTitle == LanguageLocalizations.of(context).identify_qr_code){
            checkText(context, message.qrcode);
          }
          if(item.menuTitle == LanguageLocalizations.of(context).save){
            if(message.msgType == 6){
              String? path;
              if(TextUtils.isEmpty(message.path)){
                var file = await CustomCacheManager.instance.getSingleFile(message.content!);
                var exists = await file.exists();
                if(exists){
                  path = file.path;
                }
              }else{
                path = message.path;
              }
              var result = await ImageUtils.saveImage(context, path);
              if(result){
                showSuccess(context, LanguageLocalizations.of(context).save_success);
              }
            }else if(message.msgType == 5){
              String? path;
              if(TextUtils.isEmpty(message.path)){
                var file = await CustomCacheManager.instance.getSingleFile(message.content!);
                var exists = await file.exists();
                if(exists == true){
                  File sourceFile = File(file.path);
                  final Directory tempDir = await getTemporaryDirectory();
                  File targetFile = File('${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.mp4');
                  await sourceFile.copy(targetFile.path);
                  path = targetFile.path;
                }
              }else{
                path = message.path;
              }
              var result = await VideoUtils.saveVideo(context, path);
              if(result){
                showSuccess(context, LanguageLocalizations.of(context).save_success);
              }
            }

          }
          if(item.menuTitle == LanguageLocalizations.of(context).withdraw){
            message.revoke = true;
            MessageManager.sendMessage(context,"", session,msgType: 11,msgId: message.msgId,id: message.id);
            setState(() {});
          }

        },
        onDismiss: (){

        },
        context: context);

    menu?.show(widgetKey: message.key);
  }

  int? _lastId;
  int? _lastTime;
  bool haveMore = true;

  Future<void> getMessages({bool loadMore = false}) async {
    if(!haveMore){
      return;
    }

    print("getMessages $_lastId");

    // if(_lastId == null){
      if(messages.length > 0){
        _lastId = messages[messages.length - 1].id;
        _lastTime = messages[messages.length - 1].createTime;
      }
    // }

    if(!loadMore){
      messages.clear();
    }
    List<Object?>? list = await DBManager.getMessages(Global.profile.currentAccount!.address!, session!.chatId!,size: 30,lastId: _lastId ?? null,lastTime: _lastTime);
    haveMore = list != null && list.length > 0;

    // list = list?.reversed.toList();
    // List<Object?>? list = await DBManager.getUserAllMessages(Global.profile.currentAccount!.address!);
    // if(loadMore){
    //   list = list?.reversed.toList();
    // }
    List<Message> mList = [];
    if(list == null)return;

    for(var i =0;i < list.length;i++){
      var element = list[i];
      if(element is String){
        Message message = Message.fromJson(jsonDecode(element));
        if(message.extras["quoteMsgId"] != null){
          message.quoteMessage = await DBManager.getMessageByMsgId(message.extras["quoteMsgId"]);
        }
        if(message.from == Global.profile.currentAccount?.address){
          if(!TextUtils.isEmpty(Global.profile.currentAccount?.avatar)){
            message.avatar = Global.profile.currentAccount?.avatar;
          }else if(Global.profile.currentAccount?.avatar?.startsWith("http") == false){
            message.avatar = Global.profile.currentAccount?.avatar;
          }
          // message.avatarBytes = Global.profile.currentAccount?.avatarBytes;
        }else{
          if(TextUtils.isEmpty(message.avatar) || !message.avatar!.startsWith("http")){
            if(session?.type == 1){
              message.avatar = message.from;
            }else{
              // message.avatarBytes = session?.avatarBytes;
            }
          }

        }
        // if(loadMore){
        //   messages.insert(0, message);
        // }else{
        //   messages.add(message);
        // }
        // messages.add(message);
        mList.add(message);
        _lastId = message.id;
      }
    }

    String ids = "";
    mList.forEach((element) {
      if(!element.isSelfSend()){
        if(element.status != 4){
          ids = ids + element.msgId! + "," ;
          MessageManager.sendRead(element.chatId, element.msgId,msgType: 1);
          element.status = 4;
          DBManager.saveMessageObject(element);
        }
      }
    });
    messages.addAll(mList);
    // messages.insertAll(0, mList);
    messages.sort((a, b) => b.createTime!.compareTo(a.createTime!));
    setState(() {});
    // await Future.delayed(Duration(milliseconds: 10));
    if(!loadMore){
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _scrollController.jumpTo(0);
        // _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      });
    }

  }

  void getUnreadMessages() async {
    try{
      var list = await Api().chatUnreadList(Global.profile.currentAccount!.address!,chatId: session?.chatId);
      (list as List).forEach((element) async  {
        var data = {};
        data["command"] = 11;
        data["data"] = element;

        var message = await WebSocketManager.handMessage(jsonEncode(data),notification: false);
        WebSocketManager.sendMessageNotification(message);
      });
      await Api().chatUpdateRead(Global.profile.currentAccount?.address,session?.chatId);
    }catch(e){
      print(e);
    }
  }


  void getUserInfo() async {
    try{
      var result = await Api().chatUserInfo(session?.contact);
      var chatConfig = await Api().getChatConfig(Global.profile.currentAccount?.address, session?.chatId);
      session?.name = result["nickName"];
      session?.autoClearDays = chatConfig["clearDays"];
      session?.otherAutoClearDays = chatConfig["otherSideClearDays"];
      if(result["avatar"] != null){
        if(result["avatar"].toString().startsWith("http")){
          session?.avatar = result["avatar"];
          messages.forEach((element) {
            if(element.from == session?.contact){
              element.avatar = session?.avatar;
              DBManager.saveMessageObject(element);
            }
          });
        }
      }
      session?.lastLoginTime = DateTime.parse(result["loginDate"]).millisecondsSinceEpoch;
      session?.online = result["online"];
      setState(() {});
      DBManager.saveSessionObject(session!);
      await DBManager.saveGroupContact(session?.contact, result);
    }catch(e){
      print(e);
    }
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
        session?.join = result["isJoin"] == 1;
        session?.disableAddFriend = result["addFriend"] == 0;
        session?.otherAutoClearDays = result["crearDays"];
        if(!TextUtils.isEmpty(result["avatar"])){
          session?.avatar = result["avatar"];
        }
        session?.event = 2;
      });
      DBManager.saveSessionObject(session!);
      WebSocketManager.sendSessionNotification(session);
    }catch(e){
      print(e);
    }
  }

  Future<void> getGroupNotice() async {
    try{
      var result = await Api(context).groupNoticeList(Global.profile.currentAccount?.address, session?.chatId);
      setState(() {
        if(result.length > 0){
          session?.notice = result[0];
          DBManager.saveSessionObject(session!);
          WebSocketManager.sendSessionNotification(session);
        }
      });
    }catch(e){
      print(e);
    }
  }

  void showCallUsers() async {
    var result = await DBManager.getGroupAllContact("${Global.profile.currentAccount!.address! + session!.chatId.toString()}", Global.profile.currentAccount!.address!);
    var userList = jsonDecode(result);
    showSelectGroupUser(context, userList,maxCount: 99,onSelect: (users){
  
      var names = "";
      users?.forEach((element) {
        names = names+ "@" + element["nickName"] + " ";
      });
      setState(() {
        messageController.text = messageController.text.substring(0,messageController.text.length-1)+names.substring(0,names.length-1);
        enterText = messageController.text;
      });
      callUser = users;
      // send(type: 25,extras: extras);
    });
  }


  static Rect getWidgetGlobalRect(GlobalKey key) {
    RenderBox renderBox = key.currentContext!.findRenderObject() as RenderBox;
    var offset = renderBox.localToGlobal(Offset.zero);
    return Rect.fromLTWH(
        offset.dx, offset.dy, renderBox.size.width, renderBox.size.height);
  }

  void receiveMessage(String ? message){

  }


}
