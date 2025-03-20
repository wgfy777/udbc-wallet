import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/websocket_manager.dart';
import '../models/message.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class EnvelopeDetailScreen extends StatefulWidget {

  EnvelopeDetailScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _EnvelopeDetailScreenState();

}

class _EnvelopeDetailScreenState extends State<EnvelopeDetailScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  Session? session;
  Message? message;
  String? repacketNum;
  int envelopeType = 1;
  var detail = {};
  List? list;
  String? amount;

  @override
  void initState() {
    repacketNum = widget.arguments?["repacketNum"];
    message = widget.arguments?["message"];
    if(repacketNum == null && message != null) {
      repacketNum = message?.extras["redpacketNum"].toString();
    }
    Future.delayed(Duration(milliseconds: 100),(){
      getDetail();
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
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        appBar: Appbar(
          backgroundColor: ColorStyle.red,
          iconColor: ColorStyle.white,
          actions: [
            GestureDetector(
              child: Container(
                child: Icon(Icons.more_horiz),
                height: 30,
                color: ColorStyle.red,
                padding: EdgeInsets.only(left: 15,right: 15),
              ),
              onTap: (){
                showSelectItem(context, null,items: [
                  LanguageLocalizations.of(context).received_envelope,
                  LanguageLocalizations.of(context).send_out_envelope,
                ],callback: (value){
                  if(value == LanguageLocalizations.of(context).received_envelope){
                    Navigator.of(context).popAndPushNamed("envelope_record",arguments: {"envelopeType":1});
                  }else{
                    Navigator.of(context).popAndPushNamed("envelope_record",arguments: {"envelopeType":2});
                  }
                });
              },
            )
          ]
        ).init(context),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                Container(height: 2,width: double.infinity,color: ColorStyle.yellow,),
                Container(height: 20,),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if(message != null)MessageAvatar(message),
                    if(message == null)AccountAvatar(Global.profile.currentAccount),
                    Container(width: 10,),
                    if(detail["userNick"] != null)Text(sprintf(LanguageLocalizations.of(context).master_envelope,[detail["userNick"] ?? ""]),style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16)),
                    Container(width: 5,),
                    if(detail["type"] != null && detail["type"] == 2)Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.all(3),
                      child: Text(LanguageLocalizations.of(context).compete,style: TextStyle(fontSize: 11,color: ColorStyle.white),),
                      decoration: BoxDecoration(
                        color: ColorStyle.yellow_dark,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    )
                  ],
                ),
                Container(height: 10,),
                Text(detail["remark"] ?? "",style: Constant.subText,),
                Container(height: 15,),
                if(detail["canBack"] == 1)GestureDetector(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(15, 5, 15, 5),
                    child: Text(LanguageLocalizations.of(context).refund_residue_envelope,style: TextStyle(color: ColorStyle.red),),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: ColorStyle.red,width: 1)
                    ),
                  ),
                  onTap: (){
                    Navigator.of(context).pushNamed("envelope_refund",arguments: {"envelope":detail});
                  },
                ),

                if(detail["createAddress"] == Global.profile.currentAccount?.address && detail["status"] == 2)Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(getStatus(),style: TextStyle(color: ColorStyle.subTextColor),),
                    Container(width: 5,),
                    GestureDetector(
                      child: Text(LanguageLocalizations.of(context).view_detail,style: TextStyle(color: ColorStyle.actionBlue,fontSize: 12),),
                      onTap: () async {
                        var result = await Navigator.of(context).pushNamed("envelope_detail_info",arguments: {"repacketNum":detail["redpacketNum"].toString()});
                        if(result == true){
                          getDetail();
                        }
                      },
                    )
                  ],
                ),

                Container(height: 20,),
                if(amount != null) Text("${amount ?? ""} ${detail["coin"] ?? ""}",style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold),),
                if(amount != null) Container(height: 15,),
                Container(height: 10,color: ColorStyle.lineColor,),
                Container(height: 10,),
                Container(
                  padding: EdgeInsets.fromLTRB(15, 10, 15, 10),
                  child: Row(
                    children: [
                      if(detail["amount"] != null) Text(sprintf(LanguageLocalizations.of(context).received_count,[detail["count"].toString(),detail["totalCount"].toString(),detail["amount"].toString(),detail["totalAmount"].toString(),detail["coin"]]),style: Constant.subText),
                    ],
                  ),
                ),
                Container(height: 8,),

                Container(height: 1,color: ColorStyle.lineColor,),

                Expanded(
                  child: RefreshListView(
                    itemCount: list?.length ?? 0,
                    onInit: (widget) async {
                      widget.setItemData([]);
                    },
                    onRefresh: (widget) async {
                      getDetail();
                    },
                    itemBuilder: (c,i){
                      var item = list?[i];
                      return Container(
                        padding: EdgeInsets.fromLTRB(15, 15, 15, 0),
                        child:  Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      if(!TextUtils.isEmpty(item["avatar"]) && item["avatar"].startsWith("http") == true) Expanded(
                                          child: ClipRRect(
                                            child: CachedNetworkImage(
                                              imageUrl: "${item["avatar"]}",
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                              height: double.infinity,
                                              fadeInDuration: Duration(milliseconds: 250),
                                              fadeOutDuration: Duration(milliseconds: 250),
                                              placeholder: (context, url) => Container(color: ColorStyle.gray,),
                                              errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
                                            ),
                                            borderRadius: BorderRadius.circular(50),
                                          )
                                      ),
                                      if(TextUtils.isEmpty(item["avatar"]) || item["avatar"].startsWith("http") == false) Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(5),
                                            child: RandomAvatar(item["address"] ?? ""),
                                          )
                                      ),
                                    ],
                                  ),
                                  width: 40,
                                  height: 40,
                                ),
                                Container(width: 10,),
                                Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(child: Text(item["nickName"])),
                                            Text((item["totalAmount"] ?? item["amount"]).toString()),
                                            Container(width: 5,),
                                            Text(item["coin"]),
                                          ],
                                        ),
                                        Container(height: 6,),
                                        Text(timestampToYMDHMS(DateTime.parse(item["time"]).millisecondsSinceEpoch),style: Constant.subText,),
                                      ],
                                    )
                                ),
                              ],
                            ),
                            Container(height: 15,),
                            Container(height: 1,color: ColorStyle.lineColor,margin: EdgeInsets.only(left: 50),),
                          ],
                        ),
                      );
                    },
                  ),
                ),

              ],
            ),
          ),
        )
    );

  }

  String getStatus(){
    switch(detail["status"]){
      case 0:
        return "";
      case 1:
        return "";
      case 2:
        return LanguageLocalizations.of(context).envelope_has_refunded;
    }
    return LanguageLocalizations.of(context).network;
  }

  void getDetail() async {
    try{
      showLoading(context);
      var result = await Api(context).envelopeDetail(Global.profile.currentAccount?.address, repacketNum);
      Navigator.of(context).pop();
      list = result["list"];
      list?.forEach((element) {
        if(Global.profile.currentAccount?.address == element["address"]){
          amount = element["amount"].toString();
        }
      });
      setState(() {
        detail = result;
      });
    }catch(e){
      Navigator.of(context).pop();
    }

  }

}
