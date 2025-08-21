import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';


import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../app.dart';
import '../common/func.dart';
import '../common/global.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../i10n/localization_intl.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class DepositRecordDetailsScreen extends StatefulWidget {
  DepositRecordDetailsScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _DepositRecordDetailsScreenState();

}

class _DepositRecordDetailsScreenState extends State<DepositRecordDetailsScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  var transEl;

  @override
  void initState() {
    transEl = widget.arguments?["transEl"];
    print(transEl.toString());
    super.initState();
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
          elevation: 1,
          title: "充币详情",
          showLeading: true,
        ).init(context),
        backgroundColor: ColorStyle.cardBackgroundColor,
        body: GestureDetector(
            onTap: () {
              FocusScope.of(context).requestFocus(_blankNode);
            },
            behavior: HitTestBehavior.translucent,
            child: SafeArea(child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.only(left: 15,right: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 20,),
                      Text("数量",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                      Text("${transEl["amount"]} ${transEl["symbol"]}",style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),),
                      SizedBox(height: 10,),
                      if(transEl["status"] == 1) Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline_rounded,color: ColorStyle.green,size: 15,),
                          SizedBox(width: 2,),
                          Text("已完成",style: TextStyle(fontSize: 13),)
                        ],
                      ),
                      if(transEl["status"] != 1) Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.access_time_rounded,color: ColorStyle.yellow,size: 15,),
                          SizedBox(width: 2,),
                          Text("进行中",style: TextStyle(fontSize: 13),)
                        ],
                      ),
                      SizedBox(height: 8,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text("网络",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                          ),
                          SizedBox(width: 10,),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text("${transEl["symbolType"]}",style: TextStyle(fontSize: 14),),
                              ],
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 8,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text("类型",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                          ),
                          SizedBox(width: 10,),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text("链上充值",style: TextStyle(fontSize: 14),),
                              ],
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 8,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text("状态",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                          ),
                          SizedBox(width: 10,),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if(transEl["status"] != 1) Text("进行中",style: TextStyle(fontSize: 14),),
                                if(transEl["status"] == 1) Text("已完成",style: TextStyle(fontSize: 14),),
                              ],
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 8,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 100,
                            child: Text("充值地址",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                          ),
                          SizedBox(width: 20,),
                          Expanded(
                            child: InkWell(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: Text(transEl["receivingAddress"] ?? '--',style: TextStyle(fontSize: 14,),softWrap: true,),),
                                  SizedBox(width: 4,),
                                  Container(
                                    margin: EdgeInsets.only(top: 2,right: 2),
                                    child: Image.asset("images/copy.png",width: 16,height: 16,),
                                  )
                                ],
                              ),
                              onTap: (){
                                copyText(context,transEl["receivingAddress"]);
                              },
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 8,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 100,
                            child: Text("交易Hash",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                          ),
                          SizedBox(width: 20,),
                          Expanded(
                            child: InkWell(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: Text(transEl["transactionId"] ?? "--",style: TextStyle(fontSize: 14,),softWrap: true,),),
                                  SizedBox(width: 4,),
                                  Container(
                                    margin: EdgeInsets.only(top: 2,right: 2),
                                    child: Image.asset("images/copy.png",width: 16,height: 16,),
                                  )
                                ],
                              ),
                              onTap: (){
                                copyText(context,transEl["transactionId"]);
                              },
                            )
                          )
                        ],
                      ),
                      SizedBox(height: 8,),
                      SizedBox(height: 8,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text("时间",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                          ),
                          SizedBox(width: 10,),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(timestampToYMDHM(transEl["createTime"]),style: TextStyle(fontSize: 14),),
                              ],
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                )
            ),)
        )
    );

  }



}
