import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SelectNodeScreen extends StatefulWidget {

  SelectNodeScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SelectNodeScreenState();

}

class _SelectNodeScreenState extends State<SelectNodeScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  Network? network;
  List<dynamic> nodes = [];

  @override
  void initState() {
    network = widget.arguments?["network"];
    Future.delayed(Duration(milliseconds: 100),(){
      getNodeList();
    });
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
          title: network?.name ?? "",
        ).init(context),
        backgroundColor: ColorStyle.editBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.all(15),
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: ColorStyle.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(LanguageLocalizations.of(context).node_speed),
                        Container(width: 10,),

                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                              color: ColorStyle.green,
                              borderRadius: BorderRadius.circular(10)
                          ),
                        ),
                        Container(width: 4,),
                        Text(LanguageLocalizations.of(context).fast),
                        Container(width: 10,),

                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                              color: ColorStyle.orange,
                              borderRadius: BorderRadius.circular(10)
                          ),
                        ),
                        Container(width: 4,),
                        Text(LanguageLocalizations.of(context).middle),
                        Container(width: 10,),

                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                              color: ColorStyle.red,
                              borderRadius: BorderRadius.circular(10)
                          ),
                        ),
                        Container(width: 4,),
                        Text(LanguageLocalizations.of(context).slow),
                      ],
                    ),
                    Container(height: 10,),
                    Text(LanguageLocalizations.of(context).block_height_explain),
                  ],
                ),
              ),

              Container(
                margin: EdgeInsets.only(left: 15,bottom: 15),
                child: Text(LanguageLocalizations.of(context).recommend_node,style: Constant.subText,),
              ),

              Expanded(
                  child: ListView.builder(
                      itemCount: nodes.length,
                      padding: EdgeInsets.zero,
                      itemBuilder: (context,index){
                        var item = nodes[index];
                        return GestureDetector(
                          onTap: (){
                            Global.profile.currentNetwork?.chainNum = item["chainNum"];
                            Global.saveProfile();
                            setState(() {
                              network?.chainNum = item["chainNum"];
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                                color: ColorStyle.white
                            ),
                            padding: EdgeInsets.fromLTRB(15, 15, 15, 0),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Text("${item["chainName"]}" + " "),
                                    if(network?.chainNum == item["chainNum"])Icon(Icons.done,color: ColorStyle.themeColor,),
                                    Expanded(child: Container()),
                                    Text("${item["delayTime"]}",style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),),
                                    Text(" m "),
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
                                    Expanded(child: Text("${item["rpcUrl"]}",style: Constant.subText,)),
                                    Text("${LanguageLocalizations.of(context).block_height + " "+ (item["height"] ?? 0).toString()}",style: Constant.subText,)
                                  ],
                                ),
                                Container(height: 15,),
                                Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,)

                              ],
                            ),
                          ),
                        );
                      }
                  )
              )
            ],
          ),
        )
    );

  }

  void getNodeList() async {
    try{
      showLoading(context);
      var result = await Api().chainNodeList(network?.chainNum);
      setState(() {
        nodes = result;
      });
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }



}
