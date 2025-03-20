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


class WalletNoticeScreen extends StatefulWidget {

  WalletNoticeScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _WalletNoticeScreenState();

}

class _WalletNoticeScreenState extends State<WalletNoticeScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List? list;

  @override
  void initState() {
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
            title: LanguageLocalizations.of(context).wallet_pay,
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

                if(list!=null && list!.length > 0 == true)Expanded(
                    child: ListView.builder(
                      itemCount: list?.length ?? 0,
                      itemBuilder: (c,i){
                         var item = list?[i];
                         return Container(
                           padding: EdgeInsets.fromLTRB(15, 15, 15, 0),
                           margin: EdgeInsets.fromLTRB(15, 15, 15, 0),
                           decoration: BoxDecoration(
                             color: ColorStyle.white,
                             borderRadius: BorderRadius.circular(10),
                           ),
                           child:  Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [

                               Text(LanguageLocalizations.of(context).envelope_expired_notice),

                               Container(height: 20,),

                               Container(
                                 child: Text(item["type"] == 1 ? LanguageLocalizations.of(context).amount_refund : LanguageLocalizations.of(context).amount_refunded,style: TextStyle(fontSize: 14),),
                                 alignment: Alignment.center,
                               ),

                               Container(height: 10,),

                               Container(
                                 child: Text(item["backAmount"].toString() + " " + item["coin"] ,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18),),
                                 alignment: Alignment.center,
                               ),

                               Container(height: 20,),

                               Row(
                                 children: [
                                   Text(LanguageLocalizations.of(context).refund_reason,style: TextStyle(color: ColorStyle.subTextColor),),
                                   Container(width: 10,),
                                   Expanded(child: Text(LanguageLocalizations.of(context).envelope_has_not_been_claimed)),
                                 ],
                               ),

                               Container(height: 5,),
                               Row(
                                 children: [
                                   Text(LanguageLocalizations.of(context).expiration_time,style: TextStyle(color: ColorStyle.subTextColor),),
                                   Container(width: 10,),
                                   Text(timestampToYMDHMS(DateTime.parse(item["expiredTime"]).millisecondsSinceEpoch)),
                                 ],
                               ),
                               Container(height: 5,),
                               Row(
                                 children: [
                                   Text(LanguageLocalizations.of(context).payment_time,style: TextStyle(color: ColorStyle.subTextColor),),
                                   Container(width: 10,),
                                   Text(timestampToYMDHMS(DateTime.parse(item["createTime"]).millisecondsSinceEpoch)),
                                 ],
                               ),

                               Container(height: 20,),

                               Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),

                               GestureDetector(
                                 child: Container(
                                   child: Row(
                                     children: [
                                       Text(LanguageLocalizations.of(context).view_detail,),
                                       Expanded(child: Container()),
                                       Icon(Icons.navigate_next,color: ColorStyle.subTextColor,),
                                     ],
                                   ),
                                   padding: EdgeInsets.only(top: 15,bottom: 15),
                                   color: ColorStyle.white,
                                 ),
                                 onTap: (){
                                   Navigator.of(context).pushNamed("envelope_detail",arguments: {"repacketNum":item["repacketNum"].toString()});
                                 },
                               )

                             ],
                           ),
                         );
                    }),
                ),
                if(list==null || list?.length == 0) Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.only(top: 50),
                            child: Image.asset('images/img_no_data.png',width: 100,height: 100,),
                          ),
                          SizedBox(height: 30,),
                          Text(LanguageLocalizations.of(context).none_data,style: TextStyle(color: ColorStyle.subTextColor),)
                        ],
                      ),
                    )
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
      var result = await Api(context).envelopeBackList(Global.profile.currentAccount?.address);
      Navigator.of(context).pop();
      setState(() {
        list = result;
      });
    }catch(e){
      logPrint(e.toString());
      Navigator.of(context).pop();
    }
  }

}
