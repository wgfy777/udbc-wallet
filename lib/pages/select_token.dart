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
import '../models/coin.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SelectTokenScreen extends StatefulWidget {

  @override
  State createState() => new _SelectTokenScreenState();

}

class _SelectTokenScreenState extends State<SelectTokenScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  List<Coin?>? coinList = Global.profile.coinMap?[Global.profile.currentNetwork?.chainNum.toString()];

  String? searchText;

  @override
  void initState() {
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
        appBar: Appbar(
          title: LanguageLocalizations.of(context).select_token,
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
                  child: SmartTextField(
                    onChanged: (value){
                      setState(() {
                        searchText = value;
                      });
                    },
                    hideLine: true,
                    hintText: LanguageLocalizations.of(context).enter_contract_token_name,
                  ),
                  decoration: BoxDecoration(
                    color: ColorHolder.card,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  margin: EdgeInsets.all(15),
                  padding: EdgeInsets.only(left: 15,right: 15),
                ),
                tokenList(),


              ],
            ),
          ),
        )
    );

  }


  Widget tokenList(){
    return Expanded(
        child: ListView.builder(
          itemBuilder: (context,index){
            Coin? item = coinList![index];
            if(searchText != null){
              if(!jsonEncode(item).toLowerCase().contains(searchText!.toLowerCase())){
                return Container();
              }
            }
            return Column(
              children: [
                SmartButton(
                  height: 60,
                  padding: EdgeInsets.only(left: 15,right: 15),
                  onPressed: (){
                    Navigator.of(context).pop(item);
                  },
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
                          child: Text("${item?.coin?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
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
                              Text("${item?.coin}",style: TextStyle(fontSize: 16),),
                              // Text("${item?.contractAddress}",style: Constant.subText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                            ],
                          )
                      ),
                      Container(width: 20,),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("${simplifyTokenAmount(item?.balance)}",style: TextStyle(fontSize: 15),),
                          Text("\$${item?.getUSDTTotal()}",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                        ],
                      )
                    ],
                  ),
                ),
                Container(height: 1,color: ColorHolder.line,)
              ],
            );
          },
          itemCount: coinList?.length,
        )
    );
  }



}
