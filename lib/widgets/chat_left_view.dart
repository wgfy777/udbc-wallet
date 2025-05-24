

import 'dart:convert';
import 'dart:io';

import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/pages/session.dart';
import 'package:FlutterProject/widgets/smart_audio_player.dart';
import 'package:FlutterProject/widgets/smart_video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:rich_text_view/rich_text_view.dart';
import 'package:sprintf/sprintf.dart';

import '../common/db_manager.dart';
import '../common/file_utils.dart';
import '../common/func.dart';
import '../common/global.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../i10n/localization_intl.dart';
import '../models/message.dart';
import '../models/session.dart';
import 'bar_pulse.dart';
import 'chat_quote_view.dart';
import 'media_thumbnail.dart';


typedef ChatLeftViewEvent(Event event,Message message);


class ChatLeftView extends StatefulWidget {


  Message message;
  Session? session;
  final ChatLeftViewEvent? chatLeftViewEvent;

  ChatLeftView({
    Key? key,
    required this.message,
    this.session,
    required this.chatLeftViewEvent,
  }) : super(key: key);

  @override
  State createState() => new _ChatLeftViewState();
}

class _ChatLeftViewState extends State<ChatLeftView> {

  late Message message;
  Session? cardSession;
  Color cardColor = ColorStyle.cardBackgroundColors[0].withAlpha(15);



  @override
  void initState() {
    message = widget.message;
    switch(message.msgType){
      case 9:
        getCardSession();
        break;
    }
    super.initState();
  }


  void getCardSession() async {
    Session? session;
    List<Object?>? list = await DBManager.getSessions(Global.profile.currentAccount?.address);
    list?.forEach((element) {
      if(element is String){
        Session item = Session.fromJson(jsonDecode(element));
        if(item.contact == message.content){
          session = item;
        }
      }
    });

    if(session == null){
      session = Session();
      // if(TextUtils.isEmpty(session?.avatar)){
      //   session?.avatar = await WebSocketManager.createAvatar(message.content!);
      // }
      // if(session?.avatarBytes == null){
      //   if(session?.avatar != null && session?.avatar!.startsWith("http") == false){
      //     session?.avatarBytes = base64Decode(session!.avatar!);
      //   }
      // }
      session?.name = message.extras["nickname"];
      session?.contact = message.content;
    }else{
      // if(TextUtils.isEmpty(session?.avatar)){
      //   session?.avatar = await WebSocketManager.createAvatar(session?.contact!);
      // }
      // if(session?.avatarBytes == null){
      //   if(session?.avatar != null && session?.avatar!.startsWith("http") == false){
      //     session?.avatarBytes = base64Decode(session!.avatar!);
      //   }
      // }
    }
    session!.type = 2;
    setState(() {
      cardSession = session!;
    });

  }

  @override
  void didUpdateWidget(covariant ChatLeftView oldWidget) {
    if(oldWidget.message != widget.message){
      setState(() {
        oldWidget.message = widget.message;
        message = widget.message;
        switch(message.msgType){
          case 9:
            getCardSession();
            break;
        }
      });
    }
    super.didUpdateWidget(oldWidget);
  }


  @override
  Widget build(BuildContext context) {
    if(message.revoke == true) {
      if(message.chatType == 1){
        return Container(
          height: 50,
          alignment: Alignment.center,
          child: Text((message.fromName ?? "") + LanguageLocalizations.of(context).withdraw_message,style: Constant.subText,),
        );
      }else{
        return Container(
          height: 50,
          alignment: Alignment.center,
          child: Text(LanguageLocalizations.of(context).side_withdraw_message,style: Constant.subText,),
        );
      }

    }


    if(message.msgType == 22) {
      var text = sprintf(LanguageLocalizations.of(context).received_your_envelope,[message.fromName]);
      if(message.extras["envelopeCount"] == message.extras["envelopeReceiveCount"]){
        text = sprintf(LanguageLocalizations.of(context).received_your_envelope_finish,[message.fromName]);
      }
      var texts = text.split("_");
      return Container(
        height: 50,
        width: double.infinity,
        alignment: Alignment.center,
        padding: EdgeInsets.only(left: 15,right: 15),
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
              style: TextStyle(color: ColorStyle.mainTextColor,fontFamily: Global.fontFamily),
              children: [
                WidgetSpan(
                  child: Image.asset("images/icon_envelope.png"),
                ),
                TextSpan(
                    text: " "+texts[0],
                    style: TextStyle(color: ColorStyle.mainTextColor,fontFamily: Global.fontFamily)
                ),
                TextSpan(
                    text: texts[1],
                    style: TextStyle(color: ColorStyle.orange,fontFamily: Global.fontFamily)
                ),
                if(texts.length > 2)TextSpan(
                    text: texts[2],
                    style: TextStyle(color: ColorStyle.mainTextColor,fontFamily: Global.fontFamily)
                ),
                if(texts.length > 3)TextSpan(
                    text: texts[3],
                    style: TextStyle(color: ColorStyle.mainTextColor,fontFamily: Global.fontFamily)
                ),
              ]
          ),
        )
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              createAvatar(message),
              Container(
                margin: EdgeInsets.fromLTRB(15, 15, 15, message.quoteMessage != null ? 5 : 15),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if(!TextUtils.isEmpty(message.fromName) && message.chatType == 1) Row(
                      children: [
                        Text(subString(message.fromName, 10) ?? "",style: Constant.subText,),
                        Container(width: 5,),
                        if(widget.session?.groupMaster == message.from) Container(
                          child: Text(LanguageLocalizations.of(context).group_master,style: TextStyle(fontSize: 10,color: ColorStyle.white),),
                          padding: EdgeInsets.fromLTRB(6, 2, 6, 2),
                          decoration: BoxDecoration(
                            color: ColorStyle.orange,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        if(jsonEncode(widget.session?.groupAdmins).contains(message.from!)) Container(
                          child: Text(LanguageLocalizations.of(context).group_manager,style: TextStyle(fontSize: 10,color: ColorStyle.white),),
                          padding: EdgeInsets.fromLTRB(6, 2, 6, 2),
                          decoration: BoxDecoration(
                            color: ColorStyle.green,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ],
                    ),
                    if(!TextUtils.isEmpty(message.fromName) && message.chatType == 1)Container(height: 5,),
                    createContent(message),
                  ],
                ),
              ),
              // Container(width: 55,),
            ],
          ),
          if(message.extras["quoteMsgId"] != null) Container(
            margin: EdgeInsets.fromLTRB(55, 0, 0, 0),
            child: GestureDetector(
              child: ChatQuoteView(message: message.quoteMessage),
              onTap: (){
                if(message.quoteMessage == null)return;
                if(widget.chatLeftViewEvent != null){
                  widget.chatLeftViewEvent!(Event.QuoteClick,message.quoteMessage!);
                }
              },
            ),
          ),
        ],
      ),
    );
    return createContent(message);
  }


  Widget createContent(Message message){
    switch(message.msgType){
      case 1:
      case 25:
      case 26:
        return GestureDetector(
          child: Container(
            key: message.key,
            padding: EdgeInsets.all(10),
            child: RichTextView(
              text: message.content ?? "",
              supportedTypes: [
                UrlParser(onTap: (url) {
                  Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":url.value});
                  // Navigator.of(context).pushNamed("webview", arguments: {
                  //   'title': "",
                  //   'url': url.value
                  // });
                }),
              ],
              style: TextStyle(fontSize: 16,color: ColorHolder.text,fontFamily: Global.fontFamily,),
              truncate: false,
              selectable: false,
              linkStyle: TextStyle(color: ColorStyle.themeColor),

            ),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
            decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(5)
            ),
          ),
          onLongPress: (){
            if(widget.chatLeftViewEvent != null){
              widget.chatLeftViewEvent!(Event.LongClick,message);
            }
          },
        );
      case 3:
        return GestureDetector(
          child: ClipRRect(
            child: Container(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.55,
                key: message.key,
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: ColorStyle.white,
                    borderRadius: BorderRadius.circular(5)
                ),
                child: Row(
                  children: [
                    Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.max,
                          children: [

                            Text(substringText(FileUtils.getName(message.path),length: 12) ?? "",maxLines: 1,overflow: TextOverflow.ellipsis,style: TextStyle(color: Colors.black),),
                            Container(height: 10,),
                            Text(message.length == null ? getSizeString(bytes: 0) : getSizeString(bytes: message.length!),style: Constant.subText,),
                          ],
                        )
                    ),

                    Container(width: 10,),

                    FileIcon(context,fileName: FileUtils.getName(message.path) ),

                  ],
                ),
                // constraints: BoxConstraints(maxWidth:MediaQuery.of(context).size.width * 0.4 ,maxHeight: MediaQuery.of(context).size.width * 0.4),
                alignment: Alignment.topRight,
              ),
            ),
          ),
          onLongPress: (){
            if(widget.chatLeftViewEvent != null){
              widget.chatLeftViewEvent!(Event.LongClick,message);
            }
          },
          onTap: (){
            OpenFilex.open(message.path ?? "");
          },
        );
      case 4:
        return GestureDetector(
          child: Container(
            child: Container(
              key: message.key,
              padding: EdgeInsets.all(10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 10,),
                  Image.asset(message.playing ? "images/icon_voice_pause.png" : "images/icon_voice_play.png",width: 24,height: 24,color: ColorHolder.text,),
                  Container(width: 10,),
                  Container(
                    width: 50,
                    child: BarPulseLoading(height: 10,playing: message.playing,color: ColorHolder.text,),
                  ),
                  Container(width: 10,),
                  Container(
                    width: 30,
                    child: Text("${message.duration}\"",style: TextStyle(color: ColorHolder.text),),
                  ),
                  Container(width: 10,),
                ],
              ),
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
              decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(5)
              ),
            ),
          ),
          onLongPress: (){
            if(widget.chatLeftViewEvent != null){
              widget.chatLeftViewEvent!(Event.LongClick,message);
            }
          },
          onTap: (){
            if(widget.chatLeftViewEvent != null){
              widget.chatLeftViewEvent!(Event.PlayAudio,message);
            }
          },
        );
      case 5:
        return Container(
          key: message.key,
          child: GestureDetector(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: MediaThumbnail(
                path: message.thumbnailPath,
                url: message.thumbnail,
                width: message.width,
                height: message.height,
                type: 5,
                message: message,
                uploadProgress: widget.message.progress,
              ) ,
            ),
            onLongPress: (){
              if(widget.chatLeftViewEvent != null){
                widget.chatLeftViewEvent!(Event.LongClick,message);
              }
            },
            onTap: (){
              if(message.progress == 0 || message.progress == 100){
                Navigator.of(context).pushNamed("video_play",arguments: {"url":message.content,"path":message.path,"message":message});
              }
            },
          ),
          // constraints: BoxConstraints(maxWidth:MediaQuery.of(context).size.width * 0.4 ,maxHeight: MediaQuery.of(context).size.width * 0.4),
          alignment: Alignment.topRight,
        );
      case 6:
        return Container(
          key: message.key,
          child: Column(
            children: [
              GestureDetector(
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: MediaThumbnail(
                      path: message.thumbnailPath,
                      url: message.thumbnail,
                      width: message.width,
                      height: message.height,
                      type: 6,
                      message: message,
                      uploadProgress: widget.message.progress,
                    )
                ),
                onLongPress: () async{
                  var result = await toScanImage(context, message.thumbnailPath,autoCheck: false);
                  message.qrcode = result;
                  if(widget.chatLeftViewEvent != null){
                    widget.chatLeftViewEvent!(Event.LongClick,message);
                  }
                },
                onTap: () {
                  Navigator.of(context).pushNamed("photo_view",arguments: {"url":[message.content ?? message.thumbnailPath]});
                },
              )
            ],
          ),
          // constraints: BoxConstraints(maxWidth:MediaQuery.of(context).size.width * 0.4 ,maxHeight: MediaQuery.of(context).size.width * 0.4),
          alignment: Alignment.topRight,
        );
      case 9:
        return GestureDetector(
          child: ClipRRect(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.5,
              key: message.key,
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                  color: ColorStyle.white,
                  borderRadius: BorderRadius.circular(5)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Row(
                    children: [
                      if(cardSession != null) SessionAvatar(cardSession,width: 30,height: 30),
                      if(cardSession == null) RandomAvatar(message.content!, height: 30, width: 30),
                      Container(width: 10,),
                      Text(message.extras["nickname"]),
                    ],
                  ),
                  Container(height: 10,),
                  Container(height: 1,color: ColorStyle.lineColor,),
                  Container(height: 10,),
                  Text(LanguageLocalizations.of(context).person_business_card,style: Constant.subText,),

                ],
              ),
              // constraints: BoxConstraints(maxWidth:MediaQuery.of(context).size.width * 0.4 ,maxHeight: MediaQuery.of(context).size.width * 0.4),
              alignment: Alignment.topRight,
            ),
          ),
          onTap: (){
            if(message.from == cardSession?.contact){
              return;
            }
            if(message.to == cardSession?.contact){
              return;
            }
            if(cardSession?.chatId == null){
              Navigator.of(context).pushNamed("search_friend",arguments: {"text":message.content});
              return;
            }
            cardSession?.owner = Global.profile.currentAccount?.address;
            Navigator.of(context).pop();
            Navigator.pushNamedAndRemoveUntil(
                context,
                'session',
                ModalRoute.withName('/'),arguments:  {"session":cardSession}
            );
          },
          onLongPress: (){
            if(widget.chatLeftViewEvent != null){
              widget.chatLeftViewEvent!(Event.LongClick,message);
            }
          },
        );
      case 10:
        return GestureDetector(
          child: Container(
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  key: message.key,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Image.asset("images/icon_transfer_currency.png"),
                            Container(width: 10,),
                            Text(message.extras["coinName"]+" "+simplifyTokenAmount(message.content),style: TextStyle(color: ColorStyle.white,fontSize: 14),)
                          ],
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(10),
                        child: Text(LanguageLocalizations.of(context).wallet_transfer,style: TextStyle(fontSize: 14),),
                        decoration: BoxDecoration(
                            color: ColorStyle.white,
                            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(5),bottomRight: Radius.circular(5))
                        ),
                      )
                    ],
                  ),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
                  decoration: BoxDecoration(
                      color: ColorStyle.themeColor,
                      borderRadius: BorderRadius.circular(5)
                  ),
                ),
              ],
            ),
          ),
          onTap: (){
            if(widget.chatLeftViewEvent != null){
              widget.chatLeftViewEvent!(Event.Click,message);
            }
          },
          onLongPress: (){
            if(widget.chatLeftViewEvent != null){
              widget.chatLeftViewEvent!(Event.LongClick,message);
            }
          },
        );
      case 19:
        return Container(
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                child: Container(
                  key: message.key,
                  padding: EdgeInsets.all(10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset("icon_chat_call_voice.png".getAsset(),color: ColorHolder.icon,),
                      Container(width: 10,),
                      Text(message.content ?? ""),
                    ],
                  ),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
                  decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(5)
                  ),
                ),
                onLongPress: (){
                  if(widget.chatLeftViewEvent != null){
                    widget.chatLeftViewEvent!(Event.LongClick,message);
                  }
                },
                onTap: (){
                  if(widget.chatLeftViewEvent != null){
                    widget.chatLeftViewEvent!(Event.Click,message);
                  }
                },
              ),

            ],
          ),
        );
      case 20:
        return Container(
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                child: Container(
                  key: message.key,
                  padding: EdgeInsets.all(10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset("icon_chat_call_video.png".getAsset(),color: ColorHolder.icon,),
                      Container(width: 10,),
                      Text(message.content ?? "")
                    ],
                  ),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
                  decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(5)
                  ),
                ),
                onLongPress: (){
                  if(widget.chatLeftViewEvent != null){
                    widget.chatLeftViewEvent!(Event.LongClick,message);
                  }
                },
                onTap: (){
                  if(widget.chatLeftViewEvent != null){
                    widget.chatLeftViewEvent!(Event.Click,message);
                  }
                },
              ),

            ],
          ),
        );
      case 21:
        return GestureDetector(
          child: Container(
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  child: Container(
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.6,
                      key: message.key,
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          color: message.envelopeOpened == true ? ColorStyle.orange.withAlpha(150) : ColorStyle.orange ,
                          borderRadius: BorderRadius.circular(5)
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Row(
                            children: [
                              Image.asset("images/icon_envelope_big.png"),
                              Container(width: 10,),
                              Expanded(
                                child: Text(message.content ?? "",style: TextStyle(color: ColorStyle.white,fontWeight: FontWeight.bold),maxLines: 1,overflow: TextOverflow.ellipsis,),
                              )
                            ],
                          ),

                          Container(height: 10,),
                          Container(height: 0.5,color: ColorStyle.lineColor,),
                          Container(height: 10,),
                          Text(LanguageLocalizations.of(context).digital_envelope,style: TextStyle(color: ColorStyle.white,fontSize: 12),),

                        ],
                      ),
                      // constraints: BoxConstraints(maxWidth:MediaQuery.of(context).size.width * 0.4 ,maxHeight: MediaQuery.of(context).size.width * 0.4),
                      alignment: Alignment.topRight,
                    ),
                  ),
                )
              ],
            ),
          ),
          onTap: (){
            if(widget.chatLeftViewEvent != null){
              widget.chatLeftViewEvent!(Event.Click,message);
            }
          },
          onLongPress: (){
            if(widget.chatLeftViewEvent != null){
              widget.chatLeftViewEvent!(Event.LongClick,message);
            }
          },
        );
      default:
        return GestureDetector(
          child: Container(
            key: message.key,
            padding: EdgeInsets.all(10),
            child: RichTextView(
              text: "请升级到最新版查看此条信息",
              supportedTypes: [
                UrlParser(onTap: (url) {
                  Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":url.value});
                  // Navigator.of(context).pushNamed("webview", arguments: {
                  //   'title': "",
                  //   'url': url.value
                  // });
                }),
              ],
              style: TextStyle(color: ColorStyle.mainTextColor,fontSize: 16),
              truncate: false,
              selectable: false,
              linkStyle: TextStyle(color: ColorStyle.themeColor),
            ),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
            decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(5)
            ),
          ),
          onLongPress: (){

          },
        );
    }
    return Container();
  }


  Widget createAvatar(Message message){
    return GestureDetector(
      child: Container(
        margin: EdgeInsets.only(top: 15),
        child: MessageAvatar(message),
      ),
      onTap: ()async {
        if(widget.chatLeftViewEvent != null){
          widget.chatLeftViewEvent!(Event.UserInfo,message);
        }
      },
    );

  }

}