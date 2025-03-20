import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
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


class NoticeScreen extends StatefulWidget {


  @override
  State createState() => new _NoticeScreenState();

}

class _NoticeScreenState extends State<NoticeScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List<dynamic> notices = [];


  @override
  void initState() {
    Future.delayed(Duration(milliseconds: 100),(){
      getNoticeInfo();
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
        backgroundColor: ColorStyle.editBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: notices.length > 0 ? ListView.builder(
              itemCount: notices.length,
              padding: EdgeInsets.zero,
              itemBuilder: (context,index){
                var item = notices[index];
                return Container(
                  margin: EdgeInsets.fromLTRB(15, 15, 15, 0),
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: ColorStyle.white,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(item["noticeTitle"])),
                          Text(timestampToYMD(DateTime.parse(item["createTime"]).millisecondsSinceEpoch),style: Constant.subText,)
                        ],
                      ),
                      Container(height: 15,),
                      Container(
                        child: Html(data: item["noticeContent"]),
                        decoration: BoxDecoration(
                          color: ColorHolder.card,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.all(15),
                      )
                    ],
                  ),
                );
              }
          ) : EmptyDataView(context,text: LanguageLocalizations.of(context).none_data),
        )
    );

  }


  void getNoticeInfo() async {
    try{
      showLoading(context);
      var result = await Api().getNoticeInfo(Global.profile.currentAccount!.address!);
      setState(() {
        notices = result["list"];
      });
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }


}
