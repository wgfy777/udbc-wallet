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
import '../common/web3/envelope.dart';
import '../common/websocket_manager.dart';
import '../models/message.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/sign_envelope.dart';
import '../widgets/smart_text_field.dart';


class EnvelopeRefundScreen extends StatefulWidget {

  EnvelopeRefundScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _EnvelopeRefundScreenState();

}

class _EnvelopeRefundScreenState extends State<EnvelopeRefundScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  var envelope = {};

  @override
  void initState() {
    envelope = widget.arguments?["envelope"];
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
          title: LanguageLocalizations.of(context).refund
        ).init(context),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            width: double.infinity,
            child: Column(
              children: [

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(LanguageLocalizations.of(context).collection_address),
                      Container(height: 20,),
                      Text(TextUtils.simplifyAddress(envelope["createAddress"])),
                    ],
                  ),
                  color: ColorStyle.white,
                ),
                Container(height: 10,),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(LanguageLocalizations.of(context).refund_amount),
                          Expanded(child: Container()),
                          Text(envelope["coin"]),
                        ],
                      ),
                      Container(height: 20,),
                      Text((envelope["totalAmount"] - envelope["amount"]).toString() ),
                    ],
                  ),
                  color: ColorStyle.white,
                ),
                Container(height: 20,),


                Container(
                  width: double.infinity,
                  height: 50,
                  margin: EdgeInsets.all(Constant.pagePadding),
                  child: OutlinedButton(
                    onPressed: () async {

                      refund();
                    },
                    style: ButtonStyle(
                        side: MaterialStateProperty.all(BorderSide(color: ColorStyle.themeColor)),
                        shape: MaterialStateProperty.all(StadiumBorder()),
                        foregroundColor: MaterialStateProperty.resolveWith((states) {
                          return ColorStyle.white;
                        }),
                        backgroundColor: MaterialStateProperty.all(ColorStyle.themeColor)
                    ),
                    child: Text(LanguageLocalizations.of(context).confirm),
                  ),
                ),



              ],
            ),
          ),
        )
    );

  }

  void getDetail() async {
    try{
      showLoading(context);
      var result = await Api(context).envelopeDetail(Global.profile.currentAccount?.address, envelope["redpacketNum"].toString());
      Navigator.of(context).pop();
      setState(() {
        envelope = result;
      });
    }catch(e){
      Navigator.of(context).pop();
    }

  }

  void refund(){
    envelope["refund"] = true;
    envelope["request"] = "refund";
    envelope["decimals"] = 0;
    showInfoConfirm(context, LanguageLocalizations.of(context).apply_info_sign,
        cancel: LanguageLocalizations.of(context).denial,hideButton: true,backgroundColor: ColorStyle.white,customWidget: SignEnvelopeView(data: envelope,callback:(value) async {
          if(value == true){
            showIdentityVerification(context,onResult: (value) async {
              if(value == true){
                showLoading(context);
                var send = await Envelope.refund(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.getDecodePrivateKey(),envelope );
                if(send != null && send.startsWith("0x")){
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(true);
                  // Navigator.of(context).popAndPushNamed("envelope_detail_info",arguments: {"repacketNum":envelope["redpacketNum"].toString()});
                  
                }else{
                  Navigator.of(context).pop();
                  showWeb3Error(context, send);
                }
              }
            });
          }
        },));
  }

}
