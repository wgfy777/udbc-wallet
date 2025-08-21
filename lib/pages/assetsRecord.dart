import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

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

class AssetsRecordScreen extends StatefulWidget {

  AssetsRecordScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _AssetsRecordScreenScreen();
}

class _AssetsRecordScreenScreen extends State<AssetsRecordScreen> with WidgetsBindingObserver {

  List dataList = [];
  bool loading = false;
  int pageNum = 1;
  int pageSize = 10;
  bool isMore = true;
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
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
        title: "资金流水",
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
      var result = await Api(context).v1AssetLogList("",pageNum,pageSize);
      // dataList.clear();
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