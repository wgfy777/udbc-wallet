import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';

import '../../common/api.dart';
import '../../common/style/common_style.dart';
import '../../common/widget.dart';
import '../../widgets/appbar.dart';
import '../../widgets/smart_button.dart';
import '../../widgets/smart_text_field.dart';

import '../common/func.dart';
import '../i10n/localization_intl.dart';

class DepositRecordScreen extends StatefulWidget {

  DepositRecordScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _DepositRecordScreenScreen();
}

class _DepositRecordScreenScreen extends State<DepositRecordScreen> with WidgetsBindingObserver {

  List dataList = [];
  bool loading = false;
  int pageNum = 1;
  int pageSize = 10;
  bool isMore = true;
  ScrollController _scrollController = ScrollController();
  var coinEl;

  @override
  void initState() {
    coinEl = widget.arguments!["coinEl"];
    getList();
    _scrollController.addListener(_onScroll);
    super.initState();
  }

  void _onScroll() {
    if (_scrollController.position.atEdge) {
      if (_scrollController.position.pixels != 0) {
        getList();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              Text("充币记录",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16),)
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: 50,
          )
        ],
        showLeading: true,
      ).init(context),
      backgroundColor: Colors.white,
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus();
        },
        child: Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height,
          padding: EdgeInsets.only(left: 15, right: 15, top: 0, bottom: 0),
          decoration: BoxDecoration(
            color: Colors.white,
          ),
          child:SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                Column(
                    children : dataList.asMap().entries.map((entry) {
                      int index = entry.key;
                      var el = entry.value;
                      return InkWell(
                        child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.only(top: 15,bottom: 15),
                            decoration: BoxDecoration(
                                color: Colors.transparent,
                                border: Border(bottom: BorderSide(width: 0.5,color: ColorStyle.line))
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("${el["symbol"]}",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,color: ColorStyle.themeColor),),
                                    Icon(Icons.more_horiz_rounded,size: 10,color: ColorStyle.subTextColor,)
                                  ],
                                ),
                                SizedBox(height: 5,),
                                Row(
                                  children: [
                                    Expanded(child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text("时间",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                        Text("${timestampToYMDHM(el["createTime"])}",style: TextStyle(fontSize: 12),)
                                      ],
                                    )),
                                    Container(
                                      width: 80,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text("充币数量",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                          Text("${el["amount"].toString()}",style: TextStyle(fontSize: 12),)
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: 80,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text("充币状态",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                          if(el["status"] != 1) Text("进行中",style: TextStyle(fontSize: 12,color: ColorStyle.yellow),),
                                          if(el["status"] == 1) Text("已转入",style: TextStyle(fontSize: 12,color: ColorStyle.green),)
                                        ],
                                      ),
                                    )
                                  ],
                                )
                              ],
                            )
                        ),
                        onTap: (){
                          Navigator.of(context).pushNamed("deposit_record_details",arguments: {"transEl":el});
                        },
                      );
                    }).toList()
                ),
                if(loading) Center(
                  child: Container(
                    margin: EdgeInsets.only(top: 15),
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 1,
                      valueColor: AlwaysStoppedAnimation<Color>(ColorStyle.themeColor),
                    ),
                  )
                ),
                if(!isMore) Center(
                    child: Container(
                      padding: EdgeInsets.all(10),
                      child: Text("无更多数据",style: TextStyle(color: ColorStyle.subTextColor),),
                    )
                ),
                SizedBox(height: 20,),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> getList() async {
    setState(() {
      loading = true;
    });
    try{
      var result = await Api(context).v1AssetChargeList(coinEl["symbol"],pageNum,pageSize);
      setState((){
        dataList.addAll(result["list"]);
        result["list"].length == 0 ? isMore = false : isMore = true;
        loading = false;
        pageNum++;
      });
    }catch(err){
      setState(() {
        loading = false;
      });
    }
  }

  String times(timestamp){
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    String formattedDate = "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} "
        "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}";
    return formattedDate;
  }
}