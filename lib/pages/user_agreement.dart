import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:FlutterProject/common/country_code.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/country.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:flutter/scheduler.dart';
import 'package:launch_app_store/launch_app_store.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../models/account.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class UseAgreementScreen extends StatefulWidget {

  @override
  State createState() => new _UseAgreementScreenState();

}

class _UseAgreementScreenState extends State<UseAgreementScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  String? userAgreementContent;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      rootBundle.loadString("assets/user_agreement_zh-CN.txt").then((value){
        setState(() {
          userAgreementContent = value;
        });
      });

    });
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
          title: LanguageLocalizations.of(context).user_agreement,
        ).init(context),
        backgroundColor: ColorStyle.editBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.all(Constant.pagePadding),
              child: Text(userAgreementContent ?? ""),
            ),
          ),

        )
    );

  }


}
