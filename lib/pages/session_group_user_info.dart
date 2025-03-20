import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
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
import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';
import '../models/message.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupUserInfoScreen extends StatefulWidget {

  SessionGroupUserInfoScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupUserInfoScreenState();

}

class _SessionGroupUserInfoScreenState extends State<SessionGroupUserInfoScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;
  Session? session;
  Session? userSession;
  Message? message;

  @override
  void initState() {
    message = widget.arguments?["message"];
    session = widget.arguments?["session"];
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
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(
                  height: 90,
                  color: ColorStyle.cardBackgroundColor,
                  margin: EdgeInsets.only(bottom: 15),
                  padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                  child: Row(
                    children: [
                      ClipRRect(
                        child: MessageAvatar(message),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      Container(width: 15,),
                      Expanded(
                          child: Column(
                            children: [
                              Text("${message?.fromName}",style: TextStyle(fontSize: 20,fontWeight: FontWeight.w500),),
                              Container(height: 5,),
                              Text(TextUtils.simplifyAddress(message?.from),style: Constant.subText,),
                            ],
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                          )
                      ),


                    ],
                  ),
                ),



                GestureDetector(
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    color: ColorStyle.cardBackgroundColor,
                    alignment: Alignment.center,
                    child: Text(LanguageLocalizations.of(context).add_friend,style: TextStyle(color: session?.disableAddFriend == true ? ColorStyle.hintTextColor: ColorStyle.red),),
                  ),
                  onTap: () async {
                    if(session?.disableAddFriend == true){
                      showConfirmDialog(context, LanguageLocalizations.of(context).no_adding_friends_tip,hideCancel: true);
                      return;
                    }
                    await Navigator.of(context).pushNamed("search_friend",arguments: {"text":message?.from});
                  },
                )



              ],
            ),
          ),
        )
    );

  }




}




