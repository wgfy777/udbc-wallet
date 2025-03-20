import 'dart:async';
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
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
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
import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';
import '../common/websocket_manager.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupNoticeEditScreen extends StatefulWidget {

  SessionGroupNoticeEditScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupNoticeEditScreenState();

}

class _SessionGroupNoticeEditScreenState extends State<SessionGroupNoticeEditScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;
  dynamic notice;
  Session? session;
  String? title;
  String? content;

  @override
  void initState() {
    super.initState();
    session = widget.arguments?["session"];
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
          title: LanguageLocalizations.of(context).group_notice,
          returnValue: refresh,
          actions: [
            SmartButton(
              text: LanguageLocalizations.of(context).finish,
              backgroundColor: ColorStyle.pageBackgroundColor,
              onPressed: (){
                if(TextUtils.isEmpty(title)){
                  showError(context, LanguageLocalizations.of(context).enter_title);
                  return;
                }
                if(TextUtils.isEmpty(content)){
                  showError(context, LanguageLocalizations.of(context).enter_notice_content);
                  return;
                }
                addNotice();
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
                  child: SmartTextField(
                    hintText: LanguageLocalizations.of(context).enter_title,
                    hideLine: true,
                    onChanged: (value){
                      title = value;
                    },
                  ),
                  padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                  margin: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: ColorHolder.editTextBackground,
                    borderRadius: BorderRadius.circular(10)
                  ),
                ),

                Container(
                  child: SmartTextField(
                    hintText: LanguageLocalizations.of(context).enter_notice_content,
                    hideLine: true,
                    textInputType: TextInputType.multiline,
                    maxLines: 10,
                    onChanged: (value){
                      content = value;
                    },
                  ),
                  padding: EdgeInsets.fromLTRB(15, 10, 15, 10),
                  margin: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      color: ColorHolder.editTextBackground,
                      borderRadius: BorderRadius.circular(10)
                  ),
                ),



              ],
            ),
          ),
        )
    );

  }


  void addNotice() async {
    try{
      showLoading(context);
      var result = await Api(context).groupNoticeAdd(Global.profile.currentAccount?.address, session?.chatId, title, content);
      await getGroupNotice();
      showSuccess(context, LanguageLocalizations.of(context).publish_successful);
      Navigator.of(context).pop();
      Navigator.of(context).pop(true);
      Navigator.of(context).pushNamed("session_group_notice",arguments: {"session":session});
    }catch(e){
      Navigator.of(context).pop();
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

}


