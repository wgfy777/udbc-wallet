import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';


import 'package:cached_network_image/cached_network_image.dart';
import 'package:ezwalletflutter/pages/scan.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';

import '../app.dart';
import '../common/api.dart';
import '../common/func.dart';
import '../common/global.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/widget.dart';
import '../i10n/localization_intl.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_button.dart';
import '../widgets/smart_text_field.dart';


class WithCoinScreen extends StatefulWidget {

  WithCoinScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _WithCoinScreenState();

}

class _WithCoinScreenState extends State<WithCoinScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  var coinEl;
  var networkEl;
  String? withAmount;
  String? withAddress;
  double? feeAmount;

  final TextEditingController controller = TextEditingController();
  final TextEditingController controller_2 = TextEditingController();

  @override
  void initState() {
    super.initState();
    coinEl = widget.arguments!["coinEl"];
    networkEl = coinEl["chains"][0];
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
            titleWidget: Container(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CachedNetworkImage(
                    width: 24,
                    height: 24,
                    imageUrl: coinEl["logo"].toString(),
                    placeholder: (context, url) => Image.asset("images/none.png"),
                    errorWidget: (context, url, error) => Image.asset("images/none.png"),
                  ),
                  SizedBox(width: 5,),
                  Text("链上提币",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16),)
                ],
              ),
            ),
            showLeading: true,
            actions: [
              TextButton(onPressed: (){
                Navigator.of(context).pushNamed("with_record",arguments: {"coinEl":coinEl});
              }, child: Image.asset("images/record.png",width: 24,height: 24,))
            ]
        ).init(context),
        backgroundColor: ColorStyle.cardBackgroundColor,
        body: GestureDetector(
            onTap: () {
              FocusScope.of(context).requestFocus(_blankNode);
            },
            behavior: HitTestBehavior.translucent,
            child: Container(
              padding: EdgeInsets.only(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: SingleChildScrollView(
                    child: Container(
                      padding: EdgeInsets.only(left: 15,right: 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 40,),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("地址",style: TextStyle(fontSize: 14,color: ColorStyle.themeColor),),
                              GestureDetector(
                                child: Container(
                                  color: Colors.transparent,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CachedNetworkImage(
                                        width: 16,
                                        height: 16,
                                        imageUrl: networkEl["chainLogo"].toString(),
                                        placeholder: (context, url) => Image.asset("images/none.png"),
                                        errorWidget: (context, url, error) => Image.asset("images/none.png"),
                                      ),
                                      SizedBox(width: 4,),
                                      Text("${networkEl["chainName"]} (${networkEl["symbolType"]})",style: TextStyle(fontSize: 13,fontWeight: FontWeight.bold),),
                                      SizedBox(width: 4,),
                                      Image.asset("images/arrow-down.png",width: 16,height: 16,)
                                    ],
                                  ),
                                ),
                                onTap: () async {

                                 showSelectItem(context, "选择网络",items: coinEl["chains"],callback: (value){
                                   Navigator.of(context).pop();
                                   setState(() {

                                   });
                                 });
                                },
                              ),

                            ],
                          ),
                          SizedBox(height: 6,),
                          Container(
                            padding: EdgeInsets.only(left: 0,right: 15),
                            decoration: BoxDecoration(
                                color: ColorStyle.cardBackground,
                                borderRadius: BorderRadius.circular(8)
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: controller,
                                    decoration: InputDecoration(
                                      hintText: "扫描或输入地址",
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    ),
                                    style: TextStyle(fontSize: 14),
                                    onChanged: (val){
                                      setState(() {
                                        withAddress = val;
                                      });
                                    },
                                  ),
                                ),
                                SizedBox(width: 10),
                                GestureDetector(
                                  child: Container(
                                    color: Colors.transparent,
                                    width: 24,
                                    height: 24,
                                    child: Image.asset('images/scan.png',width: 24,height: 24,),
                                  ),
                                  onTap: () async {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                        builder: (context) => ScanCode(onScanCompleted: (value) {
                                          withAddress = value;
                                          controller.text = value;
                                        })));
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 30,),
                          Text("提币金额",style: TextStyle(fontSize: 14,color: ColorStyle.themeColor),),
                          Container(
                            decoration: BoxDecoration(
                                color: Color(0xffF7F7F7),
                                borderRadius: BorderRadius.circular(8)
                            ),
                            padding: EdgeInsets.only(left: 0,right: 12,top: 0,bottom: 0),
                            margin: EdgeInsets.only(top: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Container(
                                    child: TextField(
                                      controller: controller_2,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                                      ],
                                      decoration: InputDecoration(
                                        hintText: "最小提币额：${networkEl["amountMin"]}",
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                      ),
                                      style: TextStyle(fontSize: 14),
                                      onChanged: (val){
                                        withAmount = val;
                                        checkFee();
                                        setState(() {
                                        });
                                      },
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    SizedBox(width: 7,),
                                    Text(coinEl["symbol"],style: TextStyle(fontSize: 14),),
                                    SizedBox(width: 7,),
                                    GestureDetector(
                                      child: Container(
                                        padding: EdgeInsets.only(top: 4,bottom: 4,left: 10,right: 10),
                                        decoration: BoxDecoration(
                                            color: ColorStyle.white,
                                            borderRadius: BorderRadius.circular(100)
                                        ),
                                        child: Text("全部",style: TextStyle(color: ColorStyle.themeColor,fontSize: 12)),
                                      ),
                                      onTap: (){
                                        setState(() {
                                          controller_2.text = coinEl["balanceNormal"];
                                          withAmount = coinEl["balanceNormal"];
                                          checkFee();
                                        });
                                      },
                                    ),
                                  ],
                                )
                              ],

                            ),
                          ),
                          SizedBox(height: 6,),
                          Row(
                            children: [
                              Text("可用: ",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                              Text("${coinEl["balanceNormal"]} ${coinEl["symbol"]}",style: TextStyle(fontSize: 14,color: ColorStyle.themeColor),)
                            ],
                          )
                        ],
                      ),
                    ),
                  )),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(width: 1,color: ColorStyle.line))
                    ),
                    padding: EdgeInsets.only(left: 15,right: 15,top: 13,bottom: 20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("网络费用",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                            (feeAmount == null || feeAmount! < 0) ? Text("-- ${coinEl["symbol"]}",style: TextStyle(fontSize: 14,color: ColorStyle.themeColor),) :
                            Text("${feeAmount.toString()} ${coinEl["symbol"]}",style: TextStyle(fontSize: 14,color: ColorStyle.themeColor),),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("到账数量",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                            (feeAmount == null || feeAmount! < 0) ? Text("-- ${coinEl["symbol"]}",style: TextStyle(fontSize: 20,color: ColorStyle.themeColor,fontWeight: FontWeight.bold),) :
                            Text("${double.parse(withAmount!) - feeAmount! > 0 ? (double.parse(withAmount!) - feeAmount!).toStringAsFixed(2) : '--'} ${coinEl["symbol"]}",style: TextStyle(fontSize: 20,color: ColorStyle.themeColor,fontWeight: FontWeight.bold),),
                          ],
                        ),
                        SizedBox(height: 16,),
                        MainButton("提交",borderRadius: BorderRadius.circular(50),height: 40,onTap: (withAddress != null && withAddress!.isNotEmpty && withAmount != null && withAmount!.isNotEmpty) ? () async {
                          try{
                            showLoading(context);
                            var result = await Api(context).v1AssetWithdraw(coinEl["symbol"],networkEl["symbolType"],withAmount, withAddress);
                            Navigator.of(context).pop();
                            showSuccessTop(context, "提示", "已提交，请等待确认");
                            controller.text = "";
                            controller_2.text = "";
                            withAddress = null;
                            withAmount = null;
                            checkFee();
                            setState(() {

                            });
                          }catch(e){
                            Navigator.of(context!).pop();
                          }
                        } : null),
                      ],
                    ),
                  )
                ]
              ),
            )
        )
    );

  }

  void checkFee(){
    if(withAmount!.isNotEmpty){
      double withNum = double.parse(withAmount!);
      if(withNum > 0){
        double fee = withNum * double.parse(networkEl["feeRate"]);
        if(fee < double.parse(networkEl["feeMin"])){
          feeAmount = double.parse(networkEl["feeMin"]);
        }else{
          feeAmount = fee;
        }
      }else{
        feeAmount = null;
      }
    }else{
      feeAmount = null;
    }
    setState(() {

    });

  }


  Future<void> showSelectItem(context, String? title, {ValueChanged<String>? callback,List? items}) async {
    bool? clear = false;
    showModalBottomSheet(
        backgroundColor: ColorStyle.transparent,
        isScrollControlled: true,
        isDismissible: true,
        builder: (BuildContext context) {
          return StatefulBuilder(builder: (context,state){
            return AnimatedPadding(
              padding: MediaQuery.of(context).viewInsets,
              duration: const Duration(milliseconds: 80),
              child: ClipRRect(
                borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
                child: Container(
                  width: double.infinity,
                  color: ColorStyle.cardBackgroundColor,
                  child: Container(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        if(!TextUtils.isEmpty(title)) Container(
                          padding: EdgeInsets.only(left: 15),
                          height: 60,
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(title!,style: TextStyle(fontWeight: FontWeight.bold,fontFamily: Global.fontFamily),),
                              TextButton(onPressed: (){
                                Navigator.of(context).pop();
                              }, child: Icon(Icons.close_rounded,color: ColorStyle.themeColor,size: 20,))
                            ],
                          ),
                        ),

                        if(items != null) Column(
                          children: items.map((el) {
                            return InkWell(
                              child: Container(
                                padding: EdgeInsets.only(left: 15,right: 15),
                                height: 60,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        CachedNetworkImage(
                                          width: 24,
                                          height: 24,
                                          imageUrl: el["chainLogo"].toString(),
                                          placeholder: (context, url) => Image.asset("images/none.png"),
                                          errorWidget: (context, url, error) => Image.asset("images/none.png"),
                                        ),
                                        SizedBox(width: 8,),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text("${el["chainName"]} (${el["symbolType"]})",style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold),),
                                            Text("预计 ${el["chainMinutes"].toString()} 分钟到账",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                          ],
                                        )
                                      ]
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text("手续费 ${el["chainFee"].toString()}",style: TextStyle(fontSize: 14),),
                                        Text("≈\$${el["chainFeeUsd"].toString()}",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                              onTap: () {
                                setState(() {
                                  networkEl = el;
                                });
                                Navigator.of(context).pop();
                              },
                            );
                          }).toList(),
                        ),



                        Container(
                          height: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          });
        }, context: context!);


  }

}
