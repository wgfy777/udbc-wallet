import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../common/bottom_sheet.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/style/style_holder.dart';
import '../common/websocket_manager.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';
import '../widgets/tab_item.dart';


class AddressBookAddScreen extends StatefulWidget {

  @override
  State createState() => _AddressBookAddScreenState();

}

class _AddressBookAddScreenState extends State<AddressBookAddScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  Network? network = Global.profile.currentNetwork;
  String? name;
  String? address;
  TextEditingController? controller;


  @override
  void initState() {
    super.initState();
    controller = TextEditingController();
    Future.delayed(Duration(milliseconds: 100),(){

    });
  }


  @override
  void dispose() {
    controller?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).add_address,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,

          child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(
                  child: Text(LanguageLocalizations.of(context).please_select_main_network ,style: TextStyle(),),
                  margin: EdgeInsets.only(left: 15,bottom: 4,top: 15),
                ),

                TabItem(title: network == null ? LanguageLocalizations.of(context).please_select_main_network : network!.name,
                    showNext: false,
                    rightSubWidget: Icon(Icons.keyboard_arrow_down),
                    icon: network == null ? null : NetworkIcon(network),
                    onTap: () {
                      showSelectNetwork(context,onSelect: (value){
                        setState(() {
                          network = value;
                        });
                      },onlySelect: true,title: LanguageLocalizations.of(context).please_select_need_network_import);
                }),

                Container(
                  height: 1,
                  margin: EdgeInsets.only(left: 15,right: 15,top: 0,bottom: 0),
                  color: ColorHolder.line,
                ),


                Container(
                  margin: EdgeInsets.all(Constant.pagePadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      SmartTextField(
                        title: LanguageLocalizations.of(context).name,
                        hintText: LanguageLocalizations.of(context).input_name_20,
                        onChanged: (value){
                          setState(() {
                            name = value;
                          });
                        },
                      ),

                    ],
                  ),
                ),


                Container(
                  padding: EdgeInsets.fromLTRB(Constant.pagePadding, Constant.pagePadding, Constant.pagePadding, 0),
                  color: ColorHolder.tab,
                  child: Stack(
                    children: [
                      Container(
                        child: SmartTextField(
                          title: LanguageLocalizations.of(context).receive_address,
                          hintText: LanguageLocalizations.of(context).enter_or_paste_address,
                          controller: controller,
                          fontSize: 16,
                          maxLines: null,
                          textInputType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          hideLine: true,
                          onChanged: (value){
                            setState(() {
                              address = value;
                            });
                          },
                        ),
                        margin: EdgeInsets.only(right: 50),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: EdgeInsets.fromLTRB(Constant.pagePadding, Constant.pagePadding, Constant.pagePadding, Constant.pagePadding),
                  color: ColorHolder.tab,
                  child: Stack(
                    children: [
                      Align(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GestureDetector(
                              child: Container(
                                decoration: BoxDecoration(
                                    color: ColorHolder.buttonGray,
                                    borderRadius: BorderRadius.circular(50)
                                ),
                                padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                                child: Row(
                                  children: [
                                    Image.asset("images/icon_scan.png",color: ColorHolder.icon,width: 12,),
                                    Container(width: 4,),
                                    Text(LanguageLocalizations.of(context).scan,style: TextStyle(fontSize: 13),)
                                  ],
                                ),
                              ),
                              onTap: () async {
                                var result = await Navigator.of(context).pushNamed("scan");
                                if(result != null){
                                  setState(() {
                                    address = result.toString().split("&")[0];
                                    controller?.text = address!;
                                  });
                                }
                              },
                            ),
                            Container(width: 10,),
                            GestureDetector(
                              child: Container(
                                decoration: BoxDecoration(
                                    color: ColorHolder.buttonGray,
                                    borderRadius: BorderRadius.circular(50)
                                ),
                                padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
                                child: Row(
                                  children: [
                                    Image.asset("images/icon_copy3.png",color: ColorHolder.icon,width: 12,),
                                    Container(width: 4,),
                                    Text(LanguageLocalizations.of(context).paste,style: TextStyle(fontSize: 13),)
                                  ],
                                ),
                              ),
                              onTap: () async {
                                ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
                                if(data != null && data.text != null){
                                  address = data.text.toString();
                                  controller?.text = address!;
                                }
                              },
                            ),
                          ],
                        ),
                        alignment: Alignment.bottomRight,
                      )
                    ],
                  ),
                ),

                Container(
                  height: 1,
                  margin: EdgeInsets.only(left: 15,right: 15,top: 15,bottom: 40),
                  color: ColorHolder.line,
                ),


                Container(
                  child: MainButton(LanguageLocalizations.of(context).confirm,
                      height: 50,
                      borderRadius: BorderRadius.circular(50),
                      onTap: !TextUtils.isEmpty(name) && !TextUtils.isEmpty(address) ? (){
                        addAddress();
                      } : null
                  ),
                  margin: EdgeInsets.all(15),
                ),

              ],
            ),
          ),
        )
    );

  }


  void addAddress() async {
    var item = {};
    item["address"] = address;
    item["name"] = name;
    network?.addAddress(item);
    if(network == Global.profile.currentNetwork){
      Navigator.of(context).pop(true);
    }else{
      Navigator.of(context).pop();
    }
  }


}
