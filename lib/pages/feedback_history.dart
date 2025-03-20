import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/pages/feedback.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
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


class FeedbackHistoryScreen extends StatefulWidget {


  @override
  State createState() => new _FeedbackScreenState();

}

class _FeedbackScreenState extends State<FeedbackHistoryScreen> with WidgetsBindingObserver {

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
          title: LanguageLocalizations.of(context).feedback_record,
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(item["title"],style: TextStyle(fontSize: 16),)),
                          Text(timestampToYMD(DateTime.parse(item["createTime"]).millisecondsSinceEpoch),style: Constant.subText,)
                        ],
                      ),
                      Container(height: 15,),
                      Container(
                        child: Text(item["content"],style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                      ),
                      Container(height: 15,),
                      Container(
                        height: 1,
                        color: ColorStyle.lineColor,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: item["imgs"].map<Widget>((e) {
                          if (e.isNotEmpty) {
                           return Container(
                              margin: EdgeInsets.only(top: 10,right: 15),
                              width: MediaQuery.of(context).size.width * 0.2,
                              height: MediaQuery.of(context).size.width * 0.2,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: ColorHolder.card
                              ),
                              child: Container(
                                  child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: CachedNetworkImage(
                                          width: MediaQuery.of(context).size.width * 0.2,
                                          height: MediaQuery.of(context).size.width * 0.2,
                                          imageUrl: e,
                                          placeholder: (context, url) => Container(color: ColorStyle.transparent,),
                                          errorWidget: (context, url, error) => Container(color: ColorStyle.transparent,),
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                  )
                              ),
                            );
                          } else {
                            return Container();
                          }
                        }).toList(),
                      ),
                      // Container(height: 15,),
                      // Container(
                      //   child: Text("TOKENBUFF项目组：" + ,style: TextStyle(color: ColorStyle.tbRed)),
                      // )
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
      var result = await Api().problemRecord(Global.profile.currentAccount!.address!);
      result.forEach((e){
        e["imgs"] = e["images"].split(',');
      });
      setState(() {
        notices = result;
      });
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }


}
