import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SystemNoticeDetailScreen extends StatefulWidget {

  SystemNoticeDetailScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SystemNoticeDetailScreenState();

}

class _SystemNoticeDetailScreenState extends State<SystemNoticeDetailScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  dynamic _noticeDetail;
  int _pageNum = 1;


  @override
  void initState() {
    Future.delayed(Duration(milliseconds: 100),(){
      getNoticeDetail();
    });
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
          title: LanguageLocalizations.of(context).notice,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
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
                  Text(_noticeDetail?["title"] ?? "",style: Constant.titleText,),
                  Container(height: 5,),
                  Text(timestampToYMDHMS(_noticeDetail?["createTime"] ?? 0),style: Constant.subText,),
                  Container(height: 15,),
                  SelectableText(_noticeDetail?["content"] ?? ""),
                ],
              ),
            ),
          ),
        )
    );

  }


  void getNoticeDetail() async {
    try{
      showLoading(context);
      var result = await Api().getNoticeDetail(Global.profile.currentAccount!.getAddress(),widget.arguments?["id"]);
      setState(() {
        _noticeDetail = result;
      });
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }


}
