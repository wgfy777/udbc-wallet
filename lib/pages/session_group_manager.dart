import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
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


class SessionGroupManagerScreen extends StatefulWidget {

  SessionGroupManagerScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupManagerScreenState();

}

class _SessionGroupManagerScreenState extends State<SessionGroupManagerScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;

  Session? session;

  dynamic _groupInfo;
  List<dynamic>? _userList;
  List<dynamic>? _managerList;

  @override
  void initState() {
    session = widget.arguments?["session"];
    _userList = widget.arguments?["userList"];
    Future.delayed(Duration(milliseconds: 100),(){
      getGroupInfo();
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
          title: LanguageLocalizations.of(context).group_manager
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [


                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("•"),
                    Expanded(
                        child: Text(LanguageLocalizations.of(context).group_manager_tip1)
                    )
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("•"),
                    Expanded(
                        child: Text(LanguageLocalizations.of(context).group_manager_tip2)
                    )
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("•"),
                    Expanded(
                        child: Text(LanguageLocalizations.of(context).group_manager_tip3)
                    )
                  ],
                ),

                Container(height: 20,),

                Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),

                Container(height: 10,),


                Container(
                  child: Column(
                    children: _managerList!= null ? _managerList!.map((e) {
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
                                if(TextUtils.isEmpty(item["avatar"]) == false && item["avatar"].startsWith("http") == false) ClipRRect(
                                  borderRadius: BorderRadius.circular(30),
                                  child: ClipRRect(
                                    child: Image.asset(
                                      "images/avatar/Number=${item["avatar"]}.png",
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                    ),
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                ),
                                if(TextUtils.isEmpty(item["avatar"]) && item["avatar"].startsWith("http") == false) ClipRRect(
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
                                                Text(item["nickName"],style: TextStyle(fontWeight: FontWeight.w600),),
                                                Text(TextUtils.simplifyAddress(item["address"]),style: TextStyle(fontSize: 12)),
                                              ],
                                            ),
                                            Expanded(child: Container()),
                                            SmartButton(
                                              text: LanguageLocalizations.of(context).remove,
                                              textColor: ColorStyle.red,
                                              onPressed: () async{
                                                showConfirmDialog(context, sprintf(LanguageLocalizations.of(context).confirm_remove,[item["nickName"]]),callback: ()async{
                                                  try{
                                                    showLoading(context);
                                                    await Api().groupAdminDel(Global.profile.currentAccount?.address, item["address"], session?.chatId);
                                                    Navigator.of(context).pop();
                                                    refresh = true;
                                                    getGroupInfo();
                                                  }catch(e){
                                                    Navigator.of(context).pop();
                                                  }
                                                });
                                              },
                                            )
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
                    }).toList() : [],
                  ),
                ),

                Container(height: 20,),

                Container(
                  child: GestureDetector(
                    child: Image.asset("images/icon_add.png",color: ColorHolder.icon,),
                    onTap: (){
                      var list = [];
                      _userList?.forEach((element) {
                        if(element["address"] != Global.profile.currentAccount?.getAddress()){
                          list.add(element);
                        }
                      });
                      showSelectGroupUser(context, list,onSelect: (value) async {
                        try{
                          var length = value?.length ?? 0;
                          if(length > 0){
                            showLoading(context);
                            for(int i = 0;i<length;i++){
                              await Api().groupAdminAdd(Global.profile.currentAccount?.address, value?[i]["address"], session?.chatId);
                            }
                            Navigator.of(context).pop();
                            refresh = true;
                            getGroupInfo();
                          }
                        }catch(e){
                          Navigator.of(context).pop();
                        }
                      },maxCount: 3 - (_managerList?.length ?? 0));
                    },
                  ),
                  alignment: Alignment.center,
                ),


              ],
            )
          ),
        )
    );

  }


  void getGroupInfo() async {
    try{
      showLoading(context);
      var userList = await Api(context).chatGroupUserList(Global.profile.currentAccount?.address, session?.chatId);
      var result = await Api(context).chatGroupInfo(Global.profile.currentAccount?.address, session?.chatId);
      session?.groupMaster = result["owner"];
      session?.groupAdmins = result["admins"];
      setState(() {
        _groupInfo = result;
        _managerList = session?.groupAdmins;
        _userList = userList;
      });
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }


}


