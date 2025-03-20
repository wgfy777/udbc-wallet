import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupRemoveScreen extends StatefulWidget {

  SessionGroupRemoveScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupRemoveScreenState();

}

class _SessionGroupRemoveScreenState extends State<SessionGroupRemoveScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;
  String? searchText;
  Session? currentSession;

  List<dynamic> userList = [];
  List<dynamic> selectedUserList = [];

  @override
  void initState() {
    currentSession = widget.arguments?["session"];
    userList = widget.arguments?["userList"];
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
            title: LanguageLocalizations.of(context).remove_member,
            returnValue: refresh,
            actions: [
              GestureDetector(
                child: Container(
                  child: Text(LanguageLocalizations.of(context).finish,style: TextStyle(color: ColorStyle.themeColor),),
                  height: double.infinity,
                  alignment: Alignment.center,
                  color: ColorStyle.transparent,
                  padding: EdgeInsets.only(left: 15,right: 15),
                ),
                onTap: () async {
                  remove();
                },
              )
            ]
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(
                  child: Container(
                    margin: EdgeInsets.only(left: 15,right: 15,top: 10,bottom: 10),
                    padding: EdgeInsets.only(left: 15,right: 15),
                    decoration: BoxDecoration(
                        color: ColorHolder.card,
                        borderRadius: BorderRadius.circular(10)
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search,color: ColorStyle.hintTextColor,),
                        Container(width: 5,),
                        Expanded(
                            child: SmartTextField(
                              hideLine: true,
                              hintText: LanguageLocalizations.of(context).search_member_name,
                              onChanged: (value){
                                setState(() {
                                  searchText = value;
                                });
                              },
                            )
                        )
                      ],
                    ),
                  ),
                ),

                Expanded(
                    child: ListView.builder(
                      itemCount: userList.length,
                      itemBuilder: (context,index){
                        dynamic item = userList[index];
                        if(!TextUtils.isEmpty(searchText)){
                          if(!item["address"].contains(searchText!) && !item["nickName"].contains(searchText!) ){
                            return Container();
                          }
                        }
                        if(item["address"] == Global.profile.currentAccount?.address){
                          return Container();
                        }

                        return GestureDetector(
                          child: Container(
                            height: 70,
                            padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                            decoration: BoxDecoration(
                                color: ColorStyle.cardBackgroundColor,
                                border: Border(bottom: BorderSide(width: 1,color: ColorStyle.lineColor))
                            ),
                            child: Row(
                              children: [

                                if((item["avatar"] ?? "").startsWith("http") == true) ClipRRect(
                                  child: CachedNetworkImage(
                                    width: 48,
                                    height: 48,
                                    imageUrl: "${item["avatar"]}",
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Icon(Icons.image),
                                    errorWidget: (context, url, error) => Icon(Icons.image),
                                  ),
                                  borderRadius: BorderRadius.circular(50),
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

                                if(TextUtils.isEmpty(item["avatar"]) && (item["avatar"] ?? "").startsWith("http") == false)ClipRRect(
                                  borderRadius: BorderRadius.circular(50),
                                  child: RandomAvatar(item["address"], height: 48, width: 48),
                                ),

                                Container(width: 15,),
                                Expanded(
                                    child: Container(
                                      padding: EdgeInsets.fromLTRB(0, 15, 15, 15),
                                      child: Column(
                                        children: [
                                          Text(item["nickName"] ?? "",style: Constant.boldText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                                          Expanded(child: Container()),
                                          Text(TextUtils.simplifyAddress(item['address']),style: Constant.subText,),
                                        ],
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                      ),
                                    )
                                ),
                                if(selectedUserList.contains(item)) Image.asset("icon_selected.png".getAsset()),
                                if(!selectedUserList.contains(item)) Image.asset("icon_select.png".getAsset())
                              ],
                            ),
                          ),
                          onTap: (){
                            if(selectedUserList.contains(item)){
                              selectedUserList.remove(item);
                            }else{
                              selectedUserList.add(item);
                            }
                            setState(() {});
                          },
                        );
                      },
                    )
                ),



              ],
            ),
          ),
        )
    );


  }

  void remove() async {
    if(selectedUserList.length < 1){
      return;
    }
    try{
      showLoading(context);
      List<String?> list = [];
      selectedUserList.forEach((element) {
        list.add(element["address"]);
      });
      await Api(context).chatGroupUserDel(Global.profile.currentAccount?.address, currentSession?.chatId, list);
      for(int i = userList.length -1;i > 0;i--){
        if(selectedUserList.contains(userList[i])){
          userList.removeAt(i);
        }
      }
      await DBManager.saveGroupAllContact("${Global.profile.currentAccount!.address! + currentSession!.chatId.toString()}", userList, Global.profile.currentAccount!.address!);
      setState(() {
        userList = userList;
      });
      await getGroupInfo();
      refresh = true;
      selectedUserList.clear();
      Navigator.of(context).pop();
      Navigator.of(context).pop(true);
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }

  Future<void> getGroupInfo() async {
    try{
      var result = await Api(context).chatGroupInfo(Global.profile.currentAccount?.address, currentSession?.chatId);
      setState(() {
        currentSession?.memberNumber = result["joinNum"];
        currentSession?.name = result["name"];
        currentSession?.des = result["des"];
        currentSession?.backImg = result["backImg"];
        currentSession?.groupMaster = result["owner"];
        if(!TextUtils.isEmpty(result["avatar"])){
          currentSession?.avatar = result["avatar"];
        }
        currentSession?.event = 2;
      });
      WebSocketManager.sendSessionNotification(currentSession);
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }

}





