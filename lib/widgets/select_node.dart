import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';

import '../common/func.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../models/network.dart';


class SelectNodeView extends StatefulWidget {

  final ValueChanged<dynamic>? onSelect;
  final List<dynamic>? nodes;

  SelectNodeView({
    Key? key,
    this.nodes,
    this.onSelect,
  }) : super(key: key);

  @override
  State createState() => _SelectAccountViewState();

}

class _SelectAccountViewState extends State<SelectNodeView> {

  List<dynamic>? nodes = [];



  @override
  void initState() {
    nodes = widget.nodes;
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorStyle.cardBackgroundColor,
      height: 400,
      child: Column(
        children: [

          Container(
            padding: EdgeInsets.all(15),
            child: Stack(
              children: [

                Align(
                  child: Text(LanguageLocalizations.of(context).select_node),
                  alignment: Alignment.center,
                ),

                Align(
                  child: GestureDetector(
                    child: Icon(Icons.clear,color: ColorStyle.black,),
                    onTap: (){
                      Navigator.of(context).pop();
                    },
                  ),
                  alignment: Alignment.centerRight,
                ),

              ],
            ),
          ),

          Expanded(
              child: ListView.builder(
                itemCount: nodes?.length,
                itemBuilder: (context,index){
                  dynamic item = nodes?[index];
                  return GestureDetector(
                    child: Container(
                      height: 70,
                      padding: EdgeInsets.only(left: 15,right: 15),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: Global.profile.currentNetwork?.currentNode["id"] == item["id"]  ?  ColorStyle.buttonBackgroundColors : [ColorStyle.cardBackgroundColor, ColorStyle.cardBackgroundColor], // 渐变颜色
                          begin: Alignment.centerLeft, // 渐变起始位置
                          end: Alignment.centerRight, // 渐变结束位置
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Text("${item["name"]}" + " ",style: TextStyle(color: Global.profile.currentNetwork?.currentNode["id"] == item["id"] ? ColorStyle.white : ColorStyle.black),),
                              if(Global.profile.currentNetwork?.currentNode["id"] == item["id"])Icon(Icons.done,color: ColorStyle.white,),
                              Expanded(child: Container()),
                              Text("${item["delayTime"]}",style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold,color: Global.profile.currentNetwork?.currentNode["id"] == item["id"] ? ColorStyle.white : ColorStyle.black),),
                              Text(" ms ",style: TextStyle(color: Global.profile.currentNetwork?.currentNode["id"] == item["id"] ? ColorStyle.white : ColorStyle.black)),
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                    color: getNodeSpeedColor(item["status"] - 1),
                                    borderRadius: BorderRadius.circular(10)
                                ),
                              ),
                            ],
                          ),
                          Container(height: 5,),
                          Row(
                            children: [
                              Expanded(child: Text("${item["rpcUrl"]}",style: Global.profile.currentNetwork?.currentNode["id"] == item["id"] ? Constant.subWhiteText :Constant.subText,overflow: TextOverflow.ellipsis,maxLines: 1,),),
                              Container(width: 10,),
                              Text("${LanguageLocalizations.of(context).block_height + " "+ (item["height"] ?? 0).toString()}",style: Global.profile.currentNetwork?.currentNode["id"] == item["id"] ? Constant.subWhiteText :Constant.subText,)
                            ],
                          ),

                        ],
                      ),
                    ),
                    onTap: (){
                      Navigator.of(context).pop();
                      if(widget.onSelect != null){
                        widget.onSelect!(item);
                      }
                    },
                  );
                },
              )
          ),


        ],
      ),
    );

  }

}
