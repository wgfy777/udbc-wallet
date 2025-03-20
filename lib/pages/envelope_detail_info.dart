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


class EnvelopeDetailInfoScreen extends StatefulWidget {

  EnvelopeDetailInfoScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _EnvelopeDetailInfoScreenState();

}

class _EnvelopeDetailInfoScreenState extends State<EnvelopeDetailInfoScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  var detail;
  var repacketNum;

  @override
  void initState() {
    repacketNum = widget.arguments?["repacketNum"];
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
            backgroundColor: ColorStyle.pageBackgroundColor
        ).init(context),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: detail!= null ? Container(
            width: double.infinity,
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                Container(height: 15,),

                Container(
                  child: Image.asset("images/icon_envelope_big.png"),
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: ColorStyle.orange.withAlpha(100)
                  ),
                ),

                Container(height: 20,),

                Text(LanguageLocalizations.of(context).envelope_refund),

                Container(height: 10,),

                Container(
                  child: Text(detail["backAmount"].toString() + " " + detail["coin"] ,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18),),
                  alignment: Alignment.center,
                ),

                Container(height: 20,),
                Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),
                Container(height: 20,),

                // Row(
                //   children: [
                //     Text(LanguageLocalizations.of(context).refund_reason,style: TextStyle(color: ColorStyle.subTextColor),),
                //     Container(width: 10,),
                //     Text(LanguageLocalizations.of(context).envelope_has_not_been_claimed),
                //   ],
                // ),
                //
                // Container(height: 20,),
                // Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),
                // Container(height: 20,),

                Row(
                  children: [
                    Text(LanguageLocalizations.of(context).current_state,style: TextStyle(color: ColorStyle.subTextColor),),
                    Container(width: 10,),
                    Text(getStatus(),style: TextStyle(color: ColorStyle.subTextColor),),
                  ],
                ),
                Container(height: 10,),

                // Row(
                //   children: [
                //     Text(LanguageLocalizations.of(context).envelope_detail,style: TextStyle(color: ColorStyle.subTextColor),),
                //     Container(width: 10,),
                //     Text(LanguageLocalizations.of(context).envelope_has_not_been_claimed),
                //   ],
                // ),
                // Container(height: 10,),

                Row(
                  children: [
                    Text(LanguageLocalizations.of(context).refund_time,style: TextStyle(color: ColorStyle.subTextColor),),
                    Container(width: 10,),
                    Text(detail["backTime"] ?? ""),
                  ],
                ),

                Container(height: 10,),

                Row(
                  children: [
                    Text(LanguageLocalizations.of(context).transfer_in_address,style: TextStyle(color: ColorStyle.subTextColor),),
                    Container(width: 10,),
                    Expanded(child: Text(detail["inAddress"] ?? "")),
                  ],
                ),
                Container(height: 10,),

                Row(
                  children: [
                    Text(LanguageLocalizations.of(context).transfer_out_address,style: TextStyle(color: ColorStyle.subTextColor),),
                    Container(width: 10,),
                    Expanded(child: Text(detail["outAddress"] ?? "")),
                  ],
                ),
                Container(height: 10,),

                Row(
                  children: [
                    Text(LanguageLocalizations.of(context).transaction_id,style: TextStyle(color: ColorStyle.subTextColor),),
                    Container(width: 10,),
                    Expanded(child: Text(detail["backHash"] ?? "")),
                  ],
                ),
                Container(height: 10,),

                Row(
                  children: [
                    Text(LanguageLocalizations.of(context).network,style: TextStyle(color: ColorStyle.subTextColor),),
                    Container(width: 10,),
                    Row(
                      children: [
                        Text(detail["chainName"] ?? ""),
                        Container(width: 10,),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: CachedNetworkImage(
                            width: 36,
                            height: 36,
                            imageUrl: detail["chainImg"],
                            placeholder: (context, url) => Container(color: ColorStyle.gray,),
                            errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
                          ),
                        )
                      ],
                    )
                  ],
                ),
                Container(height: 10,),

              ],
            ),
          ) : Container(),
        )
    );

  }

  String getStatus(){
    switch(detail["status"]){
      case 0:
        return LanguageLocalizations.of(context).envelope_unfinished;
      case 1:
        return LanguageLocalizations.of(context).envelope_finished;
      case 2:
        return LanguageLocalizations.of(context).envelope_refunded;

    }
    return LanguageLocalizations.of(context).network;
  }

  void getDetail() async {
    try{
      showLoading(context);
      var result = await Api(context).envelopeBackDetail(Global.profile.currentAccount?.address, repacketNum?.toString());
      Navigator.of(context).pop();
      setState(() {
        detail = result;
      });
    }catch(e){
      Navigator.of(context).pop();
    }

  }

}
