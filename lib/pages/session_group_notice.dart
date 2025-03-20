import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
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

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/websocket_manager.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupNoticeScreen extends StatefulWidget {

  SessionGroupNoticeScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupNoticeScreenState();

}

class _SessionGroupNoticeScreenState extends State<SessionGroupNoticeScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;
  dynamic notice;
  Session? session;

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
            if(session?.groupMaster == Global.profile.currentAccount?.address || (session?.groupAdmins?.toString().contains(Global.profile.currentAccount!.address!) == true))SmartButton(
              text: LanguageLocalizations.of(context).delete,
              backgroundColor: ColorStyle.pageBackgroundColor,
              onPressed: (){
                showConfirmDialog(context, LanguageLocalizations.of(context).sure_want_delete_notice,callback: (){
                  deleteGroupNotice();
                });
              },
            ),
          ]
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session?.notice?["noticeTitle"] ?? "",style: Constant.titleText,),
                  Container(height: 5,),
                  Text(timestampToYMDHMS(DateTime.parse(session?.notice?["createTime"] ?? "0").millisecondsSinceEpoch),style: Constant.subText,),
                  Container(height: 15,),
                  SelectableText(session?.notice?["noticeContent"] ?? ""),
                ],
              ),
            ),
          ),
        )
    );

  }

  Future<void> deleteGroupNotice() async {
    try{
      showLoading(context);
      var result = await Api(context).groupNoticeDel(Global.profile.currentAccount?.address, session?.notice["id"]);
      showSuccess(context, LanguageLocalizations.of(context).delete_successful);
      session?.notice = null;
      DBManager.saveSessionObject(session!);
      WebSocketManager.sendSessionNotification(session);
      Navigator.of(context).pop();
      Navigator.of(context).pop(true);
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }

}




