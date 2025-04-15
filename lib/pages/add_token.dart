import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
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

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/coin.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class AddTokenScreen extends StatefulWidget {


  @override
  State createState() => new _AddTokenScreenState();

}

class _AddTokenScreenState extends State<AddTokenScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  late TextEditingController symbolController;
  late TextEditingController decimalController;

  int currentPage = -1;

  List<String?> userTokens = [];
  List<Coin?>? coinList = [];
  List myCoins = [];

  String? tokenAddress;
  String? symbol;
  String? decimal;
  double? usdtPrice;
  String? searchText;
  String? searchMyText;
  String? img;

  bool loadingCoins = false;

  @override
  void initState() {
    super.initState();
    List<Coin?>? list = Global.profile.coinMap?[Global.profile.currentNetwork?.chainNum.toString()];
    list?.forEach((element) {
      userTokens.add(element?.contractAddress);
    });
    Future.delayed(Duration(milliseconds: 100),(){
      getHotCoins();
      getMyCoins();
    });
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    symbolController.dispose();
    decimalController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).add_token,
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

                Container(height: 20,),

                Row(
                  children: [
                    Expanded(
                        child: GestureDetector(
                          child: Container(
                            color: ColorStyle.pageBackgroundColor,
                            child: Column(
                              children: [
                                Text(LanguageLocalizations.of(context).on_chain_assets,style: TextStyle(color: currentPage == -1 ? ColorHolder.text : ColorStyle.subTextColor)),
                                Container(height: 10,),
                                Container(width: 30,height: 2,color: currentPage == -1 ? ColorHolder.text : ColorStyle.pageBackgroundColor,)
                              ],
                            ),
                          ),
                          onTap: (){
                            setState(() {
                              currentPage = -1;
                            });
                            symbolController.dispose();
                            decimalController.dispose();
                          },
                        )
                    ),
                    Expanded(
                        child: GestureDetector(
                          child: Container(
                            color: ColorStyle.pageBackgroundColor,
                            child: Column(
                              children: [
                                Text(LanguageLocalizations.of(context).hot_token,style: TextStyle(color: currentPage == 0 ? ColorHolder.text : ColorStyle.subTextColor)),
                                Container(height: 10,),
                                Container(width: 30,height: 2,color: currentPage == 0 ? ColorHolder.text : ColorStyle.pageBackgroundColor,)
                              ],
                            ),
                          ),
                          onTap: (){
                            setState(() {
                              currentPage = 0;
                            });
                            symbolController.dispose();
                            decimalController.dispose();
                          },
                        )
                    ),

                    Expanded(
                        child: GestureDetector(
                          child: Container(
                            color: ColorStyle.pageBackgroundColor,
                            child: Column(
                              children: [
                                Text(LanguageLocalizations.of(context).custom_token,style: TextStyle(color: currentPage == 1 ? ColorHolder.text : ColorStyle.subTextColor)),
                                Container(height: 10,),
                                Container(width: 30,height: 2,color: currentPage == 1 ? ColorHolder.text : ColorStyle.pageBackgroundColor,)
                              ],
                            ),
                          ),
                          onTap: (){
                            symbolController = TextEditingController();
                            decimalController = TextEditingController();
                            setState(() {
                              currentPage = 1;
                            });
                          },
                        )
                    ),
                  ],
                ),

                Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),
                if(loadingCoins) Container(
                  padding: EdgeInsets.only(top: 100),
                  width: double.infinity,
                  child: Center(child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                    strokeWidth: 3,
                  ),)
                ),
                if (currentPage == 0 && !loadingCoins) Container(
                  child: SmartTextField(
                    onChanged: (value){
                      setState(() {
                        searchText = value;
                      });
                    },
                    hideLine: true,
                    hintText: LanguageLocalizations.of(context).enter_contract_address_search,
                  ),
                  decoration: BoxDecoration(
                    color: ColorHolder.card,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  margin: EdgeInsets.all(15),
                  padding: EdgeInsets.only(left: 15,right: 15),
                ),

                if (currentPage == -1 && !loadingCoins) Container(
                  child: SmartTextField(
                    onChanged: (value){
                      setState(() {
                        searchMyText = value;
                      });
                    },
                    hideLine: true,
                    hintText: LanguageLocalizations.of(context).enter_contract_address_search,
                  ),
                  decoration: BoxDecoration(
                    color: ColorHolder.card,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  margin: EdgeInsets.all(15),
                  padding: EdgeInsets.only(left: 15,right: 15),
                ),
                if(currentPage == -1 && !loadingCoins) myToken(),

                if(currentPage == 0 && !loadingCoins) hotToken(),

                if(currentPage == 1 && !loadingCoins) customToken(),

              ],
            ),
          ),
        )
    );
  }


  Widget hotToken(){
    return Expanded(
        child: ListView.builder(
          itemBuilder: (context,index){
            Coin? item = coinList![index];
            if(!TextUtils.isEmpty(searchText)){
              if(!jsonEncode(item).toLowerCase().contains(searchText!.toLowerCase())){
                print(jsonEncode(item));
                return Container();
              }
            }
            return SmartButton(
              padding: EdgeInsets.only(left: 15,right: 15),
              height: 60,
              child: Row(
                children: [
                  if(item!.img != null && item.img!.isNotEmpty) ClipRRect(
                    child: CachedNetworkImage(
                      width: 40,
                      height: 40,
                      imageUrl: "${item.img}",
                      placeholder: (context, url) => Icon(Icons.image),
                      errorWidget: (context, url, error) => Icon(Icons.image),
                    ),
                  ),
                  if(item.img == null || item.img!.isEmpty)  Container(
                      child: Text("${item?.coin?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold),),
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: ColorStyle.themeColor,
                          borderRadius: BorderRadius.circular(30)
                      )
                  ),
                  Container(width: 20,),
                  Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("${item.coin}"),
                          Text("${TextUtils.simplifyAddress(item.contractAddress)}",style: Constant.subText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                        ],
                      )
                  ),
                  Container(width: 20,),
                  if(userTokens.contains(item.contractAddress)) GestureDetector(
                    child: Image.asset("images/icon_remove_network.png",color: ColorHolder.red,),
                    onTap: (){
                      List<Coin?>? list = Global.profile.getCoins();
                      if(list != null){
                        Coin? coin;
                        for(var element in list){
                          if(element?.contractAddress == item.contractAddress){
                            coin = element;
                            userTokens.remove(element?.contractAddress);
                          }
                        }
                        setState(() {});
                        list.remove(coin);
                      }
                      Global.saveProfile();
                    },
                  ),
                  if(!userTokens.contains(item.contractAddress)) GestureDetector(
                    child: Image.asset("images/icon_add_network.png",color: ColorHolder.icon),
                    onTap: (){
                      List<Coin?>? list = Global.profile.getCoins();
                      item.addTokenTime = DateTime.now().millisecondsSinceEpoch;
                      if(list != null){
                        list.add(item);
                      }else{
                        list = [];
                        list.add(item);
                      }
                      userTokens.add(item.contractAddress);
                      setState(() {
                        userTokens = userTokens;
                      });
                      Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()] = list;
                      // print(jsonEncode(Global.profile.coinMap));
                      Global.saveProfile();
                    },
                  ),
                ],
              ),
            );
          },
          itemCount: coinList?.length,
        )
    );
  }


  Widget myToken(){
    if(myCoins.length == 0){
      return Container(
        width: double.infinity,
          padding: EdgeInsets.only(top: 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset('images/img_no_data.png',width: 100,height: 100,),
              SizedBox(height: 30,),
              Text(LanguageLocalizations.of(context).no_chain_assets,style: TextStyle(color: ColorStyle.subTextColor),)
            ],
          ),
        );
    }
    return Expanded(
        child: ListView.builder(
          itemBuilder: (context,index){
            var item = myCoins[index];
            if(!TextUtils.isEmpty(searchMyText)){
              if(!jsonEncode(item).toLowerCase().contains(searchMyText!.toLowerCase())){
                print(jsonEncode(item));
                return Container();
              }
            }
            return SmartButton(
              padding: EdgeInsets.only(left: 15,right: 15),
              height: 60,
              child: Row(
                children: [
                  if(item!["img"] != null && item["img"]!.isNotEmpty) ClipRRect(
                    child: CachedNetworkImage(
                      width: 40,
                      height: 40,
                      imageUrl: "${item["img"]}",
                      placeholder: (context, url) => Icon(Icons.image),
                      errorWidget: (context, url, error) => Icon(Icons.image),
                    ),
                  ),
                  if(item["img"] == null || item["img"]!.isEmpty)  Container(
                      child: Text("${item?["coin"]?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold,color: Colors.blue),),
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: ColorStyle.cardBackgroundColor,
                          borderRadius: BorderRadius.circular(30)
                      )
                  ),
                  Container(width: 20,),
                  Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("${item["coin"]}",maxLines: 1,overflow: TextOverflow.ellipsis),
                          Text("${TextUtils.simplifyAddress(item["contractAddress"])}",style: Constant.subText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                          Text("${LanguageLocalizations.of(context).balance2}: ${simplifyTokenAmount(item["amount"].toString())}",style: TextStyle(fontSize: 12),),
                        ],
                      )
                  ),
                  Container(width: 20,),
                  if(userTokens.contains(item["contractAddress"])) GestureDetector(
                    child: Image.asset("images/icon_remove_network.png",color: ColorHolder.red,),
                    onTap: (){
                      List<Coin?>? list = Global.profile.getCoins();
                      if(list != null){
                        Coin? coin;
                        for(var element in list){
                          if(element?.contractAddress == item["contractAddress"]){
                            coin = element;
                            userTokens.remove(element?.contractAddress);
                          }
                        }
                        setState(() {});
                        list.remove(coin);
                      }
                    },
                  ),
                  if(!userTokens.contains(item["contractAddress"])) GestureDetector(
                    child: Image.asset("images/icon_add_network.png",color: ColorHolder.icon),
                    onTap: () async {

                      showLoading(context);

                      Coin coin = Coin();
                      coin.contractAddress = item["contractAddress"];
                      coin.coin = item["coin"];
                      coin.img = item["img"];
                      coin.coinType = item["coinType"];
                      coin.chainNum = Global.profile.currentNetwork!.chainNum;
                      coin.balance = item["amount"].toString();
                      var coinInfo = await Api(context).coinInfoV1(item["contractAddress"],Global.profile.currentNetwork!.chainNum);
                      coin.usdtPrice = coinInfo["usdtPrice"] ?? 0;
                      coin.decimalNum = coinInfo["decimals"] != null ? coinInfo["decimals"] : 18;

                      Color color = Color.fromARGB(
                        255,
                        Random.secure().nextInt(200),
                        Random.secure().nextInt(200),
                        Random.secure().nextInt(200),
                      );

                      coin.color = color.value;
                      List<Coin?>? list = Global.profile.coinMap?[Global.profile.currentNetwork?.chainNum.toString()];

                      coin.addTokenTime = DateTime.now().millisecondsSinceEpoch;
                      if(list != null){
                        list.add(coin);
                      }else{
                        list = [];
                        list.add(coin);
                      }
                      Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()] = list;

                      userTokens.add(coin.contractAddress);
                      setState(() {
                        userTokens = userTokens;
                      });
                      Global.saveProfile();

                      showSuccess(context, LanguageLocalizations.of(context).add_success);

                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            );
          },
          itemCount: myCoins?.length,
        )
    );
  }

  Widget customToken(){
    return Expanded(
        child: Container(
          padding: EdgeInsets.all(Constant.pagePadding),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SmartTextField(
                  title: LanguageLocalizations.of(context).token_address,
                  hintText: LanguageLocalizations.of(context).please_enter_token_address,
                  onChanged: (value){
                    tokenAddress = value;
                    if(TextUtils.isEthereumAddress(tokenAddress)){
                      getCoinInfo();
                    }
                  },
                ),
                Container(height: 20,),
                SmartTextField(
                  controller: symbolController,
                  title: LanguageLocalizations.of(context).token_symbol,
                  hintText: LanguageLocalizations.of(context).please_enter_token_symbol,
                  onChanged: (value){
                    symbol = value;
                  },
                ),
                Container(height: 20,),
                SmartTextField(
                  controller: decimalController,
                  title: LanguageLocalizations.of(context).decimal_places,
                  hintText: "18",
                  textInputType: TextInputType.number,
                  onChanged: (value){
                    decimal = value;
                  },
                ),


                Container(height: 60,),


                Container(
                  width: double.infinity,
                  height: 50,
                  child: MainButton(LanguageLocalizations.of(context).confirm,onTap: () async {

                    if(tokenAddress == null || tokenAddress!.isEmpty){
                      showError(context, LanguageLocalizations.of(context).please_enter_network_name);
                      return;
                    }

                    if(userTokens.contains(tokenAddress)){
                      showError(context, LanguageLocalizations.of(context).token_added);
                      return;
                    }

                    if(symbol == null || symbol!.isEmpty){
                      showError(context, LanguageLocalizations.of(context).please_enter_token_symbol);
                      return;
                    }

                    try{

                      showLoading(context);

                      await Api(context).coinAddV1(tokenAddress, symbol, decimal, Global.profile.currentNetwork!.chainNum);
                      var coinInfo = await Api(context).coinInfoV1(tokenAddress,Global.profile.currentNetwork!.chainNum);

                      Coin coin = Coin();
                      coin.contractAddress = tokenAddress;
                      coin.coin = symbol;
                      coin.usdtPrice = usdtPrice;
                      coin.decimalNum = decimal != null && decimal!.isNotEmpty ? int.parse(decimal!) : 18;
                      coin.img = img;
                      Color color = Color.fromARGB(
                        255,
                        Random.secure().nextInt(200),
                        Random.secure().nextInt(200),
                        Random.secure().nextInt(200),
                      );

                      coin.color = color.value;


                      List<Coin?>? list = Global.profile.coinMap?[Global.profile.currentNetwork?.chainNum.toString()];

                      coin.addTokenTime = DateTime.now().millisecondsSinceEpoch;
                      if(list != null){
                        list.add(coin);
                      }else{
                        list = [];
                        list.add(coin);
                      }
                      Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()] = list;

                      userTokens.add(coin.contractAddress);
                      setState(() {
                        userTokens = userTokens;
                      });
                      Global.saveProfile();

                      showSuccess(context, LanguageLocalizations.of(context).add_success);

                      Navigator.of(context).pop();
                      Navigator.of(context).pop();
                    }catch(e){
                      // showError(context, e.toString());
                      Navigator.of(context).pop();
                    }
                  },borderRadius: BorderRadius.circular(50)),
                ),

                Container(height: 40,),

              ],
            ),
          ),
        )
    );
  }


  Future<void> getHotCoins() async {
    try{
      // showLoading(context);
      var result = await Api(context).coinHotList(Global.profile.currentNetwork?.chainNum);
      if(result != null){
        result.forEach((element) {
          if(element?.coinType != 1){
            coinList?.add(element);
          }
        });
        setState(() {});
      }
      // Navigator.of(context).pop();
    }catch(e){
      // Navigator.of(context).pop();
      // showError(context, e.toString());
    }
  }

  Future<void> getCoinInfo() async {
    try{
      var result = await Api(context).coinInfoV1(tokenAddress,Global.profile.currentNetwork?.chainNum);
      setState(() {
        symbol = result["symbol"];
        usdtPrice = result["usdtPrice"];
        decimal = result["decimals"].toString();
        img = result["img"];
        symbolController.text = result["symbol"];
        decimalController.text = result["decimals"].toString();
      });
    }catch(e){
      // showError(context, e.toString());
    }
  }

  Future<void> getMyCoins() async {
    try{
      setState(() {
        loadingCoins = true;
      });

      var result = await Api(context).coinMyList(Global.profile.currentAccount?.address,Global.profile.currentNetwork?.chainNum);
      myCoins.clear();
      myCoins.addAll(result);
      myCoins.sort((a, b) {
        String nameA = a['coin'] ?? '';
        String nameB = b['coin'] ?? '';
        String firstCharA = nameA.isNotEmpty ? nameA[0].toLowerCase() : '';
        String firstCharB = nameB.isNotEmpty ? nameB[0].toLowerCase() : '';
        bool isAlphaA = firstCharA.contains(RegExp(r'[a-zA-Z]'));
        bool isAlphaB = firstCharB.contains(RegExp(r'[a-zA-Z]'));

        if (!isAlphaA && isAlphaB) {
          return 1; // 如果 A 不是字母，B 是字母，B 排在 A 前面
        } else if (isAlphaA && !isAlphaB) {
          return -1; // 如果 A 是字母，B 不是字母，A 排在 B 前面
        }
        // 都是字母的情况，按字母排序
        return firstCharA.compareTo(firstCharB);
      });
      setState(() {
        myCoins = myCoins;
        loadingCoins = false;
      });
      // Navigator.of(context).pop();
    }catch(e){
      setState(() {
        loadingCoins = false;
      });
      // Navigator.of(context).pop();
      // showError(context, e.toString());
    }
  }




}
