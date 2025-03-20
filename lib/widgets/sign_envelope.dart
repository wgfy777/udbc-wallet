import 'dart:math';

import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:sprintf/sprintf.dart';

import '../common/global.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/web3_wallet.dart';
import '../common/widget.dart';
import '../models/coin.dart';


class SignEnvelopeView extends StatefulWidget {


  final dynamic data;
  final ValueChanged<bool?>? callback;

  SignEnvelopeView({
    Key? key,
    this.data,
    this.callback,
  }) : super(key: key);

  @override
  State createState() => _EnterNumberViewState();

}

class _EnterNumberViewState extends State<SignEnvelopeView> {

  dynamic object;
  bool isToken = false;
  bool isTransfer = false;
  String? tokenMethodId;
  String? tokenToAddress;
  String? tokenValue;
  String? symbol;
  int? maxGas;
  int? decimalNum;
  String? maxGasPrice;
  String? amount;
  String? tokenSymbol;
  BigInt? tokenDecimals;
  bool loading = true;

  @override
  void initState() {
    object = widget.data;
    symbol = widget.data?["coin"];
    decimalNum = widget.data?["decimals"];
    amount = widget.data?["amount"].toString();
    if(widget.data?["receive"] == true){
      amount = "0";
    }
    if(widget.data?["refund"] == true){
      amount = (widget.data["totalAmount"] - widget.data["amount"]).toString();
    }
    tokenToAddress = widget.data?["redpacketContract"];
    if(tokenToAddress == null){
      tokenToAddress = Global.profile.currentAccount?.address;
    }
    initData();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.all(15),
          padding: EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: ColorStyle.pageBackgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Image.asset("images/icon_logo.png",width: 60,),
              Container(height: 10,),
              Text(getTitle()),
              Container(height: 10,),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: ColorStyle.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [

                    Text("${(num.parse(amount!) / pow(10, decimalNum ?? 18)) ?? 0} ${symbol ?? ""}"),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [

              Expanded(
                child:Text(LanguageLocalizations.of(context).payment_address,style: TextStyle(color: ColorStyle.subLightTextColor),),
              ),
              Container(width: 15,),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(Global.profile.currentAccount?.address ?? "",style: TextStyle(fontSize: 14),),
                  ],
                ),
              ),
            ],
          ),
        ),

        Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [
              Expanded(
                child:Text(LanguageLocalizations.of(context).transfer_in_address,style: TextStyle(color: ColorStyle.subLightTextColor),),
              ),
              Container(width: 15,),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tokenToAddress ?? "",style: TextStyle(fontSize: 14),),
                  ],
                ),
              ),
            ],
          ),
        ),

        Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [
              Expanded(
                child:Text(LanguageLocalizations.of(context).network_fee,style: TextStyle(color: ColorStyle.subLightTextColor),),
              ),
              Container(width: 15,),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("~ ${maxGasPrice ?? 0}  ${Global.profile.currentAccount?.getMainCoin()?.coin ?? ""}",style: TextStyle(fontSize: 14),),
                  ],
                ),
              ),
            ],
          ),
        ),

        if(object["data"]!=null)Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [
              Expanded(
                child:Text(LanguageLocalizations.of(context).data_detail,style: TextStyle(color: ColorStyle.subLightTextColor),),
              ),
              Container(width: 15,),
              Expanded(
                flex: 4,
                child: Container(
                  height: 100,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: ColorStyle.editBackgroundColor,
                      borderRadius: BorderRadius.circular(10)
                  ),
                  child: SingleChildScrollView(
                    child: Text(object["data"],style: TextStyle(fontSize: 14),),
                  ),
                ),
              ),
            ],
          ),
        ),

        Container(height: 10,),

        Container(
          height: 1,
          color: ColorStyle.lineColor,
        ),

        Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [


              Expanded(
                  child: Container(
                    width: double.infinity,
                    height: Constant.buttonHeight,
                    margin: EdgeInsets.only(top: 20,bottom: 20),
                    alignment: Alignment.center,
                    child: SubButton(LanguageLocalizations.of(context).cancel, onTap: (){
                      Navigator.of(context).pop();
                    },borderRadius: BorderRadius.circular(50)),
                  )
              ),
              Container(width: 20,),

              Expanded(
                  child: Container(
                    width: double.infinity,
                    height: Constant.buttonHeight,
                    margin: EdgeInsets.only(top: 20,bottom: 20),
                    alignment: Alignment.center,
                    child: MainButton(LanguageLocalizations.of(context)!.confirm,onTap: loading ? null : () {
                      Navigator.of(context).pop();
                      if(widget.callback != null){
                        widget.callback!(true);
                      }
                    }  ,borderRadius: BorderRadius.circular(50),child: loading ? Container(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ColorStyle.white,
                      ),
                    ) : Text(LanguageLocalizations.of(context)!.confirm,style: TextStyle(color: Colors.white),)),
                  )
              ),

            ],
          ),
        ),

      ],
    );

  }

  String getTitle(){
    switch(widget.data["request"]){
      case "approve":
        return sprintf(LanguageLocalizations.of(context).apply_transfer_authorize,[symbol ?? ""]);
      case "send":
        return LanguageLocalizations.of(context).create_envelope;
      case "receive":
        return LanguageLocalizations.of(context).receive_envelope;
      case "refund":
        return LanguageLocalizations.of(context).envelope_refund;
    }
    return sprintf(LanguageLocalizations.of(context).apply_transfer_authorize,[symbol ?? ""]);
  }

  void initData() async {
    var _maxGas = Web3Wallet.estimateGas(Global.profile.currentNetwork?.rpcUrl,  object["redpacketContract"], Global.profile.currentAccount?.address, object["redpacketContract"]);
    var _gaxPrice = Web3Wallet.getGasPrice(Global.profile.currentNetwork?.rpcUrl,  );
    maxGas = await _maxGas;
    var gaxPrice = await _gaxPrice;
    maxGasPrice = (BigInt.from(maxGas!) * gaxPrice! / BigInt.from(pow(10, 18))).toStringAsFixed(6);
    loading = false;
    setState(() { });
  }
  void initData2() async {

    if(object["data"] != null){
      isToken = true;
      tokenMethodId = object["data"].substring(0, 10);
      isTransfer = tokenMethodId == "0xa9059cbb";
      switch(tokenMethodId){
        case "0xa9059cbb":
        case "0x095ea7b3":
          tokenToAddress = object["to"];
          // tokenToAddress = "0x"+object["data"].substring(74 - 40,74);
          tokenValue = BigInt.parse(object["data"].substring(74), radix: 16).toString();
          var _tokenSymbol = Web3Wallet.getETHTokenSymbol(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.address);
          var _tokenDecimals = Web3Wallet.getETHTokenDecimals(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.address);
          var _maxGas = Web3Wallet.estimateGas(Global.profile.currentNetwork?.rpcUrl,  object["redpacketContract"], Global.profile.currentAccount?.address, object["redpacketContract"]);
          var _gaxPrice = Web3Wallet.getGasPrice(Global.profile.currentNetwork?.rpcUrl,  );
          maxGas = await _maxGas;
          var gaxPrice = await _gaxPrice;
          maxGasPrice = (BigInt.from(maxGas!) * gaxPrice! / BigInt.from(pow(10, 18))).toStringAsFixed(6);
          tokenSymbol = await _tokenSymbol;
          tokenDecimals = await _tokenDecimals;
          amount = (BigInt.parse(tokenValue!) / BigInt.from(pow(10, num.parse(tokenDecimals.toString())))).toStringAsFixed(6);
          amount = Decimal.parse(amount!).toString();
          setState(() {

          });
          break;
        default:
          isToken = false;
          isTransfer = true;
          tokenToAddress = object["to"];
          var _maxGas = Web3Wallet.estimateGas(Global.profile.currentNetwork?.rpcUrl,  object["from"], object["to"], object["data"]);
          var _gaxPrice = Web3Wallet.getGasPrice(Global.profile.currentNetwork?.rpcUrl,  );
          maxGas = await _maxGas;
          var gaxPrice = await _gaxPrice;
          maxGasPrice = (BigInt.from(maxGas ?? 0) * gaxPrice! / BigInt.from(pow(10, 18))).toStringAsFixed(6);
          setState((){});
          break;
      }
    }else{
      isToken = false;
      isTransfer = true;
      maxGasPrice = (BigInt.from(num.parse(object["gas"]!)) * BigInt.from(num.parse(object["maxPriorityFeePerGas"]!)) / BigInt.from(pow(10, 18))).toStringAsFixed(6);
    }
    loading = false;
    setState(() { });

  }






}
