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
import 'package:provider/provider.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/websocket_manager.dart';
import '../models/coin.dart';
import '../models/message.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SelectCoinScreen extends StatefulWidget {

  SelectCoinScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SelectCoinScreenState();

}

class _SelectCoinScreenState extends State<SelectCoinScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List<Network?>? networkList = Global.profile.networkList;
  List<Coin?>? coinList = [];
  Network? selectedNetwork;

  @override
  void initState() {
    if(networkList == null){
      networkList = [];
    }
    if(networkList!.length > 0){
      networkList?.forEach((element) {
        if(element?.id == Global.profile.currentNetwork?.id){
          selectedNetwork = element;
        }
      });
      coinList = Global.profile.coinMap?[selectedNetwork?.chainNum?.toString()];
      networkList?.forEach((element) {
        getMainCoin(element!);
      });
    }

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
          title: LanguageLocalizations.of(context).select_currency,
          actions: [

          ]
        ).init(context),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: networkList!.map((e) {
                      return GestureDetector(
                        onTap: (){
                          setState(() {
                            selectedNetwork = e;
                            coinList = Global.profile.coinMap?[selectedNetwork?.chainNum?.toString()];
                          });
                        },
                        child: Container(
                          child: Row(
                            children: [
                              NetworkIcon(e,width: 20,height: 20),
                              Container(width: 8,height: 1,),
                              Text(e?.name ?? ""),
                            ],
                          ),
                          padding: EdgeInsets.all(8),
                          margin: EdgeInsets.only(left: networkList!.indexOf(e) == 0 ? 15 : 5,right: networkList!.indexOf(e) == networkList!.length - 1 ? 15 : 0),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(color: selectedNetwork == e ? ColorStyle.themeLightColor : ColorStyle.lineColor,)
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Container(height: 10,),
                Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),
                Expanded(child: ListView.builder(
                    itemCount: coinList?.length ?? 0,
                    itemBuilder: (c,i){
                      Coin? coin = coinList?[i];
                      if(coin?.coinType == 1)return Container();
                      return SmartButton(
                        height: 72,
                        onPressed: (){
                          if(selectedNetwork?.chainNum != Global.profile.currentNetwork?.chainNum){
                            showInfoConfirm(context, LanguageLocalizations.of(context).apply_info_sign,callback:(value) async {
                              if(value == true){
                                if(selectedNetwork != null){
                                  Provider.of<UserModel>(context, listen: false).network = selectedNetwork;
                                  showLoading(context);
                                  await getNodeList();
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop(coin);
                                }
                              }
                            },backgroundColor: ColorStyle.white,customWidget: Column(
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
                                      Text(LanguageLocalizations.of(context).switch_network),
                                      Container(height: 10,),
                                    ],
                                  ),
                                ),

                                if(selectedNetwork != null)Container(
                                  margin: EdgeInsets.all(15),
                                  child:Text(sprintf(LanguageLocalizations.of(context).sure_switch_network,[selectedNetwork!.name]),style: TextStyle(),),
                                ),
                                if(selectedNetwork == null)Container(
                                  margin: EdgeInsets.all(15),
                                  child:Text(LanguageLocalizations.of(context).network_not_detected,style: TextStyle(),),
                                ),
                              ],
                            ));
                          }else{
                            Navigator.of(context).pop(coin);
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.only(top: 15,bottom: 15,right: 15),
                          margin: EdgeInsets.only(left: 15),
                          decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: ColorStyle.lineColor,width: 1))
                          ),
                          child: Row(
                            children: [
                              CoinIcon(coin),
                              Container(width: 10,),
                              Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(coin?.coin ?? "",style: TextStyle(fontSize: 16,fontWeight: FontWeight.normal),),
                                      Text(TextUtils.simplifyAddress(coin?.contractAddress ?? ""),style: TextStyle(color: ColorStyle.subTextColor),),
                                    ],
                                  )
                              ),
                              Container(width: 10,),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(simplifyTokenAmount(coin?.balance) ?? "0",style: TextStyle(fontWeight: FontWeight.normal,fontSize: 16),),
                                  Text("\$"+ (coin?.getUSDTTotal() ?? ""),style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    }
                ))
              ],
            ),
          ),
        )
    );

  }



  Future<void> getMainCoin(Network network) async {
    try{
      var coin = await Api(context).coinMain(network.chainNum);
      if(coin != null){
        coin.coinType = 1;
        List<Coin?>? list = Global.profile.coinMap?[network.chainNum.toString()];
        if(list == null){
          list = [];
        }
        bool haveMain = false;
        list.forEach((element) {
          if(element?.coinType == 1){
            haveMain = true;
            coin.balance = element?.balance;
            list![list.indexOf(element)] = coin;
          }
          element?.getBalance(network, Global.profile.currentAccount);
        });
        if(haveMain == false){
          list.add(coin);
        }
        if(Global.profile.coinMap  == null){
          Global.profile.coinMap = {};
        }
        Global.profile.coinMap?[network.chainNum.toString()] = list;
        Global.saveProfile();
      }
    }catch(e){
      // showError(context, e.toString());
    }
  }


  Future<void> getNodeList() async {
    try{
      var result = await Api().chainNodeList(Global.profile.currentNetwork?.chainNum);
      try{
        if(Global.profile.currentNetwork?.currentNode == null){
          Global.profile.currentNetwork?.currentNode = result[0];
          Global.profile.currentNetwork?.rpcUrl = result[0]["rpcUrl"];
          Provider.of<UserModel>(context!, listen: false).network = Global.profile.currentNetwork;
        }
      }catch(e){
        print(e);
      }
    }catch(e){
      print(e);
    }
  }

}
