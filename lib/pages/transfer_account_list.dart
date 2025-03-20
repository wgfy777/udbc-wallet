import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:decimal/decimal.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../models/coin.dart';
import '../models/network.dart';
import '../models/transfer_record.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class TransferAccountListScreen extends StatefulWidget {


  TransferAccountListScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;


  @override
  State createState() => new _TransferAccountDetailScreenState();

}

class _TransferAccountDetailScreenState extends State<TransferAccountListScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  Map<String,List<TransferRecord>> maps = {};

  int currentPage = 0;
  int pageNum = 1;

  Coin? coin;

  @override
  void initState() {
    super.initState();
    coin = widget.arguments?["coin"];
    getBalance();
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
          titleWidget: Container(
            child: Row (
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CoinIcon(coin,width: 20,height: 20),
                Container(width: 10,),
                Row(
                  children: [
                    Text("${coin?.coin}",style: TextStyle(fontSize: 18),),
                    Container(width: 5,),
                    Text("${Global.profile.currentNetwork?.name}",style: TextStyle(fontSize: 14,color: ColorHolder.subText),),
                  ],
                )
              ],
            ),
          ),
          actions: [
            IconButton(icon: Icon(Icons.arrow_back, color:  ColorStyle.transparent,), onPressed: () {  },)
          ]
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
                  width: double.infinity,
                  padding: EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(Decimal.parse(double.parse("${simplifyTokenAmount(coin?.balance)}").toStringAsFixed(8)).toString() + " ${coin?.coin}",style: TextStyle(fontSize: 22,fontWeight: FontWeight.w600),),
                          Text(" ≈\$${coin?.getUSDTTotal()}",style: TextStyle(fontSize: 14,color: ColorHolder.subText),),
                        ],
                      ),
                      if(!TextUtils.isEmpty(coin?.contractAddress)) Container(height: 10,),
                      if(!TextUtils.isEmpty(coin?.contractAddress)) Row(
                        children: [
                          // Text("${TextUtils.simplifyAddress(coin?.contractAddress)}",style: Constant.subText,),
                          Text("${coin?.contractAddress}",style: Constant.subText,),
                          Container(width: 5,),
                          GestureDetector(
                            child: Image.asset("images/icon_copy.png",color: ColorHolder.subText,),
                            onTap: (){
                              Clipboard.setData(ClipboardData(text:coin!.contractAddress!));
                              showSuccessTop(context, LanguageLocalizations.of(context).copy_success,coin!.contractAddress!);
                            },
                          )
                        ],
                      ),
                    ],
                  ),
                ),


                Container(height: Constant.lineHeight,color: ColorStyle.lineColor,),

                Container(
                  margin: EdgeInsets.only(left: 15,right: 15),
                  child: Row(
                    children: [
                      GestureDetector(
                        child: Container(
                          height: 60,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(LanguageLocalizations.of(context).all,style: TextStyle(color: currentPage == 0 ? ColorHolder.text : ColorStyle.subTextColor,fontSize: 16)),
                              Container(height: 10,),
                              Container(width: 30,height: 2,color: currentPage == 0 ? ColorHolder.text : ColorStyle.pageBackgroundColor,)
                            ],
                          ),
                        ),
                        onTap: (){
                          setState(() {
                            currentPage = 0;
                          });
                          pageNum = 1;
                          maps.clear();
                          getTransactionList();
                        },
                      ),
                      Container(width: 20,),
                      GestureDetector(
                        child: Container(
                          height: 60,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(LanguageLocalizations.of(context).transfer_in,style: TextStyle(color: currentPage == 1 ? ColorHolder.text : ColorStyle.subTextColor,fontSize: 16)),
                              Container(height: 10,),
                              Container(width: 30,height: 2,color: currentPage == 1 ? ColorHolder.text : ColorStyle.pageBackgroundColor,)
                            ],
                          ),
                        ),
                        onTap: (){
                          setState(() {
                            currentPage = 1;
                          });
                          pageNum = 1;
                          maps.clear();
                          getTransactionList();
                        },
                      ),
                      Container(width: 20,),
                      GestureDetector(
                        child: Container(
                          height: 60,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(LanguageLocalizations.of(context).transfer_out,style: TextStyle(color: currentPage == 2 ? ColorHolder.text : ColorStyle.subTextColor,fontSize: 16)),
                              Container(height: 10,),
                              Container(width: 30,height: 2,color: currentPage == 2 ? ColorHolder.text : ColorStyle.pageBackgroundColor,)
                            ],
                          ),
                        ),
                        onTap: (){
                          setState(() {
                            currentPage = 2;
                          });
                          pageNum = 1;
                          maps.clear();
                          getTransactionList();
                        },
                      ),
                    ],
                  ),
                ),

                Expanded(
                    child: RefreshListView(
                        itemCount: maps.length,
                        onInit: (widget) async {
                          pageNum = 1;
                          await getTransactionList();
                          widget.setItemData(null);
                        },
                        onRefresh: (widget) async {
                          pageNum = 1;
                          await getTransactionList();
                        },
                        onLoadMore:  (widget) async {
                          pageNum++;
                          await getTransactionList();
                        },
                        itemBuilder: (context,index){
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
                                          Navigator.of(context).pushNamed("transfer_account_detail",arguments: {"coin":coin,"transferRecord":item});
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
                                                    child: Image.asset(item?.type == "in" ?  "images/icon_transfer_in.png" : "images/icon_transfer_out.png",color: ColorHolder.icon,),
                                                    padding: EdgeInsets.all(6),
                                                    decoration: BoxDecoration(
                                                        border: Border.all(color: ColorHolder.line,width: Constant.lineHeight),
                                                        borderRadius: BorderRadius.circular(50)
                                                    ),
                                                  ),
                                                  Positioned(
                                                    right: 0,
                                                    bottom: 0,
                                                    child: CoinIcon(coin,width: 14,height: 14),
                                                  ),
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
                                                                Text("${TextUtils.simplifyAddress(item?.fromAddress,decimal : 8)}",style: TextStyle(fontSize: 14,color: ColorStyle.black.withOpacity(0.7)),),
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
                                                          Text("${item?.type == "in" ? "+" : "-"} ${simplifyTokenAmount(item!.amount.toString())?? 0} ${coin?.coin}",style: TextStyle(fontWeight: FontWeight.normal,color: item.type == "in" ? ColorStyle.upBlue : Colors.red,fontSize: 16),),
                                                        ],
                                                      ),
                                                      Row(
                                                        children: [
                                                          Icon(getIcon(item!.status!),color: getStatusColor(item!.status!),size: 14,),
                                                          Container(width: 5,),
                                                          Text("${item?.type == "in" ? LanguageLocalizations.of(context).receive : LanguageLocalizations.of(context).send } · ${timestampToHM(DateTime.parse(item!.time!).millisecondsSinceEpoch)}",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                                          // Expanded(child: Container()),
                                                          // Text("\$${((coin?.usdtPrice ?? 0.0) * item.amount!).toStringAsFixed(2)}",style: TextStyle(color: ColorStyle.subTextColor,fontSize: 16,),),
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
                    )
                )


              ],
            ),
          ),
        )
    );

  }



  Color getStatusColor(int status){
    var colors = [ColorStyle.hintTextColor,ColorHolder.cyan,ColorHolder.red,ColorHolder.red];
    return colors[status];
  }

  IconData getIcon(int status){
    var colors = [Icons.cached,Icons.done,Icons.clear,Icons.clear,];
    return colors[status];
  }

  Future<void> getTransactionList() async {
    try{
      String? type;
      if(currentPage == 1){
        type = "in";
      }
      if(currentPage == 2){
        type = "out";
      }
      var result = await Api(context).transactionListV2(chainNum: Global.profile.currentNetwork?.chainNum,address: Global.profile.currentAccount?.getAddress(),contractAddress: coin?.contractAddress,type: type,pageNum: pageNum);
      if(pageNum == 1){
        maps.clear();
      }
      result?.forEach((element) {
        if(element != null){
          var time = timestampToMD(DateTime.parse(element.time!).millisecondsSinceEpoch);
          var list = maps[time];
          if(list == null){
            list = [];
          }
          list.add(element);
          maps[time] = list;
        }
      });
      setState(() {});
    }catch(e){
      // showError(context, e.toString());
    }
  }


  void getBalance() async {
    await coin?.getBalance(Global.profile.currentNetwork, Global.profile.currentAccount);
    setState(() {

    });
  }


}
