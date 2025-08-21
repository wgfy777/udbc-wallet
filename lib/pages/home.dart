import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';


import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/func.dart';
import '../common/global.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../common/text.dart';
import '../i10n/localization_intl.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class HomeScreen extends StatefulWidget {

  @override
  State createState() => new _HomeScreenState();

}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  var currentLanguage;

  bool isShowBalance = true;
  bool balanceLoading = false;
  String computeType = 'USD';
  bool hideSmallChecked = false;
  bool notAssets = false;
  String? searchCoinText;
  List? assets = [];
  List? recordList = [];
  String? totalToUsdt = "0";

  @override
  void initState() {
    super.initState();
    Global.languages.forEach((e){
      if(e["key"] == Global.profile.locale){
        currentLanguage = e["value"];
      }
    });
    Future.delayed(Duration(milliseconds: 50),(){
      getAssets();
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
      appBar: Appbar(title: "资金账户",showLeading:false).init(context),
        backgroundColor: ColorStyle.cardBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: RefreshIndicator(child: SingleChildScrollView(
            padding: EdgeInsets.all(15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  child: Column(
                    children: [
                      Container(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text("资产估值",style: TextStyle(color: ColorStyle.titleColor),),
                                SizedBox(width: 2,),
                                GestureDetector(
                                  child: Image.asset(isShowBalance ? "images/eye-open.png" : "images/eye-open.png",color: Colors.white,width: 20,height: 20,),
                                  onTap: (){
                                    setState(() {
                                      isShowBalance = !isShowBalance;
                                    });
                                  },
                                ),
                              ],
                            ),
                            if(balanceLoading) SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 1,
                                valueColor: AlwaysStoppedAnimation<Color>(ColorStyle.themeColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8,),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          isShowBalance ? Text(computeType == 'USD' ? TextUtils.formatPrice(double.parse(totalToUsdt!)) : TextUtils.formatPrice(double.parse(totalToUsdt!)),style: TextStyle(fontSize: 28,color: ColorStyle.themeColor,fontWeight: FontWeight.bold),)
                              : Text('***',style: TextStyle(fontSize: 28,color: ColorStyle.themeColor,fontWeight: FontWeight.bold),),
                          SizedBox(width: 4,),
                          Row(
                            children: [
                              Text(computeType,style: TextStyle(fontSize: 13,color: ColorStyle.themeColor),),
                              SizedBox(width: 2,),
                              Image.asset("images/arrow-down.png",width: 16,height: 16,)
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                  onTap: (){
                    // _showBottomSheet(context);
                  },
                ),
                SizedBox(height: 16,),
                Row(
                  children: [
                    SubButton(null,
                        height: 34,
                        borderRadius: BorderRadius.circular(50),
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                        borderColor: ColorStyle.themeColor,
                        backColor: ColorStyle.themeColor,
                        child: Row(
                          children: [
                            Text("充币",style: TextStyle(color: Colors.white),),
                          ],
                        ),
                        onTap: (){
                          Navigator.of(context!).pushNamed("deposit_select_coin");
                        }
                    ),
                    SizedBox(width: 8,),
                    SubButton(null,
                        height: 34,
                        borderRadius: BorderRadius.circular(50),
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                        borderColor: ColorStyle.borderLine,
                        child: Row(
                          children: [
                            Text("闪兑"),
                          ],
                        ),
                        onTap: () async {
                          await Navigator.of(context!).pushNamed("exchange");
                          getAssets();
                        }
                    ),
                    SizedBox(width: 8,),
                    SubButton(null,
                        height: 34,
                        borderRadius: BorderRadius.circular(50),
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                        borderColor: ColorStyle.borderLine,
                        child: Row(
                          children: [
                            Text("提币"),
                          ],
                        ),
                        onTap: () async {
                          await Navigator.of(context!).pushNamed("with_select_coin");
                          getAssets();
                        }
                    ),
                  ],
                ),
                SizedBox(height: 40,),
                Text("资产",style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),),
                SizedBox(height: 32,),
                Container(
                  decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(width: 0.5,color: ColorStyle.line))
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Image.asset("images/search.png",width: 20,height: 20,),
                          SizedBox(width: 8,),
                          Expanded(child: SmartTextField(
                            hintText: "搜索",
                            hideLine: true,
                            // controller: _searchTextEditingController,
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.go,
                            onSubmitted: (value) async {
                              if(value != null && value.isNotEmpty){

                              }
                            },
                            onChanged: (value){
                              print(value);
                              searchCoinText = value;
                              checkShow();
                              setState(() {
                              });
                            },
                          ),)
                        ],
                      ),),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: hideSmallChecked,
                            activeColor: ColorStyle.themeColor,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            onChanged: (bool? value) {
                              setState(() {
                                hideSmallChecked = value ?? false;
                                checkShow();
                              });
                            },
                          ),
                          GestureDetector(
                            onTap: (){
                              hideSmallChecked = !hideSmallChecked;
                              checkShow();
                              setState(() {

                              });
                            },
                            child: Container(
                              color: Colors.transparent,
                              child: Text(
                                "隐藏小额资产",
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ),

                // 無資產
                if(notAssets) Container(
                  height: 260,
                  child: Align(
                    child: Text("未找到相关结果"),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(width: 0.5,color: ColorStyle.line))
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                          height: 34,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text("名称",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),)),
                              Text("持仓",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),)
                            ],
                          )
                      ),

                    ],
                  ),
                ),
                Column(
                    children: assets!.map((el){
                      if(searchCoinText != null && el["symbol"].toLowerCase().indexOf(searchCoinText!.toLowerCase()) == -1){
                        return Container();
                      }
                      return ((hideSmallChecked == true && double.parse(el["totalBalanceToUsdt"]) >= 0.1) || hideSmallChecked == false) ? Container(
                        decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(width: 0.5,color: ColorStyle.line))
                        ),
                        padding: EdgeInsets.only(top: 15,bottom: 15),
                        child: Row(
                          children: [
                            CachedNetworkImage(
                              width: 28,
                              height: 28,
                              imageUrl: el["logo"].toString(),
                              placeholder: (context, url) => Image.asset("images/none.png"),
                              errorWidget: (context, url, error) => Image.asset("images/none.png"),
                            ),
                            SizedBox(width: 12,),
                            Expanded(child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(el["symbol"],style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),),
                                    Text(el["totalBalance"],style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),)
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Tether",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                    Text("\$${TextUtils.formatPrice(double.parse(el["totalBalanceToUsdt"]))}",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                  ],
                                ),
                              ],
                            ))
                          ],
                        ),
                      ) : Container();
                    }).toList()
                ),

                // 近期资金账单
                Container(
                  padding: EdgeInsets.only(top: 32,bottom: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("近期资金账单",style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),),
                      GestureDetector(
                        child: Row(
                          children: [
                            Text("查看更多",style: TextStyle(fontSize: 12),),
                            SizedBox(width: 0,),
                            Icon(Icons.keyboard_arrow_right_rounded,size: 15,)
                          ],
                        ),
                        onTap: (){
                          Navigator.of(context!).pushNamed("assets_record");
                        },
                      )
                    ],
                  ),
                ),

                if(recordList!.length > 0) Column(
                  children: recordList!.map((el){
                    return Container(
                      padding: EdgeInsets.only(top: 15,bottom: 15),
                      decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(width: 0.5,color: ColorStyle.line))
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${el["logLevelMsg"].toString()}",style: TextStyle(fontSize: 14),),
                              Text("${timestampToYMDHM(el["createTime"])}",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),)
                            ],
                          )),
                          Text("${double.parse(el["addOrSubAmount"].toString()) > 0 ? '+' : ''} ${el["addOrSubAmount"]} ${el["symbol"]}",style: TextStyle(color: double.parse(el["addOrSubAmount"].toString()) > 0 ? ColorStyle.green : ColorStyle.red),)
                        ],
                      ),
                    );
                  }).toList(),
                ),
                if(recordList!.length == 0) Center(
                    child: Container(
                      padding: EdgeInsets.all(10),
                      child: Text("暂无账单数据",style: TextStyle(color: ColorStyle.themeColor),),
                    )
                ),
              ],
            ),
          ), onRefresh: () async {
            await getAssets();
          })
        )
    );

  }



  // root提示
  void checkSystem() async {
    // bool jailbroken = await FlutterJailbreakDetection.jailbroken;
    // if(jailbroken){
    //   showConfirmDialog(context, LanguageLocalizations.of(context).security_risks_present,
    //       hideCancel: true,
    //       title: LanguageLocalizations.of(context).roger,
    //       barrierDismissible: false,
    //       callback: (){
    //         SystemNavigator.pop();
    //       }
    //   );
    // }
  }

  Future<void> getAssets() async {
    try{
      setState(() {
        balanceLoading = true;
      });
      var result = await Api().v1AssetList();
      setState(() {
        totalToUsdt = result["totalToUsdt"];
        assets?.clear();
        assets?.addAll(result["list"]);
        balanceLoading = false;
      });
    }catch(e){
      balanceLoading = false;
      setState(() {
      });
    }

    try{
      var result = await Api().v1AssetLogList("",1,10);
      recordList!.clear();
      recordList!.addAll(result["list"]);
      print(recordList.toString());
      setState(() {
      });
    }catch(e){

    }
  }
  checkShow(){
    int isHave = 0;
    if(searchCoinText != null){
      for(int i = 0 ; i < assets!.length ;i++){
        if(assets![i]["symbol"].toLowerCase().indexOf(searchCoinText!.toLowerCase()) != -1){
          isHave++;
        }
      }
      if(isHave == 0){
        notAssets = true;
      }else{
        notAssets = false;
      }
    }
    if(hideSmallChecked == true){
      int isHave2 = 0;
      for(int i = 0 ; i < assets!.length ;i++){
        if(double.parse(assets?[i]["totalBalanceToUsdt"]) >= 0.1){
          isHave2++;
        }
      }
      if(isHave2 == 0){
        notAssets = true;
      }else{
        notAssets = false;
      }
    }
    setState(() {

    });
  }
}
