import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';


import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../app.dart';
import '../common/api.dart';
import '../common/func.dart';
import '../common/global.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../i10n/localization_intl.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class ExchangeScreen extends StatefulWidget {

  @override
  State createState() => new _ExchangeScreenState();

}

class _ExchangeScreenState extends State<ExchangeScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  final TextEditingController controller = TextEditingController();
  final TextEditingController controller_2 = TextEditingController();

  bool initLoading = false;
  List exchangeList = [];
  int exchangeIndex = 0;
  String exchangeNum = '';

  List toList = [];
  int toIndex = 0;
  String toNum = '';

  @override
  void initState() {
    getInitData();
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
          title: "闪兑",
          showLeading: true,
        ).init(context),
        backgroundColor: ColorStyle.white,
        body: GestureDetector(
            onTap: () {
              FocusScope.of(context).requestFocus(_blankNode);
            },
            behavior: HitTestBehavior.translucent,
            child: SafeArea(child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Container(
                  padding: EdgeInsets.only(left: 15,right: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if(initLoading) Center(
                          child: Container(
                            padding: EdgeInsets.all(30),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 1,
                                valueColor: AlwaysStoppedAnimation<Color>(ColorStyle.themeColor),
                              ),
                            ),
                          )
                      ),
                      if(exchangeList.length > 0) Container(
                        margin: EdgeInsets.only(top: 15),
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: ColorStyle.cardBackground,
                                borderRadius: BorderRadius.circular(8)
                              ),
                              width: double.infinity,
                              padding: EdgeInsets.only(left: 12,right: 12,top: 12,bottom: 12),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("消耗",style: TextStyle(fontSize: 12,color: ColorStyle.themeColor),),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Text('可用 ${exchangeList[exchangeIndex]['balanceNormal']} ${exchangeList[exchangeIndex]['symbolFrom']}',style: TextStyle(fontSize: 12,color: ColorStyle.themeColor)),
                                          GestureDetector(
                                            child: Container(
                                              margin: EdgeInsets.only(left: 4),
                                              color: Colors.transparent,
                                              padding: EdgeInsets.only(left: 4,right: 4,top: 4,bottom: 2),
                                              child: Text("最大",style: TextStyle(fontSize: 12,color: ColorStyle.blue),),
                                            ),
                                            onTap: (){
                                              controller.text = exchangeList[exchangeIndex]['balanceNormal'];
                                              exchangeNum = exchangeList[exchangeIndex]['balanceNormal'];
                                              try{
                                                toNum = (double.parse(exchangeNum) * double.parse(toList[toIndex]['exchangeRate'])).toString();
                                                controller_2.text = toNum;
                                              }catch(err){
                                                toNum = '';
                                                controller_2.text = '';
                                              }
                                              setState(() {

                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8,),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(12)
                                          ),
                                          padding: EdgeInsets.only(left: 0,right: 8),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: TextField(
                                                  textAlign: TextAlign.left,
                                                  controller: controller,
                                                  textAlignVertical: TextAlignVertical.center,
                                                  decoration: InputDecoration(
                                                      contentPadding: EdgeInsets.symmetric(vertical: 0.0, horizontal: 0.0),
                                                      border: OutlineInputBorder(
                                                        borderSide: BorderSide(color: Colors.transparent),
                                                        borderRadius: BorderRadius.circular(10)
                                                      ),
                                                      enabledBorder: OutlineInputBorder(
                                                        borderSide: BorderSide(color: Colors.transparent),
                                                        borderRadius: BorderRadius.circular(10)
                                                      ),
                                                      focusedBorder: OutlineInputBorder(
                                                        borderSide: BorderSide(color: Colors.transparent),
                                                        borderRadius: BorderRadius.circular(10)
                                                      ),
                                                      hintText: '0.00',
                                                      hintStyle: TextStyle(
                                                        color: ColorStyle.subTextColor,
                                                      ),
                                                      floatingLabelStyle: TextStyle(color: Colors.transparent),
                                                      fillColor: Colors.transparent,
                                                      filled : true
                                                  ),
                                                  style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold),
                                                  onChanged: (value){
                                                    if(double.tryParse(value.toString()) != null){
                                                      setState(() {
                                                        exchangeNum = value.toString();
                                                        try{
                                                          toNum = (double.parse(exchangeNum) * double.parse(toList[toIndex]['exchangeRate'])).toString();
                                                          controller_2.text = toNum;
                                                        }catch(err){
                                                          toNum = '';
                                                          controller_2.text = '';
                                                        }
                                                      });
                                                    }else{
                                                      setState(() {
                                                        toNum = '';
                                                        controller_2.text = '';
                                                      });
                                                    }
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 48,),
                                      Expanded(
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(12)
                                          ),
                                          child: DropdownButton<int>(
                                            borderRadius: BorderRadius.circular(12),
                                            isExpanded: true,
                                            underline: Container(height: 0,),
                                            value: exchangeIndex,
                                            icon: Icon(Icons.keyboard_arrow_down_rounded),
                                            iconSize: 24,
                                            items: exchangeList.asMap().entries.map((entry) {
                                              int index = entry.key;
                                              var el = entry.value;
                                              return DropdownMenuItem(
                                                value: index,
                                                child: Row(
                                                  children: [
                                                    if(el['logoFrom'] != null) ClipRRect(
                                                        borderRadius: BorderRadius.circular(50),
                                                        child: CachedNetworkImage(
                                                          width: 24,
                                                          height: 24,
                                                          imageUrl: el['logoFrom'].toString(),
                                                          placeholder: (context, url) => Image.asset("images/none.png"),
                                                          errorWidget: (context, url, error) => Image.asset("images/none.png"),
                                                        )
                                                    ),
                                                    if(el['logoFrom'] != null) SizedBox(width:10),
                                                    Text(el['symbolFrom'].toString(),style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold),)
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                            // 当选中某个选项时触发
                                            onChanged: (newValue) {
                                              setState(() {
                                                exchangeIndex = newValue!;
                                                toList.clear();
                                                toList.addAll(exchangeList[exchangeIndex]['toList']);
                                                toIndex = 0;
                                              });
                                            },
                                          ),
                                        ),
                                      ),

                                    ],
                                  )
                                ],
                              ),
                            ),
                            SizedBox(height: 20,),
                            Container(
                              padding: EdgeInsets.symmetric(vertical: 0,horizontal: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                  ),
                                  Image.asset('images/account_exchange.png',width: 34,height: 34,),
                                  Container(
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20,),
                            Container(
                              decoration: BoxDecoration(
                                color: ColorStyle.cardBackground,
                                borderRadius: BorderRadius.circular(8)
                              ),
                              width: double.infinity,
                              padding: EdgeInsets.only(left: 12,right: 12,top: 12,bottom: 12),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("获得",style: TextStyle(fontSize: 12,color: ColorStyle.themeColor),),
                                    ],
                                  ),
                                  SizedBox(height: 8,),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          decoration: BoxDecoration(
                                              color: Color(0xffF7F7F7),
                                              borderRadius: BorderRadius.circular(12)
                                          ),
                                          padding: EdgeInsets.only(left: 0,right: 8),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: Container(
                                                  child: TextField(
                                                    textAlign: TextAlign.left,
                                                    controller: controller_2,
                                                    textAlignVertical: TextAlignVertical.center,
                                                    decoration: InputDecoration(
                                                        contentPadding: EdgeInsets.symmetric(vertical: 0.0, horizontal: 0.0),
                                                        border: OutlineInputBorder(
                                                            borderSide: BorderSide(color: Colors.transparent),
                                                            borderRadius: BorderRadius.circular(10)
                                                        ),
                                                        enabledBorder: OutlineInputBorder(
                                                            borderSide: BorderSide(color: Colors.transparent),
                                                            borderRadius: BorderRadius.circular(10)
                                                        ),
                                                        focusedBorder: OutlineInputBorder(
                                                            borderSide: BorderSide(color: Colors.transparent),
                                                            borderRadius: BorderRadius.circular(10)
                                                        ),
                                                        hintText: '0.00',
                                                        hintStyle: TextStyle(
                                                          color: ColorStyle.subTextColor,
                                                        ),
                                                        floatingLabelStyle: TextStyle(color: Colors.transparent),
                                                        fillColor: Colors.transparent,
                                                        filled : true
                                                    ),
                                                    readOnly: true,
                                                    style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold),
                                                    onChanged: (value){
                                                      setState(() {

                                                      });
                                                    },
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 48,),
                                      Expanded(
                                        flex: 1,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8),
                                          decoration: BoxDecoration(
                                              color: Color(0xffF7F7F7),
                                              borderRadius: BorderRadius.circular(8)
                                          ),
                                          child: DropdownButton<int>(
                                            borderRadius: BorderRadius.circular(8),
                                            isExpanded: true,
                                            underline: Container(height: 0,),
                                            value: toIndex,
                                            icon: Icon(Icons.keyboard_arrow_down_rounded),
                                            iconSize: 24,
                                            items: toList.asMap().entries.map((entry) {
                                              int index = entry.key;
                                              var el = entry.value;
                                              return DropdownMenuItem(
                                                value: index,
                                                child: Row(
                                                  children: [
                                                    if(el['logoTo'] != null) ClipRRect(
                                                      borderRadius: BorderRadius.circular(50),
                                                      child: CachedNetworkImage(
                                                        width: 24,
                                                        height: 24,
                                                        imageUrl: el['logoTo'].toString(),
                                                        placeholder: (context, url) => Image.asset("images/none.png"),
                                                        errorWidget: (context, url, error) => Image.asset("images/none.png"),
                                                      ),
                                                    ),
                                                    if(el['logoTo'] != null) SizedBox(width:10),
                                                    Text(el['symbolTo'].toString(),style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),)
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                            // 当选中某个选项时触发
                                            onChanged: (newValue) {
                                              setState(() {
                                                toIndex = newValue!;
                                              });
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 12,),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12,),
                      if(exchangeList.length > 0) Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("兑换比例: ",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor)),
                          Text('1 ${exchangeList[exchangeIndex]['symbolFrom']}  ≈ ${toList[toIndex]['exchangeRate']} ${toList[toIndex]['symbolTo']}',style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),)
                        ],
                      ),
                      SizedBox(height: 20,),
                      if(exchangeList.length > 0) MainButton("确认",borderRadius: BorderRadius.circular(50),height: 40,onTap: (exchangeNum != '' && double.parse(exchangeNum) > 0) ? () async {
                        submitExchange();
                      } : null),

                      if(exchangeList.length > 0) Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(onPressed: (){
                            Navigator.of(context!).pushNamed("exchange_record");
                          }, child: Row(
                            children: [
                              Image.asset("images/record.png",width: 20,height: 20,),
                              SizedBox(width: 4,),
                              Text("历史记录",style: TextStyle(color: ColorStyle.themeColor)),
                            ],
                          ),)
                        ],
                      ),
                    ],
                  ),
                )
            ),)
        )
    );

  }


  Future<void> submitExchange() async {
    showLoading(context);
    try{
      var result = await Api(context).v1ExchangeSubmit(exchangeList[exchangeIndex]['symbolFrom'],toList[toIndex]['symbolTo'],exchangeNum);
      Navigator.of(context).pop(true);
      getInitData();
      setState(() {
        exchangeNum = '';
        controller.text = '';
        controller_2.text = '';
      });
      showSuccessTop(context, "提示", "兑换成功");
    }catch(e){
      Navigator.of(context).pop();
    }
  }

  Future<void> getInitData() async {
    if(exchangeList.isEmpty){
      setState(() {
        initLoading = true;
      });
    }
    try{
      var result = await Api(context).v1ExchangeInfo();
      exchangeList.clear();
      toList.clear();
      setState((){
        initLoading = false;
        exchangeList.addAll(result['list']);
        toList.addAll(exchangeList[exchangeIndex]['toList']);
      });
    }catch(err){
      print(err);
      setState(() {
        initLoading = false;
      });
    }
  }

}
