
import 'dart:convert';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:random_avatar/random_avatar.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';


class ChatGroupAvatar extends StatefulWidget {

  final Session? session;
  final double? width;
  final double? height;

  ChatGroupAvatar({
    Key? key,
    @required this.session,
    this.width = 60,
    this.height = 60,
  }) : super(key: key);

  @override
  State createState() => _ChatGroupAvatarState();

}

class _ChatGroupAvatarState extends State<ChatGroupAvatar>{


  List<dynamic> _userList = [];

  @override
  void initState() {
    getUserInfoList();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant ChatGroupAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build (BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      color:ColorStyle.lineColor,
      padding: EdgeInsets.all(4),
      alignment: Alignment.center,
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2
        ),
        itemCount: (_userList.length > 9 ? 9 : _userList.length) ,
        padding: EdgeInsets.zero,
        itemBuilder: (context,index){
          dynamic item = _userList[index];
          return Container(
            width: double.infinity,
            height: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                if(TextUtils.isEmpty(item["avatar"]) == false && item["avatar"].startsWith("http") == true) Expanded(
                    child: ClipRRect(
                      child: CachedNetworkImage(
                        imageUrl: "${item["avatar"]}",
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        fadeInDuration: Duration(milliseconds: 250),
                        fadeOutDuration: Duration(milliseconds: 250),
                        placeholder: (context, url) => Container(color: ColorStyle.gray,),
                        errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
                      ),
                      borderRadius: BorderRadius.circular(50),
                    )
                ),
                if(TextUtils.isEmpty(item["avatar"]) == false && item["avatar"].startsWith("http") == false) Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: ClipRRect(
                        child: Image.asset(
                          "images/avatar/Number=${item["avatar"]}.png",
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        borderRadius: BorderRadius.circular(50),
                      ),
                    )
                ),
                if(TextUtils.isEmpty(item["avatar"]) == true && item["avatar"].startsWith("http") == false) Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: RandomAvatar(item["address"]),
                    )
                ),
              ],
            ),
          );
        },
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
      ),
    );

  }

  void getUserInfoList() async {
    print("getUserInfoList ${widget.session?.name}");
    var result = await DBManager.getGroupAllContact("${Global.profile.currentAccount!.address! + widget.session!.chatId.toString()}", Global.profile.currentAccount!.address!);
    if(result != null){
      _userList = jsonDecode(result);
    }
    if(_userList.length > 0 && (widget.session?.memberNumber == _userList.length || _userList.length > 9)){
      setState(() {
        _userList = _userList;
      });
    }else{
      List userList = await Api(context).chatGroupUserList(Global.profile.currentAccount?.address, widget.session?.chatId);
      await DBManager.saveGroupAllContact("${Global.profile.currentAccount!.address! + widget.session!.chatId.toString()}", userList, Global.profile.currentAccount!.address!);
      setState(() {
        _userList = userList;
      });
    }
  }




}
