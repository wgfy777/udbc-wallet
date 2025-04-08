

import 'dart:convert';
import 'dart:io';

import 'package:FlutterProject/common/file_utils.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/pages/session.dart';
import 'package:FlutterProject/widgets/chat_left_view.dart';
import 'package:FlutterProject/widgets/smart_audio_player.dart';
import 'package:FlutterProject/widgets/smart_video_player.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:rich_text_view/rich_text_view.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_text/url_text.dart';

import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../i10n/localization_intl.dart';
import '../models/message.dart';
import '../models/session.dart';
import 'bar_pulse.dart';
import 'chat_quote_view.dart';
import 'media_thumbnail.dart';


typedef ChatRightViewEvent(Event event,Message message);


class ChatRightView extends StatefulWidget {


  Message message;
  final ChatRightViewEvent? chatRightViewEvent;
  late SmartAudioPlayer smartAudioPlayer;


  ChatRightView({
    Key? key,
    required this.message,
    required this.chatRightViewEvent,
  }) : super(key: key);

  @override
  State createState() => new _ChatRightViewState();
}

class _ChatRightViewState extends State<ChatRightView> {

  late Message message;
  Session? cardSession;
  FocusNode _textFocusNode = FocusNode();
  bool _textEnableInteractiveSelection =true;
  TextSelectionControls textSelectionControls = MaterialTextSelectionControls();

  @override
  void initState() {
    message = widget.message;
    _textFocusNode.addListener(() {
      if (!_textFocusNode.hasFocus) {
        print("失去焦点");
        setState(() {
          _textEnableInteractiveSelection = false;
        });
      }
    });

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
      session?.name = message.extras["nickname"];
      session?.contact = message.content;
      cardSession = session!;
    }else{
      cardSession = session!;
      // if(session?.avatarBytes == null){
      //   session?.avatarBytes = base64Decode(session!.avatar!);
      // }
    }
    setState(() {});
  }


  @override
  void didUpdateWidget(covariant ChatRightView oldWidget) {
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
    message.itemWidget = widget;
    if(message.revoke == true) {
      return Container(
        height: 50,
        alignment: Alignment.center,
        child: Text(LanguageLocalizations.of(context).you_withdraw_message,style: Constant.subText,),
      );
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
              style: TextStyle(color: ColorStyle.mainTextColor),
              children: [
                WidgetSpan(
                  child: Image.asset("images/icon_envelope.png"),
                ),
                TextSpan(
                    text: " "+texts[0],
                    style: TextStyle(color: ColorStyle.mainTextColor)
                ),
                TextSpan(
                    text: texts[1],
                    style: TextStyle(color: ColorStyle.orange)
                ),
                if(texts.length > 2)TextSpan(
                    text: texts[2],
                    style: TextStyle(color: ColorStyle.mainTextColor)
                ),
                if(texts.length > 3)TextSpan(
                    text: texts[3],
                    style: TextStyle(color: ColorStyle.mainTextColor)
                ),
              ]
          ),
        )
      );
    }
    return Container(
      padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Container(width: 30),
              Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if(message.status == 2) Container(
                        child: GestureDetector(
                          child: Icon(Icons.error,color: ColorStyle.red,size: 28,),
                          onTap: (){
                            if(widget.chatRightViewEvent != null){
                              widget.chatRightViewEvent!(Event.Resend,message);
                            }
                          },
                        ),
                      ),
                      if(message.status == 3 ) Container(
                        width: 20,height: 20,
                        child: Image.asset("images/icon_message_received.png",color: ColorHolder.blue,),
                      ),
                      if(message.status == 4) Container(
                        width: 20,height: 20,
                        child: Image.asset("images/icon_message_read.png",color: ColorHolder.blue),
                      ),

                      _createItem()

                    ],
                  )
              ),

            ],
          ),
          if(message.extras["quoteMsgId"] != null) Container(
            margin: EdgeInsets.fromLTRB(0, 0, 55, 0),
            width: double.infinity,
            child: Row(
              children: [
                Expanded(child:Container() ,),
                GestureDetector(
                  child: ChatQuoteView(message: message.quoteMessage),
                  onTap: (){
                    if(message.quoteMessage == null)return;
                    if(widget.chatRightViewEvent != null){
                      widget.chatRightViewEvent!(Event.QuoteClick,message.quoteMessage!);
                    }
                  },
                )
              ],
            ),
          ),
        ],
      ),
    );

    return Container();
  }


  Widget _createItem(){
    switch(message.msgType){
      case 1:
      case 25:
      case 26:
        return GestureDetector(
          child: Container(
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.fromLTRB(15, 15, 15, message.quoteMessage != null ? 5 : 15),
                  child: Container(
                    key: message.key,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      gradient: LinearGradient(
                        colors: ColorStyle.cardBackgroundColors,
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    padding: EdgeInsets.all(10),
                    child: RichTextView(
                      text: message.content ?? "",
                      supportedTypes: [
                        UrlParser(onTap: (url) {
                          Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":url.value});
                        }),
                      ],
                      style: TextStyle( fontSize: 16,fontFamily: Global.fontFamily),
                      truncate: false,
                      selectable: false,
                      linkStyle: TextStyle(color: Colors.white,decoration: TextDecoration.underline,fontWeight: FontWeight.bold),

                    ),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
                  ),
                ),
                createAvatar(message),
              ],
            ),
          ),
          onLongPress: (){
            if(widget.chatRightViewEvent != null){
              widget.chatRightViewEvent!(Event.LongClick,message);
            }
          },
        );
      case 3: // 文件
        return Container(
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                child: ClipRRect(
                  child: Container(
                    margin: EdgeInsets.all(15),
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.55,
                      key: message.key,
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: ColorStyle.cardBackgroundColors,
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(5)
                      ),
                      child: Row(
                        children: [
                          Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.max,
                                children: [

                                  Text(substringText(FileUtils.getName(message.path),length: 12) ?? "",maxLines: 1,overflow: TextOverflow.ellipsis,style: TextStyle(fontWeight: FontWeight.bold,color: ColorHolder.textWhite),),
                                  Container(height: 10,),
                                  Text(message.length == null ? getSizeString(bytes: 0) : getSizeString(bytes: message.length!),style: Constant.subWhiteText,),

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
                  if(widget.chatRightViewEvent != null){
                    widget.chatRightViewEvent!(Event.LongClick,message);
                  }
                },
                onTap: (){
                  OpenFilex.open(message.path ?? "");
                },
              ),
              createAvatar(message),
            ],
          ),
        );
      case 4: // 语音
        return GestureDetector(
          child: Container(
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  margin: EdgeInsets.all(15),
                  child: Container(
                    key: message.key,
                    padding: EdgeInsets.all(10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 10,),
                        Image.asset(message.playing ? "images/icon_voice_pause.png" : "images/icon_voice_play.png",width: 24,height: 24,),
                        Container(width: 10,),
                        Container(
                          width: 50,
                          child: BarPulseLoading(height: 10,playing: message.playing,),
                        ),
                        Container(width: 10,),
                        Container(
                          width: 30,
                          child: Text("${message.duration}\"",style: TextStyle(color: ColorStyle.white),),
                        ),
                        Container(width: 10,),
                      ],
                    ),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: ColorStyle.cardBackgroundColors,
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(5)
                    ),
                  ),
                ),
                createAvatar(message),

              ],
            ),
          ),
          onLongPress: (){
            if(widget.chatRightViewEvent != null){
              widget.chatRightViewEvent!(Event.LongClick,message);
            }
          },
          onTap: (){
            if(widget.chatRightViewEvent != null){
              widget.chatRightViewEvent!(Event.PlayAudio,message);
            }
          },
        );
      case 5: //视频
        return Container(
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.all(15),
                child: Container(
                  key: message.key,
                  child: GestureDetector(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: MediaThumbnail(
                        path: message.thumbnailPath,
                        url: message.thumbnail,
                        width: message.width,
                        height: message.height,
                        uploadProgress: widget.message.progress,
                      ),
                    ),
                    onLongPress: (){
                      if(widget.chatRightViewEvent != null){
                        widget.chatRightViewEvent!(Event.LongClick,message);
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
                ),
              ),
              createAvatar(message),

            ],
          ),
        );
      case 6: //图片
        return Container(
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.all(15),
                child: Container(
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
                            uploadProgress: widget.message.progress,
                          ),
                        ),
                        onLongPress: () async {
                          var result = await toScanImage(context, message.thumbnailPath,autoCheck: false);
                          message.qrcode = result;
                          if(widget.chatRightViewEvent != null){
                            widget.chatRightViewEvent!(Event.LongClick,message);
                          }
                        },
                        onTap: (){
                          var imageProvider;
                          // if(message.path != null){
                          //   imageProvider = Image.file(File(message.path!)).image;
                          // }else if(message.url != null){
                          //   imageProvider = Image.network(message.url!).image;
                          // }

                          Navigator.of(context).pushNamed("photo_view",arguments: {"url":[message.path]});
                        },
                      )
                    ],
                  ),
                  // constraints: BoxConstraints(maxWidth:MediaQuery.of(context).size.width * 0.4 ,maxHeight: MediaQuery.of(context).size.width * 0.4),
                  alignment: Alignment.topRight,
                ),
              ),

              createAvatar(message),

            ],
          ),
        );
      case 9: //名片
        return Container(
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                child: ClipRRect(
                  child: Container(
                    margin: EdgeInsets.all(15),
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.6,
                      key: message.key,
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xffffffff),Color(0xffffffff)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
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
                              // RandomAvatar(message.content!, height: 30, width: 30),
                              Container(width: 10,),
                              Text(message.extras["nickname"],style: TextStyle(color: ColorHolder.black),),
                            ],
                          ),

                          Container(height: 10,),
                          Container(height: 0.5,color: ColorStyle.lineColor,),
                          Container(height: 10,),
                          Text(LanguageLocalizations.of(context).person_business_card,style: Constant.subText,),


                        ],
                      ),
                      // constraints: BoxConstraints(maxWidth:MediaQuery.of(context).size.width * 0.4 ,maxHeight: MediaQuery.of(context).size.width * 0.4),
                      alignment: Alignment.topRight,
                    ),
                  ),
                ),
                onLongPress: (){
                  if(widget.chatRightViewEvent != null){
                    widget.chatRightViewEvent!(Event.LongClick,message);
                  }
                },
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
              ),
              createAvatar(message),
            ],
          ),
        );
      case 10: //转账
        return GestureDetector(
          child: Container(
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.all(15),
                  child: Container(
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
                ),
                createAvatar(message),

              ],
            ),
          ),
          onLongPress: (){
            if(widget.chatRightViewEvent != null){
              widget.chatRightViewEvent!(Event.LongClick,message);
            }
          },
          onTap: (){
            if(widget.chatRightViewEvent != null){
              widget.chatRightViewEvent!(Event.Click,message);
            }
          },
        );
      case 21: //红包
        return Container(
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                child: ClipRRect(
                  child: Container(
                    margin: EdgeInsets.all(15),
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
                ),
                onLongPress: (){
                  if(widget.chatRightViewEvent != null){
                    widget.chatRightViewEvent!(Event.LongClick,message);
                  }
                },
                onTap: (){
                  if(widget.chatRightViewEvent != null){
                    widget.chatRightViewEvent!(Event.Click,message);
                  }
                },
              ),
              createAvatar(message),
            ],
          ),
        );
      case 19: //语音通话
        return Container(
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                child: Container(
                  margin: EdgeInsets.all(15),
                  child: Container(
                    key: message.key,
                    padding: EdgeInsets.all(10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(message.content ?? "",style: TextStyle(color: ColorHolder.textWhite,),),
                        Container(width: 8,),
                        Image.asset("icon_chat_call_voice.png".getAsset()),
                      ],
                    ),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: ColorStyle.cardBackgroundColors,
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(5)
                    ),
                  ),
                ),
                onTap: (){
                  if(widget.chatRightViewEvent != null){
                    widget.chatRightViewEvent!(Event.Click,message);
                  }
                },
                onLongPress: (){
                  if(widget.chatRightViewEvent != null){
                    widget.chatRightViewEvent!(Event.LongClick,message);
                  }
                },
              ),
              createAvatar(message),

            ],
          ),
        );
      case 20: //视频通话
        return Container(
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  child: Container(
                    margin: EdgeInsets.all(15),
                    child: Container(
                      key: message.key,
                      padding: EdgeInsets.all(10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(message.content ?? "",style: TextStyle(color: ColorHolder.textWhite,),),
                          Container(width: 8,),
                          Image.asset("icon_chat_call_video.png".getAsset()),
                        ],
                      ),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: ColorStyle.cardBackgroundColors,
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(5)
                      ),
                    ),
                  ),
                  onTap: (){
                    if(widget.chatRightViewEvent != null){
                      widget.chatRightViewEvent!(Event.Click,message);
                    }
                  },
                  onLongPress: (){
                    if(widget.chatRightViewEvent != null){
                      widget.chatRightViewEvent!(Event.LongClick,message);
                    }
                  },
                ),
                createAvatar(message),

              ],
            ),
          );
      case 44:
        return GestureDetector(
          child: Container(
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  margin: EdgeInsets.all(15),
                  child: Container(
                    padding: EdgeInsets.all(10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: (message.duration! > 5 ? 5 : message.duration!) * 10,),
                        Text("${message.duration}\""),
                        RotatedBox(
                          quarterTurns: 135,
                          child: Icon(Icons.wifi),
                        ),
                        Container(width: (message.duration! > 5 ? 5 : message.duration!) * 10,),
                      ],
                    ),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: ColorStyle.cardBackgroundColors,
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(5)
                    ),
                  ),
                ),
                createAvatar(message),

              ],
            ),
          ),
          onLongPress: (){
            if(widget.chatRightViewEvent != null){
              widget.chatRightViewEvent!(Event.LongClick,message);
            }
          },
          onTap: (){
            if(widget.chatRightViewEvent != null){
              widget.chatRightViewEvent!(Event.PlayAudio,message);
            }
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
      onTap: () async {
        if(widget.chatRightViewEvent != null){
          widget.chatRightViewEvent!(Event.UserInfo,message);
        }
      },
    );
  }

}