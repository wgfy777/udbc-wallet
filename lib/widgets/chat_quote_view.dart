

import 'dart:convert';
import 'dart:io';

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
import 'media_thumbnail.dart';



class ChatQuoteView extends StatefulWidget {

  Message? message;
  Session? session;

  ChatQuoteView({
    Key? key,
    required this.message,
    this.session,
  }) : super(key: key);

  @override
  State createState() => new _ChatQuoteViewState();
}

class _ChatQuoteViewState extends State<ChatQuoteView> {

  Message? message;
  Session? cardSession;
  Color cardColor = ColorStyle.transparent;



  @override
  void initState() {
    message = widget.message;
    switch(message?.msgType){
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
        if(item.contact == message?.content){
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
      session?.name = message?.extras["nickname"];
      session?.contact = message?.content;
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
  void didUpdateWidget(covariant ChatQuoteView oldWidget) {
    if(oldWidget.message != widget.message){
      setState(() {
        oldWidget.message = widget.message;
        message = widget.message;
      });
    }
    super.didUpdateWidget(oldWidget);
  }


  @override
  Widget build(BuildContext context) {


    if(message?.msgType == 22) {
      var text = sprintf(LanguageLocalizations.of(context).received_your_envelope,[message?.fromName]);
      if(message?.extras["envelopeCount"] == message?.extras["envelopeReceiveCount"]){
        text = sprintf(LanguageLocalizations.of(context).received_your_envelope_finish,[message?.fromName]);
      }
      var texts = text.split("_");
    }


    return Row(
      children: [
        Container(
          child: Row(
            children: [
              Container(
                margin: EdgeInsets.only(bottom: 15,),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      child: Row(
                        children: [
                          Text(subString(message?.fromName, 10) ?? "" ,style: Constant.subText,),
                          if(!TextUtils.isEmpty(message?.fromName))Text("：",style: Constant.subText,),
                          if(!TextUtils.isEmpty(message?.fromName))Container(width: 5,),
                        ],
                      ),
                    ),
                    createContent(message),
                  ],
                ),
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: ColorStyle.subLightTextColor,
                    borderRadius: BorderRadius.circular(5)
                ),
              ),
            ],
          ),
        )
      ],
    );
  }


  Widget createContent(Message? message){
    if(message == null){
      return Container(
        child: RichTextView(
          text: LanguageLocalizations.of(context).message_not_display,
          supportedTypes: [
            UrlParser(onTap: (url) {
              Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":url.value});
            }),
          ],
          style: TextStyle(color: ColorStyle.mainTextColor,fontSize: 14),
          truncate: false,
          selectable: false,
          linkStyle: TextStyle(color: ColorStyle.themeColor),

        ),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
        decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(5)
        ),
      );
    }
    switch(message?.msgType){
      case 1:
      case 25:
        return Container(
          child: RichTextView(
            text: message?.content ?? "",
            supportedTypes: [
              UrlParser(onTap: (url) {
                Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":url.value});
                // Navigator.of(context).pushNamed("webview", arguments: {
                //   'title': "",
                //   'url': url.value
                // });
              }),
            ],
            style: TextStyle(color: ColorStyle.mainTextColor,fontSize: 14,fontFamily: Global.fontFamily),
            truncate: false,
            selectable: false,
            linkStyle: TextStyle(color: ColorStyle.themeColor),

          ),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 160),
          decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(5)
          ),
        );
      case 5:
        return Container(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: MediaThumbnail(
              path: message?.thumbnailPath,
              url: message?.thumbnail,
              width: message?.width,
              height: message?.height,
              maxHeight: 50,
              maxWidth: 50,
              type: 5,
              message: message,
              uploadProgress: widget.message?.progress,
            ) ,
          ),
          // constraints: BoxConstraints(maxWidth:MediaQuery.of(context).size.width * 0.4 ,maxHeight: MediaQuery.of(context).size.width * 0.4),
          alignment: Alignment.topRight,
        );
      case 6:
        return Container(
          child: Column(
            children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: MediaThumbnail(
                    path: message?.thumbnailPath,
                    url: message?.thumbnail,
                    width: message?.width,
                    height: message?.height,
                    maxHeight: 50,
                    maxWidth: 50,
                    type: 6,
                    message: message,
                    uploadProgress: widget.message?.progress,
                  )
              ),
            ],
          ),
          // constraints: BoxConstraints(maxWidth:MediaQuery.of(context).size.width * 0.4 ,maxHeight: MediaQuery.of(context).size.width * 0.4),
          alignment: Alignment.topRight,
        );
      case 3:
        return ClipRRect(
          child: Container(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.55,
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

                          Text(substringText(FileUtils.getName(message?.path),length: 12) ?? "",maxLines: 1,overflow: TextOverflow.ellipsis,style: TextStyle(fontWeight: FontWeight.bold),),
                          Container(height: 10,),
                          Text(message == null || message.length == null ? getSizeString(bytes: 0) : getSizeString(bytes: message.length!),style: Constant.subText,),

                        ],
                      )
                  ),

                  Container(width: 10,),

                  FileIcon(context,fileName: FileUtils.getName(message?.path) ),

                ],
              ),
              // constraints: BoxConstraints(maxWidth:MediaQuery.of(context).size.width * 0.4 ,maxHeight: MediaQuery.of(context).size.width * 0.4),
              alignment: Alignment.topRight,
            ),
          ),
        );
      case 4:
        return Text(getMessageText(message));
      case 9:
        return Text(getMessageText(message));
      case 19:
        return Text(getMessageText(message));
      case 20:
        return Text(getMessageText(message));
      case 10:
        return Text(getMessageText(message));
      case 21:
        return Text(getMessageText(message));
      default:
        return Container();
    }
    return Container();
  }



}