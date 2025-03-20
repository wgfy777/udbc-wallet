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
import '../models/message.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupUserListScreen extends StatefulWidget {

  SessionGroupUserListScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupUserListScreenState();

}

class _SessionGroupUserListScreenState extends State<SessionGroupUserListScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;
  String? searchText;
  Session? currentSession;
  bool? prohibition;

  List<dynamic> userList = [];
  List<dynamic> selectedUserList = [];

  @override
  void initState() {
    currentSession = widget.arguments?["session"];
    userList = widget.arguments?["userList"];
    userList.forEach((element) {
      element["mute"] = element["muteFlag"] == 1;
    });
    prohibition = widget.arguments?["prohibition"];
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
            title: getTitle(),
            returnValue: refresh,
            actions: [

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
                  color: ColorStyle.pageBackgroundColor,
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
                        if(prohibition == true){
                          if(item["address"] == Global.profile.currentAccount?.address){
                            return Container();
                          }
                        }
                        if(!TextUtils.isEmpty(searchText)){
                          if(!item["address"].contains(searchText!) && !item["nickName"].contains(searchText!) ){
                            return Container();
                          }
                        }
                        return Material(
                          color: ColorStyle.cardBackgroundColor,
                          child: InkWell(
                            onTap: (){
                              // var info = {};
                              // info["name"] = item["nickName"];
                              // info["avatar"] = item["avatar"];
                              // info["avatarBytes"] = item["avatarBytes"];
                              // info["address"] = item["address"];
                              // info["chatType"] = 2;
                              // info["isJoin"] = 0;
                              // info["chatId"] = null;
                              // addFriend(context, info);
                              Message message = Message();
                              message.from = item["address"];
                              message.fromName = item["nickName"];
                              message.avatar = item["address"];
                              // message.avatarBytes = item["avatarBytes"];
                              Navigator.of(context).pushNamed("session_group_user_info",arguments: {"session":currentSession,"message":message});
                            },
                            child: Container(
                              height: 70,
                              padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                              decoration: BoxDecoration(
                                  border: Border(bottom: BorderSide(width: 1,color: ColorStyle.lineColor))
                              ),
                              child: Row(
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
                                    borderRadius: BorderRadius.circular(5),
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
                                  Container(width: 15,),
                                  Expanded(
                                      child: Container(
                                        padding: EdgeInsets.fromLTRB(0, 15, 15, 15),
                                        child: Column(
                                          children: [
                                            Text(item["userRemark"] ?? item["nickName"],style: Constant.boldText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                                            Expanded(child: Container()),
                                            Text(TextUtils.simplifyAddress2(item['address']),style: Constant.subText,),

                                          ],
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                        ),
                                      )
                                  ),

                                  getRightView(item),

                                  // if(selectedUserList.contains(item)) Container(
                                  //   width: 26,
                                  //   height: 26,
                                  //   decoration: BoxDecoration(
                                  //       color: ColorStyle.white,
                                  //       borderRadius: BorderRadius.circular(50),
                                  //       border: Border.all(width: 2,color: ColorStyle.themeColor)
                                  //   ),
                                  //   child: Container(
                                  //     decoration: BoxDecoration(
                                  //         color: ColorStyle.themeColor,
                                  //         borderRadius: BorderRadius.circular(50)
                                  //     ),
                                  //   ),
                                  //   padding: EdgeInsets.all(2),
                                  // ),
                                  // if(!selectedUserList.contains(item)) Container(
                                  //   width: 26,
                                  //   height: 26,
                                  //   decoration: BoxDecoration(
                                  //       color: ColorStyle.white,
                                  //       borderRadius: BorderRadius.circular(50),
                                  //       border: Border.all(width: 2,color: ColorStyle.gray)
                                  //   ),
                                  // )
                                ],
                              ),
                            ),
                          ),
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

  String getTitle(){
    if(prohibition == true){
      return LanguageLocalizations.of(context).ban_speak;
    }
    return LanguageLocalizations.of(context).all_member;
  }

  Widget getRightView(var item){
    if(prohibition == true){
      return Switch(
          activeColor: ColorStyle.themeLightColor,
          inactiveThumbColor: ColorStyle.themeLightColor,
          value: item["mute"],
          onChanged: (value) async {
            try{
              var mute;
              if(item["muteFlag"] == 1){
                mute = 0;
              }else{
                mute = 1;
              }
              showLoading(context);
              await Api(context).groupUserMute(Global.profile.currentAccount?.address, item["address"], currentSession?.chatId, mute.toString());
              Navigator.of(context).pop();
              setState(() {
                item["mute"] = !item["mute"];
                item["muteFlag"] = mute;
              });
            }catch(e){
              print(e);
              Navigator.of(context).pop();
            }
          }
      );
    }
    return Text(getLastLoginTime(context,DateTime.parse(item["loginDate"]).millisecondsSinceEpoch) ?? "",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),);
  }

  void setMute(var item) async {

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
      await Api().chatGroupUserDel(Global.profile.currentAccount?.address, currentSession?.chatId, list);
      for(int i = userList.length -1;i > 0;i--){
        if(selectedUserList.contains(userList[i])){
          userList.removeAt(i);
        }
      }
      setState(() {
        userList = userList;
      });
      refresh = true;
      selectedUserList.clear();
      Navigator.of(context).pop();
      Navigator.of(context).pop(true);
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }

}





