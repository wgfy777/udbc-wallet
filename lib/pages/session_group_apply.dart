import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/chat_group_avatar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupApplyScreen extends StatefulWidget {

  SessionGroupApplyScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupApplyScreenState();

}

class _SessionGroupApplyScreenState extends State<SessionGroupApplyScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;

  Session? session;

  dynamic _groupInfo;
  List<dynamic>? _applyList;

  @override
  void initState() {
    session = widget.arguments?["session"];
    Future.delayed(Duration(milliseconds: 100),(){
      getGroupApplyList();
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
          backgroundColor: ColorStyle.transparent,
          returnValue: refresh,
          title: LanguageLocalizations.of(context).group_apply_notice
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.only(left: 15,right: 15),
              child: _applyList != null&&_applyList!.length > 0 ?Column(
                children:  _applyList!.map((e) {
                  var item = e;
                  return Container(
                      height: 70,
                      child: Row(
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if(item["avatar"].startsWith("http") == true) ClipRRect(
                                child: CachedNetworkImage(
                                  width: 50,
                                  height: 50,
                                  imageUrl: "${item["avatar"]}",
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Icon(Icons.image),
                                  errorWidget: (context, url, error) => Icon(Icons.image),
                                ),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              if(TextUtils.isEmpty(item["avatar"]) ||item["avatar"].startsWith("http") == true) ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: RandomAvatar(item["address"], height: 50, width: 50),
                              ),
                            ],
                          ),
                          Container(width: 10,),
                          Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [

                                  Expanded(
                                    child: Row(
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(item["nickName"],style: TextStyle(fontWeight: FontWeight.bold),),
                                            Text(sprintf(LanguageLocalizations.of(context).apply_join_to,[item["groupName"]]),style: TextStyle(fontSize: 12)),
                                          ],
                                        ),
                                        Expanded(child: Container()),
                                        if(item["status"] == 0) Container(
                                          child: Row(
                                            children: [
                                              GestureDetector(
                                                child: Container(
                                                  child: Icon(Icons.done,size: 20,color: ColorStyle.green,),
                                                  decoration: BoxDecoration(
                                                    color: ColorStyle.gray,
                                                    borderRadius: BorderRadius.circular(50)
                                                  ),
                                                  padding: EdgeInsets.all(4),
                                                ),
                                                onTap: (){
                                                  showConfirmDialog(context, sprintf(LanguageLocalizations.of(context).agreed_join_to,[item["nickName"]]),callback: ()async{
                                                    try{
                                                      showLoading(context);
                                                      await Api().groupVerify(Global.profile.currentAccount?.address, item["applyId"].toString(),"1");
                                                      Navigator.of(context).pop();
                                                      getGroupApplyList();
                                                    }catch(e){
                                                      Navigator.of(context).pop();
                                                    }
                                                  });
                                                },
                                              ),
                                              Container(width: 10,),
                                              GestureDetector(
                                                child: Container(
                                                  child: Icon(Icons.clear,size: 20,color: Colors.red,),
                                                  decoration: BoxDecoration(
                                                    color: ColorStyle.gray,
                                                    borderRadius: BorderRadius.circular(50)
                                                  ),
                                                  padding: EdgeInsets.all(4),
                                                ),
                                                onTap: (){
                                                  showConfirmDialog(context, sprintf(LanguageLocalizations.of(context).rejected_join_to,[item["nickName"]]),callback: ()async{
                                                    try{
                                                      showLoading(context);
                                                      await Api().groupVerify(Global.profile.currentAccount?.address, item["applyId"].toString(),"2");
                                                      Navigator.of(context).pop();
                                                      getGroupApplyList();
                                                    }catch(e){
                                                      Navigator.of(context).pop();
                                                    }
                                                  });
                                                },
                                              ),
                                            ],
                                          ),
                                        ),

                                        if(item["status"] == 1) Container(
                                          child: Text(LanguageLocalizations.of(context).agreed),
                                        ),

                                        if(item["status"] == 2) Container(
                                          child: Text(LanguageLocalizations.of(context).rejected),
                                        ),

                                      ],
                                    ),
                                  ),

                                  Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),


                                ],
                              )
                          )
                        ],
                      )
                  );
                }).toList(),
              ) : Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height - 100,
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.only(top: 50),
                        child: Image.asset('images/img_no_data.png',width: 100,height: 100,),
                      ),
                      SizedBox(height: 30,),
                      Text(LanguageLocalizations.of(context).none_data,style: TextStyle(color: ColorStyle.subTextColor),)
                    ],
                  ),
              ),
            ),
          ),
        )
    );

  }



  void getGroupApplyList() async {
    try{
      showLoading(context);
      var result = await Api().groupApplyList(Global.profile.currentAccount!.address!);
      Navigator.of(context).pop();
      setState(() {
        _applyList = result;
      });
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }



}


