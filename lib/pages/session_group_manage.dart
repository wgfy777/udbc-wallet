import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/session.dart';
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
import 'package:random_avatar/random_avatar.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/chat_group_avatar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupManageScreen extends StatefulWidget {

  SessionGroupManageScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupManageScreenState();

}

class _SessionGroupManageScreenState extends State<SessionGroupManageScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;

  Session? session;
  List<dynamic>? _userList;

  @override
  void initState() {
    session = widget.arguments?["session"];
    _userList = widget.arguments?["userList"];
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
          backgroundColor: ColorStyle.transparent,
          returnValue: refresh,
          title: LanguageLocalizations.of(context).group_manager
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TabItem(title: LanguageLocalizations.of(context).group_manager, onTap: () async {
                  var result = await Navigator.of(context).pushNamed("session_group_manager",arguments: {"session":session});
                  if(result == true){
                    refresh = true;
                  }
                }),
                Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,margin: EdgeInsets.only(left: 15),),
                TabItem(title: LanguageLocalizations.of(context).ban_speak, onTap: () async {
                  Navigator.of(context).pushNamed("session_group_user_list",arguments: {"session":session,"prohibition":true,"userList":_userList});
                }),
              ],
            )
          ),
        )
    );

  }




}


