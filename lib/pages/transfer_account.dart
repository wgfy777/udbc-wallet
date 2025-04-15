import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/style/style_holder.dart';
import '../common/text.dart';
import '../common/widget.dart';
import '../models/coin.dart';
import '../models/network.dart';
import '../models/transfer_record.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class TransferAccountScreen extends StatefulWidget {


  @override
  State createState() => new _TransferAccountScreenState();

}

class _TransferAccountScreenState extends State<TransferAccountScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  Map<String,List<TransferRecord>> maps = {};
  List<TransferRecord?>? transferRecords = [];
  var transferPageNum = 1;
  List<Coin?>? coinList = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(Duration(milliseconds: 300),() async {
      getCoins();
      transferPageNum = 1;
      getTransactionList();
    });
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).bill,
        ).init(context),
        backgroundColor: ColorStyle.white,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: RefreshListView(
                itemCount: maps?.length,
                onInit: (widget) async {
                  widget.setItemData(transferRecords);
                },
                onRefresh: (widget) async {
                  transferPageNum = 1;
                  await getTransactionList();
                },
                onLoadMore: (widget) async {
                  transferPageNum++;
                  await getTransactionList();
                },
                itemBuilder: (context,index){
                  if(maps.length == 0){
                    return Container();
                  }
                  String key = maps.keys.elementAt(index);
                  List<TransferRecord>? list = maps[key];
                  return Container(
                    padding: EdgeInsets.all(15),
                    child: Column(
                      children: [
                        Container(
                          child: Text(key,style: TextStyle(fontSize: 16,letterSpacing: 1.1),),
                          alignment: Alignment.centerLeft,
                          margin: EdgeInsets.only(bottom: 10,top: 10),
                        ),
                        ListView.builder(
                            itemCount: list?.length ?? 0,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemBuilder: (context,index){
                              var item = list?[index];
                              return GestureDetector(
                                onTap: (){
                                  Navigator.of(context).pushNamed("transfer_account_detail",arguments: {"coin":item.coinObj,"transferRecord":item});
                                },
                                child: Container(
                                  width: double.infinity,
                                  color: ColorStyle.pageBackgroundColor,
                                  margin: EdgeInsets.only(bottom: 10,top: 10),
                                  child: Row(

                                    children: [
                                      Stack(
                                        children: [
                                          Container(
                                            child: Image.asset(item?.type == "in" ?  "images/icon_transfer_in.png" : "images/icon_transfer_out.png"),
                                            // padding: EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                                border: Border.all(color: ColorHolder.line,width: Constant.lineHeight),
                                                borderRadius: BorderRadius.circular(50)
                                            ),
                                          ),
                                          // Positioned(
                                          //   right: 0,
                                          //   bottom: 3,
                                          //   child: CoinIcon(item?.coinObj,width: 14,height: 14,coinName: item!.coin.toString()),
                                          // ),
                                        ],
                                      ),
                                      Container(width: 10,),
                                      Expanded(
                                          child: Column(
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                      child: Row(
                                                        children: [
                                                          // Text("${item?.type == "in" ?  LanguageLocalizations.of(context).transfer_in : LanguageLocalizations.of(context).transfer_out} " ,style: TextStyle(fontWeight: FontWeight.normal,fontSize: 16,color: item?.type == "in" ? ColorStyle.upBlue : Colors.red),),
                                                          Text("${TextUtils.simplifyAddress3(item?.fromAddress)}",style: TextStyle(fontSize: 14,color: ColorStyle.black.withOpacity(0.7)),),
                                                          GestureDetector(
                                                            child: Container(
                                                              color: Colors.transparent,
                                                              padding: EdgeInsets.symmetric(vertical: 2,horizontal: 3),
                                                              child: Image.asset('images/icon_copy3.png',color: ColorStyle.black,),
                                                            ),
                                                            onTap: (){
                                                              Clipboard.setData(ClipboardData(text:item!.fromAddress!));
                                                              showSuccessTop(context, LanguageLocalizations.of(context).copy_success,item!.fromAddress!);
                                                            },
                                                          ),
                                                        ],
                                                      )
                                                  ),
                                                  Text("${item?.type == "in" ? "+" : "-"} ${simplifyTokenAmount(item!.amount.toString()) ?? 0} ${item?.coin}",style: TextStyle(color: item.type == "in" ? ColorStyle.green : Colors.red,fontSize: 16),),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Icon(getIcon(item!.status!),color: getStatusColor(item!.status!),size: 14,),
                                                  Container(width: 5,),
                                                  Text("${item?.type == "in" ? LanguageLocalizations.of(context).receive : LanguageLocalizations.of(context).send } · ${timestampToHM(DateTime.parse(item!.time!).millisecondsSinceEpoch)}",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                                  // Expanded(child: Container()),
                                                  // Text("\$${((coin?.usdtPrice ?? 0.0) * item.amount!).toStringAsFixed(2)}",style: TextStyle(color: ColorStyle.subTextColor,fontSize: 14,),),
                                                ],
                                              )
                                            ],
                                          )
                                      )
                                    ],
                                  ),
                                ),
                              );
                            }
                        )
                      ],
                    ),
                  );
                }
            ),
          ),
        )
    );

  }


  Future<void> getTransactionList() async {
    try{
      // showLoading(context);
      setState(() {
        loading = true;
      });
      var result = await Api(context).transactionListV2(chainNum: Global.profile.currentNetwork?.chainNum,address: Global.profile.currentAccount?.address,contractAddress: "0x",type: null,pageNum: transferPageNum);
      result?.forEach((element) {
        coinList?.forEach((coin) {
          if(coin?.coin == element?.coin){
            element?.coinObj = coin;
          }
        });
      });
      setState(() {
        if(transferPageNum == 1){
          maps.clear();
        }
      });
      result?.forEach((element) {
        if(element != null){
          var time = timestampToMD(DateTime.parse(element.time!).millisecondsSinceEpoch);
          var list = maps[time];
          if(list == null){
            list = [];
          }
          list.add(element);
          setState(() {
            maps[time] = list!;
          });
        }
      });
      // Navigator.of(context).pop();
      setState(() {
        loading = false;
      });
    }catch(e){
      setState(() {
        loading = false;
      });
      // Navigator.of(context).pop();
      // showError(context, e.toString());
    }
  }


  Future<void> getMainCoin() async {
    try{
      if(Global.profile.coinMap != null){
        var list = Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()];
        list?.forEach((element) {
          element?.getCacheBalance();
        });
        setState(() {
          coinList = list;
        });
      }
      // print("拿到余额000000000000000000拿到余额000000000000000000拿到余额000000000000000000拿到余额000000000000000000拿到余额000000000000000000拿到余额000000000000000000");
      // print(coinList![0]!.balance!.toString());

      // 先判断是否有主币，否则再调用接口
      var coin = await Api(context).coinMain(Global.profile.currentNetwork?.chainNum);
      if(coin != null){
        coin.coinType = 1;
        List<Coin?>? list = Global.profile.getCoins();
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
        });
        if(haveMain == false){
          list.add(coin);
        }
        if(Global.profile.coinMap  == null){
          Global.profile.coinMap = {};
        }
        Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()] = list;
        // await getHotCoins();
        Global.saveProfile();
        setState(() {
          coinList = list;
        });
      }
    }catch(e){
      // showError(context, e.toString());
    }
  }



  Future<void> getCoins() async {
    if(Global.profile.coinMap != null){
      var list = Global.profile.coinMap?[Global.profile.currentNetwork?.chainNum.toString()];
      if(list != null){
        setState(() {
          coinList = list;
        });
      }
    }
    await getMainCoin();
  }


  IconData getIcon(int status){
    var colors = [Icons.cached,Icons.done,Icons.clear,Icons.clear,];
    return colors[status];
  }


  Color getStatusColor(int status){
    var colors = [ColorStyle.hintTextColor,ColorStyle.green,ColorStyle.red,ColorStyle.red];
    return colors[status];
  }
}
