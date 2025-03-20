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
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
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


class EnvelopeRecordScreen extends StatefulWidget {

  EnvelopeRecordScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _EnvelopeRecordScreenState();

}

class _EnvelopeRecordScreenState extends State<EnvelopeRecordScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  int envelopeType = 1;
  String? total;
  int? count;
  List? list;

  @override
  void initState() {
    envelopeType = widget.arguments?["envelopeType"];
    Future.delayed(Duration(milliseconds: 100),(){
      getDate();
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
            // GestureDetector(
            //   child: Container(
            //     child: Icon(Icons.more_horiz),
            //     height: 30,
            //     color: ColorStyle.red,
            //     padding: EdgeInsets.only(left: 15,right: 15),
            //   ),
            // )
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
                AccountAvatar(Global.profile.currentAccount),
                Container(height: 20,),
                Text(envelopeType == 1 ? LanguageLocalizations.of(context).received_total : LanguageLocalizations.of(context).send_total,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16)),
                Container(height: 10,),
                Text("\$${total ?? "0"}",style: TextStyle(fontSize: 40,fontWeight: FontWeight.bold),),
                Container(height: 10,),
                Container(height: 10,color: ColorStyle.lineColor,),
                Container(height: 10,),
                Container(
                  padding: EdgeInsets.fromLTRB(15, 10, 15, 10),
                  child: Row(
                    children: [
                      Text(sprintf(envelopeType == 1 ? LanguageLocalizations.of(context).received_envelope_count : LanguageLocalizations.of(context).send_envelope_count,[count ?? "0"]),style: Constant.subText),
                    ],
                  ),
                ),

                Container(height: 8,),

                Container(height: 1,color: ColorStyle.lineColor,),

                Expanded(
                    child: ListView.builder(
                      itemCount: list?.length ?? 0,
                      itemBuilder: (c,i){
                         var item = list?[i];
                         return Container(
                           padding: EdgeInsets.fromLTRB(15, 15, 15, 0),
                           child:  Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               Row(
                                 children: [
                                   Text(item["coin"]),
                                   Container(width: 5,),
                                   if(item["type"] == 2) Container(
                                     alignment: Alignment.center,
                                     padding: EdgeInsets.all(3),
                                     child: Text(LanguageLocalizations.of(context).compete,style: TextStyle(fontSize: 11,color: ColorStyle.white),),
                                     decoration: BoxDecoration(
                                       color: ColorStyle.yellow_dark,
                                       borderRadius: BorderRadius.circular(2),
                                     ),
                                   ),
                                   Expanded(child: Container()),
                                   Text((item["totalAmount"] ?? item["amount"]).toString())
                                 ],
                               ),
                               Container(height: 6,),
                               Text(timestampToYMDHMS(DateTime.parse(item["time"]).millisecondsSinceEpoch),style: Constant.subText,),
                               Container(height: 15,),
                               Container(height: 1,color: ColorStyle.lineColor,),
                             ],
                           ),
                         );
                    }),
                )

              ],
            ),
          ),
        )
    );

  }

  void getDate() async {
    try{
      showLoading(context);
      var result;
      if(envelopeType == 1){
        result = await Api(context).envelopeReceive(Global.profile.currentAccount?.address);
      }else{
        result = await Api(context).envelopeSend(Global.profile.currentAccount?.address);
      }
      Navigator.of(context).pop();
      setState(() {
        count = result["count"];
        if(envelopeType == 1){
          list = result["list"];
        }else{
          list = result["list"];
          list = list?.reversed.toList();
        }
        num t = 0;
        list?.forEach((element) {
          t = t + ((element["totalAmount"] ?? element["amount"]) * element["usdtPrice"]);
        });
        total = t.toString();
      });
    }catch(e){
      logPrint(e.toString());
      Navigator.of(context).pop();
    }
  }

}
