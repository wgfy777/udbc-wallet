import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';
import '../models/network.dart';
import '../models/transfer_record.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class TransferAccountScreen extends StatefulWidget {


  @override
  State createState() => new _TransferAccountScreenState();

}

class _TransferAccountScreenState extends State<TransferAccountScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  Map<String,List<TransferRecord>> maps = {};

  @override
  void initState() {
    super.initState();
    List<TransferRecord> list = [];
    list.add(TransferRecord());
    maps["09-08"] = list;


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
          title: LanguageLocalizations.of(context).transfer_account,
          actions: [
            GestureDetector(
              child: Container(
                child: Text(LanguageLocalizations.of(context).transfer_account_record,style: TextStyle(color: ColorStyle.mainTextColor),),
                height: 30,
                alignment: Alignment.center,
                margin: EdgeInsets.only(right: 15),
              ),
            )
          ]
        ).init(context),
        backgroundColor: ColorStyle.white,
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

                Container(height: 20,),

                Row(
                  children: [
                    Expanded(
                        child: GestureDetector(
                          child: Column(
                            children: [
                              Image.asset("images/icon_transfer_account_blue.png"),
                              Container(height: 10,),
                              Text(LanguageLocalizations.of(context).direct_transfer),
                            ],
                          ),
                        )
                    ),
                    Expanded(
                        child: GestureDetector(
                          child: Column(
                            children: [
                              Image.asset("images/icon_address_book.png"),
                              Container(height: 10,),
                              Text(LanguageLocalizations.of(context).address_transfer),
                            ],
                          ),
                        )
                    ),
                    Expanded(
                        child: GestureDetector(
                          child: Column(
                            children: [
                              Image.asset("images/icon_scan_blue.png"),
                              Container(height: 10,),
                              Text(LanguageLocalizations.of(context).scan_transfer),
                            ],
                          ),
                        )
                    ),
                  ],
                ),

                Container(height: 20,),

                Container(height: 10,color: ColorStyle.lineColor,),
                
                Container(
                  child: Text(LanguageLocalizations.of(context).transfer_history),
                  padding: EdgeInsets.all(15),
                ),

                Expanded(
                    child: RefreshListView(
                        itemCount: maps.length,
                        itemBuilder: (context,index){
                          String key = maps.keys.elementAt(index);
                          List<TransferRecord>? list = maps[key];
                          return Container(
                            padding: EdgeInsets.all(15),
                            child: Column(
                              children: [
                                Container(
                                  child: Text(key),
                                  alignment: Alignment.centerLeft,
                                  margin: EdgeInsets.only(bottom: 10,top: 10),
                                ),
                                ListView.builder(
                                    itemCount: list?.length ?? 0,
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemBuilder: (context,index){
                                      return Container(
                                        width: double.infinity,
                                        child: Row(
                                          children: [
                                            Image.asset("images/icon_transfer_account_white.png"),
                                            Container(width: 10,),
                                            Expanded(
                                                child: Column(
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Expanded(child: Text("TCYo...MNxN",style: TextStyle(fontWeight: FontWeight.bold),)),
                                                        Text("-17.0",style: TextStyle(fontWeight: FontWeight.bold),),
                                                      ],
                                                    ),
                                                    Row(
                                                      children: [
                                                        Icon(Icons.done,color: ColorStyle.green,size: 14,),
                                                        Container(width: 5,),
                                                        Text("转账 · 15:22",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                                        Expanded(child: Container()),
                                                        Text("\$1.52",style: TextStyle(color: ColorStyle.subTextColor,fontSize: 14,),),
                                                      ],
                                                    )
                                                  ],
                                                )
                                            )
                                          ],
                                        ),
                                      );
                                    }
                                )
                              ],
                            ),
                          );
                        }
                    )
                )


              ],
            ),
          ),
        )
    );

  }


}
