import 'dart:math';

import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/widget.dart';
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
import '../models/coin.dart';


class SignTransactionView extends StatefulWidget {


  final dynamic message;
  final ValueChanged<bool?>? callback;

  SignTransactionView({
    Key? key,
    this.message,
    this.callback,
  }) : super(key: key);

  @override
  State createState() => _EnterNumberViewState();

}

class _EnterNumberViewState extends State<SignTransactionView> {

  dynamic object;
  bool isToken = false;
  bool isTransfer = false;
  String? tokenMethodId;
  String? tokenToAddress;
  String? tokenValue;
  int? maxGas;
  String? maxGasPrice;
  Coin? coin;
  String? amount;
  String? tokenSymbol;
  BigInt? tokenDecimals;
  bool loading = true;

  @override
  void initState() {
    object = widget.message?["object"];
    var list = Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()];
    list?.forEach((element) {
      if(element?.coinType == 1){
        coin = element;
      }
    });
    if(!TextUtils.isEmpty(object["value"])){
      amount = (num.parse(object["value"]) / pow(10, 18)).toStringAsFixed(6);
      amount = Decimal.parse(amount!).toString();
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
            color: ColorStyle.editBackgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Image.asset("images/icon_logo.png",width: 60,),
              Container(height: 10,),
              if(isToken && !isTransfer) Text(sprintf(LanguageLocalizations.of(context).apply_transfer_authorize,[tokenSymbol ?? ""])),
              if(isToken && isTransfer) Text(LanguageLocalizations.of(context).transfer_out_now),
              if(!isToken) Text(LanguageLocalizations.of(context).transaction_detail),
              Container(height: 10,),
              if(isTransfer) Container(
                width: double.infinity,
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: ColorStyle.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text("${amount ?? 0} ${tokenSymbol ?? coin?.coin}"),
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
                child:Text(LanguageLocalizations.of(context).send_address,style: TextStyle(color: ColorStyle.subLightTextColor),),
              ),
              Container(width: 15,),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(object["from"],style: TextStyle(fontSize: 14),),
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
              if(isTransfer)Expanded(
                child:Text(LanguageLocalizations.of(context).receive_address,style: TextStyle(color: ColorStyle.subLightTextColor),),
              ),
              if(!isTransfer)Expanded(
                child:Text(isToken ? LanguageLocalizations.of(context).authorize_address :LanguageLocalizations.of(context).transfer_in_address,style: TextStyle(color: ColorStyle.subLightTextColor),),
              ),
              Container(width: 15,),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tokenToAddress ?? object["to"],style: TextStyle(fontSize: 14),),
                  ],
                ),
              ),
            ],
          ),
        ),

        if(!isTransfer)Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [
              Expanded(
                child:Text(LanguageLocalizations.of(context).authorize_number,style: TextStyle(color: ColorStyle.subLightTextColor),),
              ),
              Container(width: 15,),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text((num.parse(amount ?? "0") > 100000000 ? LanguageLocalizations.of(context).unlimited  : amount) ?? "0",style: TextStyle(fontSize: 14),),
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
                    Text("~ ${maxGasPrice ?? 0}  ${coin?.coin}",style: TextStyle(fontSize: 14),),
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
                      child: SubButton(
                          LanguageLocalizations.of(context).cancel,
                          borderRadius: BorderRadius.circular(50),
                          onTap: (){
                            Navigator.of(context).pop();
                          }
                      )
                  )
              ),
              Container(width: 20,),
              Expanded(
                  child: Container(
                      width: double.infinity,
                      height: Constant.buttonHeight,
                      margin: EdgeInsets.only(top: 20,bottom: 20),
                      alignment: Alignment.center,
                      child: MainButton( null,
                        borderRadius: BorderRadius.circular(50),
                        child: loading ? Container(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ColorStyle.white,
                          ),
                        ) : Text(LanguageLocalizations.of(context)!.confirm,style: TextStyle(color: ColorHolder.textWhite),),
                        onTap: loading ? null : () {
                          Navigator.of(context).pop();
                          if(widget.callback != null){
                            widget.callback!(true);
                          }
                        } ,
                      )
                  )
              ),
            ],
          ),
        ),

      ],
    );

  }

  void initData() async {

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
          var _tokenSymbol = Web3Wallet.getETHTokenSymbol(Global.profile.currentNetwork?.rpcUrl, object["to"]);
          var _tokenDecimals = Web3Wallet.getETHTokenDecimals(Global.profile.currentNetwork?.rpcUrl, object["to"]);
          var _maxGas = Web3Wallet.estimateGas(Global.profile.currentNetwork?.rpcUrl,  object["from"], object["to"], object["data"]);
          var _gaxPrice = Web3Wallet.getGasPrice(Global.profile.currentNetwork?.rpcUrl,  );
          maxGas = await _maxGas;
          var gaxPrice = await _gaxPrice;
          maxGasPrice = (BigInt.from(maxGas!) * gaxPrice! / BigInt.from(pow(10, 18))).toStringAsFixed(8);
          tokenSymbol = await _tokenSymbol;
          tokenDecimals = await _tokenDecimals;
          amount = (BigInt.parse(tokenValue!) / BigInt.from(pow(10, num.parse(tokenDecimals.toString())))).toStringAsFixed(8);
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
          if(maxGas == null){
            maxGas = await Web3Wallet.estimateGas(Global.profile.currentNetwork?.rpcUrl,  object["to"], object["from"], object["data"]);
          }
          maxGasPrice = (BigInt.from(maxGas ?? 0) * gaxPrice! / BigInt.from(pow(10, 18))).toStringAsFixed(8);
          setState((){});
          break;
      }
    }else{
      isToken = false;
      isTransfer = true;
      maxGasPrice = (BigInt.from(num.parse(object["gas"]!)) * BigInt.from(num.parse(object["maxPriorityFeePerGas"]!)) / BigInt.from(pow(10, 18))).toStringAsFixed(8);
    }
    loading = false;
    setState(() { });

  }






}
