import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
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


class SystemNoticesScreen extends StatefulWidget {


  @override
  State createState() => new _SystemNoticesScreenState();

}

class _SystemNoticesScreenState extends State<SystemNoticesScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List<dynamic> notices = [];
  int _pageNum = 1;


  @override
  void initState() {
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
          child: RefreshListView(
              itemCount: notices.length,
              onInit: (widget) async {
                await getNotices();
              },
              onRefresh: (widget) async {
                _pageNum = 1;
                await getNotices();
              },
              onLoadMore: (widget) async {
                _pageNum++;
                await getNotices();
              },
              itemBuilder: (context,index){
                var item = notices[index];
                return GestureDetector(
                  child: Container(
                    margin: EdgeInsets.fromLTRB(15, 15, 15, 0),
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: ColorStyle.cardBackgroundColor,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item["title"]),
                        Text(timestampToYMDHM(item["createTime"]),style: Constant.subText,),
                        Container(height: 15,),
                        Container(
                          child: Text(item["content"],maxLines: 2,),
                          decoration: BoxDecoration(
                            color: ColorStyle.themeDarkColor.withAlpha(100),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: EdgeInsets.all(15),
                        )
                      ],
                    ),
                  ),
                  onTap: (){
                    Navigator.of(context).pushNamed("system_notice_detail",arguments: {"id":item["noticeId"]});
                  },
                );
              }
          ),
        )
    );

  }


  Future<void> getNotices() async {
    try{
      var result = await Api().getNoticeList(Global.profile.currentAccount!.getAddress(),_pageNum,10);
      setState(() {
        notices = result["list"];
      });
    }catch(e){
      print(e);
    }
  }


}
