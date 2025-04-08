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
import 'package:FlutterProject/common/message_manager.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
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
import 'package:uuid/uuid.dart';

import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/web3/envelope.dart';
import '../common/websocket_manager.dart';
import '../models/coin.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/sign_envelope.dart';
import '../widgets/sign_transaction.dart';
import '../widgets/smart_text_field.dart';


class EnvelopeSendScreen extends StatefulWidget {

  EnvelopeSendScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _EnvelopeSendScreenState();

}

class _EnvelopeSendScreenState extends State<EnvelopeSendScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  Session? session;
  int envelopeType = 2;
  String? total = "0";
  String? number = "1";
  String? envelopeText;
  Coin? coin;
  var textController = TextEditingController();

  @override
  void initState() {
    session = widget.arguments?["session"];
    List<Coin?>? list = Global.profile.getCoins();
    list?.forEach((element) {
      if (coin == null) {
        if(element?.coinType != 1){
          coin = element;
        }
      }
    });
    // if (coin == null) {
    //   coin = Global.profile.currentAccount?.getMainCoin();
    // }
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
          title: LanguageLocalizations.of(context).send_envelope,
        ).init(context),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            padding: EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                GestureDetector(
                  child: Row(
                    children: [
                      Text(envelopeType == 2 ? LanguageLocalizations.of(context).fortune_envelope : LanguageLocalizations.of(context).general_envelope,style: TextStyle(fontSize: 16,color: ColorStyle.orange,),),
                      Icon(Icons.keyboard_arrow_down,color: ColorStyle.orange,)
                    ],
                  ),
                  onTap: (){
                    showSelectItem(context, null,items: [LanguageLocalizations.of(context).fortune_envelope,LanguageLocalizations.of(context).general_envelope],callback: (value){
                      Navigator.of(context).pop();
                      setState(() {
                        if(value == LanguageLocalizations.of(context).fortune_envelope){
                          envelopeType = 2;
                        }else{
                          envelopeType = 1;
                        }
                      });
                    });
                  },
                ),


                Container(
                  decoration: BoxDecoration(
                    color: ColorHolder.card,
                    borderRadius: BorderRadius.circular(15)
                  ),
                  padding: EdgeInsets.all(15),
                  margin: EdgeInsets.only(top: 15,bottom: 15),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(LanguageLocalizations.of(context).select_currency)),
                          Text(LanguageLocalizations.of(context).balance2 + ":"),
                          Text("${simplifyTokenAmount(coin?.balance) ?? "0"}"),
                          Container(width: 5,),
                          GestureDetector(
                            child: Text("MAX",style: TextStyle(color: ColorStyle.actionBlue),),
                            onTap: (){
                              setState(() {
                                textController.text = simplifyTokenAmount(coin?.balance);
                                total = coin?.balance;
                              });
                            },
                          )

                        ],
                      ),
                      Container(height: 15,),
                      Row(
                        children: [
                          if(coin != null) CoinIcon(coin),
                          if(coin == null) Icon(Icons.help_outline_rounded,color: ColorHolder.subText,size: 40,),
                          Container(width: 10,),
                          Column(
                            children: [
                              GestureDetector(
                                child: Row(
                                  children: [
                                    if(coin != null) Text(coin?.coin ?? "",style: TextStyle(),),
                                    if(coin == null) Text(LanguageLocalizations.of(context).please_select_coin,style: TextStyle(color: ColorHolder.subText),),
                                    Icon(Icons.keyboard_arrow_down,color: ColorHolder.subText)
                                  ],
                                ),
                                onTap: () async {
                                  var result = await Navigator.of(context).pushNamed("select_coin");
                                  if(result != null && result is Coin){
                                    showLoading(context);
                                    await result.getBalance(Global.profile.currentNetwork, Global.profile.currentAccount);
                                    Navigator.of(context).pop();
                                    setState(() {
                                      coin = result;
                                    });
                                  }else{
                                    coin = null;
                                  }
                                },
                              ),
                            ],
                          ),
                          Expanded(
                              child: SmartTextField(
                                controller: textController,
                                hideLine: true,
                                fontSize: 18,
                                textAlign: TextAlign.end,
                                hintText: LanguageLocalizations.of(context).please_enter_number,
                                textInputType: TextInputType.numberWithOptions(decimal: true),
                                onChanged: (value){
                                  setState(() {
                                    total = value;
                                  });
                                },
                              )
                          )
                        ],
                      ),
                    ],
                  ),
                ),


                Container(
                  decoration: BoxDecoration(
                    color: ColorHolder.card,
                    borderRadius: BorderRadius.circular(15)
                  ),
                  padding: EdgeInsets.all(15),
                  margin: EdgeInsets.only(top: 15,bottom: 15),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Image.asset("images/icon_envelope.png"),
                          Container(width: 10,),
                          Text(LanguageLocalizations.of(context).envelope_number,style: TextStyle(),),
                          Expanded(
                              child: SmartTextField(
                                hideLine: true,
                                fontSize: 18,
                                textAlign: TextAlign.end,
                                hintText: LanguageLocalizations.of(context).enter_number,
                                textInputType: TextInputType.number,
                                onChanged: (value){
                                  setState(() {
                                    number = value;
                                  });
                                },
                              )
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if(envelopeType == 1) Container(
                  decoration: BoxDecoration(
                    color: ColorHolder.card,
                    borderRadius: BorderRadius.circular(15)
                  ),
                  padding: EdgeInsets.all(15),
                  margin: EdgeInsets.only(top: 15,bottom: 15),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(LanguageLocalizations.of(context).individual_amount,style: TextStyle(),),
                          Expanded(
                              child: Container(),
                          ),
                          Text(getAmount(),style: TextStyle(color: ColorStyle.subTextColor),)
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: ColorHolder.card,
                    borderRadius: BorderRadius.circular(15)
                  ),
                  padding: EdgeInsets.all(15),
                  margin: EdgeInsets.only(top: 15,bottom: 15),
                  child:  SmartTextField(
                    maxLines: null,
                    hideLine: true,
                    hintText: LanguageLocalizations.of(context).good_luck,
                    onChanged: (value){
                      setState(() {
                        envelopeText = value;
                      });
                    },
                  )
                ),


                Container(height: 15,),
                Container(
                  child: Text("\$${(num.parse(TextUtils.isEmpty(total) ? "0" : total!) * (coin?.usdtPrice ?? 0)).toStringAsFixed(2)}",style: TextStyle(fontSize: 30),),
                  alignment: Alignment.center,
                ),
                Container(height: 15,),

                Container(
                  width: double.infinity,
                  height: 50,
                  margin: EdgeInsets.all(Constant.pagePadding),
                  child: SmartButton(
                    text: LanguageLocalizations.of(context).insert_money_to_envelope,
                    backgroundColor: ColorStyle.red,
                    radius: 15,
                    textColor: ColorStyle.white,
                    focusColor: ColorStyle.crimson,
                    onPressed: () async {
                      approve();
                    }
                  ),
                ),


              ],
            ),
          ),
        )
    );

  }
  
  String getAmount(){
    if(TextUtils.isEmpty(total) || TextUtils.isEmpty(number)){
      return "0";
    }
    return (num.parse(total!) / num.parse(number!)).toStringAsFixed(2);
  }


  void approve() async {
    if(total == null || total == ''){
      showError(context, LanguageLocalizations.of(context).please_enter_number);
      return;
    }
    if(number == null || number == ''){
      showError(context, LanguageLocalizations.of(context).please_enter_number);
      return;
    }
    if( double.parse(total.toString()) > double.parse(coin!.balance.toString()) ){
      showError(context, LanguageLocalizations.of(context).insufficient_balance);
      return;
    }
    try{
      showLoading(context);
      var result = await Api(context).envelopeCreate(Global.profile.currentAccount?.address, coin?.contractAddress, session?.chatId, total, number, Global.profile.currentNetwork?.chainNum, envelopeType, envelopeText ?? LanguageLocalizations.of(context).good_luck);
      var balance = await Envelope.query(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.getDecodePrivateKey(), result);
      var needApprove = false;
      if(balance != null){
        if(BigInt.parse(balance) < BigInt.from(num.parse(result["amount"].toString()))){
          needApprove = true;
        }
      }else{
        needApprove = true;
      }
      Navigator.of(context).pop();
      if(needApprove){
        result["request"] = "approve";
        showInfoConfirm(context, LanguageLocalizations.of(context).apply_info_sign,
            cancel: LanguageLocalizations.of(context).denial,hideButton: true,customWidget: SignEnvelopeView(data: result,callback:(value) async {
              if(value == true){
                showIdentityVerification(context,onResult: (value) async {
                  if(value == true){
                    showLoading(context);
                    var approve = await Envelope.approve(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.getDecodePrivateKey(), result);
                    if(approve == null || approve.startsWith("0x")){
                      send(result);
                    }else{
                      Navigator.of(context).pop();
                      showWeb3Error(context, approve);
                    }
                  }
                });
              }
            },));
      }else{
        send(result);
      }

    }catch(e){
      Navigator.of(context).pop();
    }
  }

  void send(dynamic result) async {
    try{
      var redpacketNum = result["redpacketNum"];
      result["request"] = "send";
      showInfoConfirm(context, LanguageLocalizations.of(context).apply_info_sign,
          cancel: LanguageLocalizations.of(context).denial,hideButton: true,backgroundColor: ColorStyle.white,customWidget: SignEnvelopeView(data: result,callback:(value) async {
            if(value == true){
              showIdentityVerification(context,onResult: (value) async {
                if(value == true){
                  showLoading(context);
                  var send = await Envelope.send(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.getDecodePrivateKey(), result);
                  if(send != null && send.startsWith("0x")){
                    // showLoading(context,text: LanguageLocalizations.of(context).confirming_blockchain_data);
                    // getDetail(redpacketNum.toString());
                    Map<String, dynamic> extras = {};
                    extras["total"] = total;
                    extras["envelopNumber"] = number;
                    extras["envelopType"] = envelopeType;
                    extras["redpacketNum"] = redpacketNum;
                    await MessageManager.sendMessage(
                        context, TextUtils.isEmpty(envelopeText) ? LanguageLocalizations.of(context).good_luck : envelopeText, session, msgType: 21, extras: extras);
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(true);
                  }else{
                    Navigator.of(context).pop();
                    showWeb3Error(context, send);
                  }
                }
              });
            }
          },));
    }catch(e){
      Navigator.of(context).pop();
    }
  }


  Future<dynamic> getDetail(String redpacketNum) async {
    try{
      var result = await Api(context).envelopeDetail(Global.profile.currentAccount?.address, redpacketNum);
      // Navigator.of(context).pop();
      Map<String, dynamic> extras = {};
      extras["total"] = total;
      extras["envelopNumber"] = number;
      extras["envelopType"] = envelopeType;
      extras["redpacketNum"] = redpacketNum;
      await MessageManager.sendMessage(
          context, TextUtils.isEmpty(envelopeText) ? LanguageLocalizations.of(context).good_luck : envelopeText, session, msgType: 21, extras: extras);
      Navigator.of(context).pop();
      Navigator.of(context).pop(true);
    }catch(e){
      Future.delayed(Duration(milliseconds: 1000),(){
        getDetail(redpacketNum);
      });
    }
  }

}
