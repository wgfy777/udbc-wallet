import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/nft.dart';
import 'package:FlutterProject/models/token.dart';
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
import '../models/coin.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class AddNftScreen extends StatefulWidget {


  @override
  State createState() => new _AddNftScreenState();

}

class _AddNftScreenState extends State<AddNftScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  TextEditingController symbolController = TextEditingController();
  TextEditingController decimalController = TextEditingController();

  int currentPage = 0;

  List<String?> userNftList = [];
  List<Nft?>? nftList = [];

  String? nftAddress;
  String? symbol;
  String? decimal;
  String? searchText;

  @override
  void initState() {
    super.initState();
    List<Nft?>? list = Global.profile.nftMap?[Global.profile.currentNetwork?.chainNum.toString()];
    list?.forEach((element) {
      userNftList.add(element?.contractAddress);
    });
    Future.delayed(Duration(milliseconds: 100),(){
      getHotCoins();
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
          title: LanguageLocalizations.of(context).add_nft,
        ).init(context),
        backgroundColor: ColorStyle.white,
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
                            color: ColorStyle.white,
                            child: Column(
                              children: [
                                Text(LanguageLocalizations.of(context).hot_nft),
                                Container(height: 10,),
                                Container(width: 30,height: 2,color: currentPage == 0 ? ColorStyle.subTextColor : ColorStyle.white,)
                              ],
                            ),
                          ),
                          onTap: (){
                            setState(() {
                              currentPage = 0;
                            });
                          },
                        )
                    ),

                    Expanded(
                        child: GestureDetector(
                          child: Container(
                            child: Column(
                              children: [
                                Text(LanguageLocalizations.of(context).custom_nft),
                                Container(height: 10,),
                                Container(width: 30,height: 2,color: currentPage == 1 ? ColorStyle.subTextColor : ColorStyle.white,)
                              ],
                            ),
                          ),
                          onTap: (){
                            setState(() {
                              currentPage = 1;
                            });
                          },
                        )
                    ),
                  ],
                ),

                Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),

                if(currentPage == 0 ) Container(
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
                    color: ColorStyle.editBackgroundColor,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  margin: EdgeInsets.all(15),
                  padding: EdgeInsets.only(left: 15,right: 15),
                ),
                if(currentPage == 0 ) hotNFT(),

                if(currentPage == 1 ) customNFT(),

              ],
            ),
          ),
        )
    );

  }


  Widget hotNFT(){
    return Expanded(
        child: ListView.builder(
          itemBuilder: (context,index){
            Nft? item = nftList![index];
            if(searchText != null){
              if(!jsonEncode(item).toLowerCase().contains(searchText!.toLowerCase())){
                return Container();
              }
            }
            return Container(
              color: ColorStyle.white,
              height: 60,
              padding: EdgeInsets.only(left: 15,right: 15),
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
                      child: Text("${item?.coin?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 14,color: ColorStyle.white,fontWeight: FontWeight.bold),),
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
                          Text("${item?.coin}",style: TextStyle(color: ColorStyle.mainTextColor),),
                          Text("${TextUtils.simplifyAddress(item?.contractAddress)}",style: Constant.subText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                        ],
                      )
                  ),
                  Container(width: 20,),
                  if(userNftList.contains(item.contractAddress)) GestureDetector(
                    child: Image.asset("images/icon_remove_network.png"),
                    onTap: (){
                      List<Coin?>? list = Global.profile.getCoins();
                      if(list != null){
                        Coin? coin;
                        for(var element in list){
                          if(element?.contractAddress == item.contractAddress){
                            coin = element;
                            userNftList.remove(element?.contractAddress);
                          }
                        }
                        setState(() {});
                        list.remove(coin);
                      }
                      Global.saveProfile();
                    },
                  ),
                  if(!userNftList.contains(item.contractAddress)) GestureDetector(
                    child: Image.asset("images/icon_add_network.png"),
                    onTap: (){
                      List<Nft?>? list = Global.profile.getNftList();
                      if(list != null){
                        list.add(item);
                      }else{
                        list = [];
                        list.add(item);
                      }
                      userNftList.add(item.contractAddress);
                      setState(() {
                        userNftList = userNftList;
                      });
                      Global.profile.nftMap?[Global.profile.currentNetwork!.chainNum!.toString()] = list;
                      // print(jsonEncode(Global.profile.coinMap));
                      Global.saveProfile();
                    },
                  ),
                ],
              ),
            );
          },
          itemCount: nftList?.length,
        )
    );
  }

  Widget customNFT(){
    return Expanded(
        child: Container(
          padding: EdgeInsets.all(Constant.pagePadding),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  child: SmartTextField(
                    hideLine: true,
                    hintText: LanguageLocalizations.of(context).enter_nft_address,
                    maxLines: 5,
                    onChanged: (value){
                      nftAddress = value;
                    },
                  ),
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: ColorStyle.editBackgroundColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),


                Container(height: 60,),
                Container(
                  width: double.infinity,
                  height: 50,
                  child: CupertinoButton(
                      color: ColorStyle.submitButtonColor,
                      minSize: double.infinity,
                      disabledColor: ColorStyle.lineColor,
                      borderRadius: BorderRadius.circular(50),
                      child: Text(LanguageLocalizations.of(context).confirm,style: TextStyle(color:  ColorStyle.white),),
                      onPressed: () async {
                        if(nftAddress == null || nftAddress!.isEmpty){
                          showError(context, LanguageLocalizations.of(context).enter_nft_address);
                          return;
                        }

                        try{

                          showLoading(context);

                          await Api(context).coinNftAdd(Global.profile.currentNetwork!.chainNum,nftAddress);

                          Nft nft = Nft();
                          nft.contractAddress = nftAddress;

                          Color color = Color.fromARGB(
                            255,
                            Random.secure().nextInt(200),
                            Random.secure().nextInt(200),
                            Random.secure().nextInt(200),
                          );

                          nft.color = color.value;

                          List<Nft?>? list = Global.profile.nftMap?[Global.profile.currentNetwork?.chainNum.toString()];
                          if(list != null){
                            list.add(nft);
                          }else{
                            list = [];
                            list.add(nft);
                          }
                          Global.profile.nftMap?[Global.profile.currentNetwork!.chainNum!.toString()] = list;

                          userNftList.add(nft.contractAddress);
                          setState(() {
                            userNftList = userNftList;
                          });
                          Global.saveProfile();

                          showSuccess(context, LanguageLocalizations.of(context).add_success);

                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                        }catch(e){
                          // showError(context, e.toString());
                          Navigator.of(context).pop();
                        }


                      }
                  ),
                ),


              ],
            ),
          ),
        )
    );
  }


  Future<void> getHotCoins() async {
    try{
      showLoading(context);
      var result = await Api(context).coinHotNftList(Global.profile.currentNetwork?.chainNum);
      nftList = result;
      setState(() {});
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      // showError(context, e.toString());
    }
  }


}
