import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/bottom_sheet.dart';
import '../common/style/common_style.dart';
import '../common/web3_wallet.dart';
import '../common/widget.dart';
import '../models/coin.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class TransferAccountOperationScreen extends StatefulWidget {


  TransferAccountOperationScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;


  @override
  State createState() => new _TransferAccountOperationScreenState();

}

class _TransferAccountOperationScreenState extends State<TransferAccountOperationScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  TextEditingController? controller;
  TextEditingController? amountController;

  String? address;
  String? decimal;
  String? amount;
  Coin? coin;
  String? symbol;
  String? balance;


  Timer? _timer;
  int _second = 0;

  @override
  void initState() {
    super.initState();
    Global.profile.getCoins()?.forEach((element) {
      if(element?.coinType == 1){
        coin = element;
      }
    });
    if(coin != null){
      symbol = coin?.coin;
      balance = coin?.balance;
    }
    controller = TextEditingController();
    amountController = TextEditingController();
    if (widget.arguments?["address"] != null) {
      address = widget.arguments?["address"];
      controller?.text = address!;
    }


    Future.delayed(Duration(milliseconds: 1000),(){
      _timer = Timer.periodic(Duration(milliseconds: 100), (callback) {
        if (_second == 950) {
          setState(() {
            _second = 0;
          });
        } else {
          setState(() {
            _second = _second + 10;
          });
        }
      });
    });
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).transfer_account,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(
                  padding: EdgeInsets.fromLTRB(Constant.pagePadding, Constant.pagePadding, Constant.pagePadding, 0),
                  color: ColorHolder.tab,
                  child: Stack(
                    children: [
                      Container(
                        child: SmartTextField(
                          title: LanguageLocalizations.of(context).receive_address,
                          hintText: LanguageLocalizations.of(context).enter_or_paste_address,
                          controller: controller,
                          fontSize: 16,
                          maxLines: null,
                          textInputType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          hideLine: true,
                          onChanged: (value){
                            address = value;
                          },
                        ),
                        margin: EdgeInsets.only(right: 50),
                      ),
                    ],
                  ),
                ),


                Container(
                  padding: EdgeInsets.fromLTRB(Constant.pagePadding, Constant.pagePadding, Constant.pagePadding, Constant.pagePadding),
                  color: ColorHolder.tab,
                  child: Stack(
                    children: [
                      Align(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GestureDetector(
                              child: Container(
                                decoration: BoxDecoration(
                                    color: ColorHolder.buttonGray,
                                    borderRadius: BorderRadius.circular(50)
                                ),
                                padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                                child: Row(
                                  children: [
                                    Image.asset("images/icon_scan.png",color: ColorHolder.icon,width: 12,),
                                    Container(width: 4,),
                                    Text(LanguageLocalizations.of(context).scan,style: TextStyle(fontSize: 13),)
                                  ],
                                ),
                              ),
                              onTap: () async {
                                var result = await Navigator.of(context).pushNamed("scan");
                                if(result != null){
                                  setState(() {
                                    address = result.toString().split("&")[0];
                                    controller?.text = address!;
                                  });
                                }
                              },
                            ),
                            Container(width: 10,),
                            GestureDetector(
                              child: Container(
                                decoration: BoxDecoration(
                                    color: ColorHolder.buttonGray,
                                    borderRadius: BorderRadius.circular(50)
                                ),
                                padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                                child: Row(
                                  children: [
                                    Image.asset("images/icon_copy3.png",color: ColorHolder.icon,width: 12,),
                                    Container(width: 4,),
                                    Text(LanguageLocalizations.of(context).paste,style: TextStyle(fontSize: 13),)
                                  ],
                                ),
                              ),
                              onTap: () async {
                                ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
                                if(data != null && data.text != null){
                                  address = data.text.toString();
                                  controller?.text = address!;
                                }
                              },
                            ),
                            Container(width: 10,),
                            GestureDetector(
                              child: Container(
                                decoration: BoxDecoration(
                                    color: ColorHolder.buttonGray,
                                    borderRadius: BorderRadius.circular(50)
                                ),
                                padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                                child: Row(
                                  children: [
                                    Image.asset("images/icon_note.png",color: ColorHolder.icon),
                                    Container(width: 4,),
                                    Text(LanguageLocalizations.of(context).select_friend,style: TextStyle(fontSize: 13),)
                                  ],
                                ),
                              ),
                              onTap: () async {
                                // var result = await Navigator.of(context).pushNamed("address_book");
                                // if(result != null){
                                //   address = result as String?;
                                //   controller?.text = address!;
                                // }
                                var _context = context;
                                showSelectContact(_context,onSelect: (list) async {
                                  try{
                                    // Navigator.of(context).pop();
                                    setState(() {
                                      address = list![0]?.contact;
                                      controller?.text = list![0]!.contact!.toString();
                                    });
                                  }catch(e){
                                    Navigator.of(context).pop();
                                    print(e);
                                  }
                                },mixCount: 1,maxCount: 1);
                              },
                            ),
                          ],
                        ),
                        alignment: Alignment.bottomRight,
                      )
                    ],
                  ),
                ),

                Container(height: 10,color: ColorStyle.lineColor,),

                TabItem(title: LanguageLocalizations.of(context).select_currency,rightSubWidget: Row(
                  children: [
                    CoinIcon(coin,width: 20),
                    Container(width: 4,),
                    Text(symbol ?? ""),
                  ],
                ), onTap: () async {
                  var result = await Navigator.of(context).pushNamed("select_token");
                  if(result != null){
                    setState(() {
                      symbol = (result as Coin).coin;
                      coin = result;
                      balance = result.balance;
                    });
                  }
                }),

                Container(height: 10,color: ColorStyle.lineColor,),

                Container(
                  padding: EdgeInsets.all(Constant.pagePadding),
                  color: ColorHolder.tab,
                  child: Column(
                    children: [

                      Container(
                        height: 80,
                        child: Stack(
                          children: [
                            SmartTextField(
                              title: LanguageLocalizations.of(context).transfer_number,
                              hintText: LanguageLocalizations.of(context).please_enter_number,
                              controller: amountController,
                              textInputType: TextInputType.numberWithOptions(decimal: true),
                              hideLine: true,
                              onChanged: (value){
                                amount = value;
                              },
                            ),
                            Align(
                              child: Text("${LanguageLocalizations.of(context).usable} ：${simplifyTokenAmount(balance)} ${symbol}",style: TextStyle(color: ColorStyle.hintTextColor),),
                              alignment: Alignment.topRight,
                            ),
                            Align(
                              child: GestureDetector(
                                child: Container(
                                  padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                                  margin: EdgeInsets.only(bottom: 10),
                                  child: Text(LanguageLocalizations.of(context).all,style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                  decoration: BoxDecoration(
                                      color: ColorHolder.tab,
                                      borderRadius: BorderRadius.circular(15),
                                      border: Border.all(width: 1,color: ColorStyle.hintTextColor)
                                  ),
                                ),
                                onTap: (){
                                  setState(() {
                                    amount = coin?.balance;
                                    amountController?.text = simplifyTokenAmount(coin?.balance);
                                  });
                                },
                              ),
                              alignment: Alignment.bottomRight,
                            )
                          ],
                        ),
                      ),

                      Container(height: 1,color: ColorStyle.lineColor,),



                    ],
                  ),
                ),

                Container(height: 10),


                if(false)Container(
                  padding: EdgeInsets.all(Constant.pagePadding),
                  color: ColorStyle.white,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(LanguageLocalizations.of(context).network_fee),
                          Container(width: 5,),
                          Image.asset("images/icon_help.png"),
                          Container(width: 10,),
                          Container(
                            child: Container(
                              width: 8,
                              height: 8,
                              margin: EdgeInsets.all(4),
                              child: CircularProgressIndicator(
                                strokeWidth: 8,
                                valueColor: AlwaysStoppedAnimation<Color>(ColorStyle.themeColor),
                                value: _second.toDouble() / 1000,
                              ),
                            ),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(width: 1,color: ColorStyle.themeColor)
                            ),
                          ),
                          Container(width: 10,),
                          Text("${10 - (_second ~/ 100)}" + LanguageLocalizations.of(context).after_update,style: TextStyle(color: ColorStyle.themeColor),),

                        ],
                      ),


                      if(false)Container(
                        padding: EdgeInsets.all(Constant.pagePadding),
                        margin: EdgeInsets.only(top: Constant.pagePadding),
                        decoration: BoxDecoration(
                          color: ColorStyle.gray.withAlpha(150),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                
                                Image.asset("images/icon_bike.png"),
                                Container(width: 10,),
                                Text(LanguageLocalizations.of(context).recommend),
                                Expanded(child: Container(width: 10,)),
                                Text("预计 15 秒",style: TextStyle(color: ColorStyle.themeColor),),
                                
                              ],
                            ),
                            Container(height: 5,),
                            Row(
                              children: [

                                Text(LanguageLocalizations.of(context).estimated_cost,style: Constant.subText,),
                                Expanded(child: Container(width: 10,)),
                                Text("\$0.0292",style: TextStyle(fontSize: 14,color: ColorStyle.hintTextColor),),
                                Container(width: 4,),
                                Text("0.0000183 ETH",style: TextStyle(fontSize: 14),),

                              ],
                            ),
                            Container(height: 5,),
                            Row(
                              children: [

                                Text(LanguageLocalizations.of(context).max_cost,style: Constant.subText,),
                                Expanded(child: Container(width: 10,)),
                                Text("\$0.0292",style: TextStyle(fontSize: 14,color: ColorStyle.hintTextColor),),
                                Container(width: 4,),
                                Text("0.0000183 ETH",style: TextStyle(fontSize: 14),),

                              ],
                            ),
                            Container(height: 5,),


                            Container(
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(width: 1,color: ColorStyle.themeColor),
                                color: ColorStyle.themeColor.withAlpha(30)
                              ),
                              child: Text(LanguageLocalizations.of(context).estimated_cost_and_max_cost,style: TextStyle(color: ColorStyle.themeColor,fontSize: 12),),
                            )


                          ],
                        ),
                      )

                    ],
                  ),
                ),


                Container(height: 20,),


                Container(
                  width: double.infinity,
                  height: 50,
                  margin: EdgeInsets.all(Constant.pagePadding),
                  child: MainButton(LanguageLocalizations.of(context).confirm,onTap: () async {
                    transactions();
                  },borderRadius: BorderRadius.circular(50)),
                ),


              ],
            ),
          ),
        )
    );

  }


  void transactions() async {
    if(address == null || address!.isEmpty){
      showError(context, LanguageLocalizations.of(context).enter_or_paste_address);
      return;
    }
    // if(!address!.startsWith("0x")){
    //   showError(context, LanguageLocalizations.of(context).address_illegal);
    //   return;
    // }
    if(amount == null || amount!.isEmpty){
      showError(context, LanguageLocalizations.of(context).please_enter_number);
      return;
    }
    if(num.parse(amount!) <= 0){
      showError(context, LanguageLocalizations.of(context).transfer_must_greater_0);
      return;
    }

    FocusScope.of(context).requestFocus(_blankNode);
    startTransaction(context, coin, address, amount,onResult: (value){
      balance = value;
      setState(() {});
    });
  }

}
