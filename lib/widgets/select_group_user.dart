import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:random_avatar/random_avatar.dart';

import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../models/network.dart';
import '../models/session.dart';


class SelectGroupUserView extends StatefulWidget {

  final ValueChanged<List<dynamic>?>? onSelect;
  final int? mixCount;
  final int? maxCount;
  final String? buttonText;
  final List<dynamic>? users;
  final List<dynamic>? selectedUsers;

  SelectGroupUserView({
    Key? key,
    this.onSelect,
    this.maxCount = 1,
    this.buttonText,
    this.mixCount = 1,
    this.users,
    this.selectedUsers,
  }) : super(key: key);

  @override
  State createState() => _SelectGroupUserViewState();

}

class _SelectGroupUserViewState extends State<SelectGroupUserView> {

  List<dynamic> users = [];
  Map<String,List<dynamic>> userGroups = {};
  List<dynamic> selectedUsers = [];
  String? searchText;


  @override
  void initState() {
    users = widget.users ?? [];
    widget.selectedUsers?.forEach((element1) {
      users.forEach((element2) {
        if(element1["address"] == element2["address"] ){
          selectedUsers.add(element2);
        }
      });
    });
    var keys = ["A","B","C","D","E","F","G","H","I","J","K","L","N","M","O","P","Q","R","S","T","U","V","W","X","Y","Z","#"];
    var newUsers = [];
    keys.forEach((element) {
      newUsers = [];
      users.forEach((element) {

      });
    });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorStyle.white,
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(
        children: [

          Container(
            padding: EdgeInsets.all(15),
            child: Stack(
              children: [

                Align(
                  child: Text(LanguageLocalizations.of(context).select_member),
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
          Container(height: 5,),

          Container(height: 1,color: ColorStyle.lineColor,),

          Container(height: 5,),

          Container(
            child: Container(
              margin: EdgeInsets.only(left: 15,right: 15,top: 10,bottom: 10),
              padding: EdgeInsets.only(left: 15,right: 15),
              decoration: BoxDecoration(
                  color: ColorStyle.cardBackgroundColor,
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
                itemCount: users.length,
                itemBuilder: (context,index){
                  dynamic user = users[index];
                  if(!TextUtils.isEmpty(searchText)){
                    if(!jsonEncode(user).toLowerCase().contains(searchText!.toLowerCase())){
                      return Container();
                    }
                  }
                  return GestureDetector(
                    child: Container(
                      height: 80,
                      padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(width: 1,color: ColorStyle.lineColor))
                      ),
                      child: Row(
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if(user["avatar"].startsWith("http") == true) ClipRRect(
                                child: CachedNetworkImage(
                                  width: 50,
                                  height: 50,
                                  imageUrl: "${user["avatar"]}",
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Icon(Icons.image),
                                  errorWidget: (context, url, error) => Icon(Icons.image),
                                ),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              if(TextUtils.isEmpty(user["avatar"]) == false && user["avatar"].startsWith("http") == false) ClipRRect(
                                child: Image.asset(
                                  "images/avatar/Number=${user["avatar"]}.png",
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                ),
                                borderRadius: BorderRadius.circular(50),
                              ),
                              if(TextUtils.isEmpty(user["avatar"]) && user["avatar"].startsWith("http") == false) ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: RandomAvatar(user["address"], height: 50, width: 50),
                              ),
                            ],
                          ),
                          Container(width: 15,),
                          Expanded(
                              child: Container(
                                padding: EdgeInsets.fromLTRB(0, 15, 15, 15),
                                child: Column(
                                  children: [
                                    Text(user["nickName"] ?? "",style: Constant.boldText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                                    Expanded(child: Container()),
                                    Text(TextUtils.simplifyAddress(user["address"]),style: Constant.subText,),
                                  ],
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                ),
                              )
                          ),

                          Container(width: 10,),
                          if(selectedUsers.contains(user)) RadioButton(true),
                          if(!selectedUsers.contains(user)) RadioButton(false)
                        ],
                      ),
                    ),
                    onTap: (){
                      if(selectedUsers.contains(user)){
                        selectedUsers.remove(user);
                      }else{

                        if(selectedUsers.length < widget.maxCount!){
                          selectedUsers.add(user);
                        }

                      }
                      setState(() {});
                    },
                  );
                },
              )
          ),


          Container(
            width: double.infinity,
            height: 50,
            margin: EdgeInsets.all(Constant.pagePadding),
            child: MainButton(LanguageLocalizations.of(context).confirm,onTap: selectedUsers.length >= widget.mixCount! ? () {
              Navigator.of(context).pop();
              if(widget.onSelect != null){
                widget.onSelect!(selectedUsers);
              }
            } : null,borderRadius: BorderRadius.circular(50)),
          ),




        ],
      ),
    );

  }


}
