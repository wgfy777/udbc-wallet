import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';


import 'package:cached_network_image/cached_network_image.dart';
import 'package:ezwalletflutter/common/func.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../app.dart';
import '../common/api.dart';
import '../common/global.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../i10n/localization_intl.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class DepositSelectCoinScreen extends StatefulWidget {

  @override
  State createState() => new _DepositSelectCoinScreenState();

}

class _DepositSelectCoinScreenState extends State<DepositSelectCoinScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List coins = [];
  bool coinsLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getCoins();
    });
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
//    FocusScope.of(context).requestFocus(FocusNode());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {

  }

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: "选择币种",
          showLeading: true,
        ).init(context),
        backgroundColor: ColorStyle.white,
        body: GestureDetector(
            onTap: () {
              FocusScope.of(context).requestFocus(_blankNode);
            },
            behavior: HitTestBehavior.translucent,
            child: SafeArea(child: SingleChildScrollView(
                child: Container(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if(!coinsLoading) Container(
                        padding: EdgeInsets.only(left: 15,right: 15),
                        child: Text("全部币种",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                      ),
                      SizedBox(height: 2,),
                      Column(
                          children: coins.map((el){
                            return InkWell(
                              child: Container(
                                padding: EdgeInsets.only(left: 15,right: 15),
                                height: 60,
                                child: Row(
                                  children: [
                                    CachedNetworkImage(
                                      width: 24,
                                      height: 24,
                                      imageUrl: el["logo"].toString(),
                                      placeholder: (context, url) => Image.asset("images/none.png"),
                                      errorWidget: (context, url, error) => Image.asset("images/none.png"),
                                    ),
                                    SizedBox(width: 8,),
                                    Text(el["symbol"],style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold),),
                                    SizedBox(width: 5,),
                                    if(el["name"] != null) Text(el["name"],style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                  ],
                                ),
                              ),
                              onTap: () {
                                if(el["chains"] == null || el["chains"].length == 0){
                                  showInfo(context, "该币种暂无充值地址");
                                  return;
                                }
                                Navigator.of(context!).pop();
                                Navigator.of(context).pushNamed("deposit",arguments: {"coinEl":el});
                              },
                            );
                          }).toList()
                      ),
                      if(coinsLoading) Align(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 1,
                            valueColor: AlwaysStoppedAnimation<Color>(ColorStyle.themeColor),
                          ),
                        ),
                      ),
                    ],
                  ),

                )
            ),)
        )
    );

  }


  Future<void> getCoins() async {
    setState(() {
      coinsLoading = true;
    });
    try{
      var result = await Api().v1AssetChargeInfo();
      setState(() {
        coins?.clear();
        coins?.addAll(result["list"]);
        coinsLoading = false;
      });
    }catch(e){
      setState(() {
        coinsLoading = false;
      });
      print(e);
    }
  }


}
