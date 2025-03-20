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

import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_button.dart';


class SelectContactPageScreen extends StatefulWidget {

  SelectContactPageScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => _SelectContactPageScreenState();

}

class _SelectContactPageScreenState extends State<SelectContactPageScreen> {

  FocusNode _blankNode = FocusNode();
  List<Session> sessions = [];
  List<Session?> selectedSessions = [];




  @override
  void initState() {
    super.initState();
    var selectedContacts = widget.arguments?["selectedContacts"];
    if(selectedContacts != null){
      selectedSessions = selectedContacts;
    }
    getSessions();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return new Scaffold(
        appBar: Appbar(
            title: LanguageLocalizations.of(context).select_friends,
            returnValue: selectedSessions,
            actions: [
              Container(
                padding: EdgeInsets.all(10),
                child: SmartButton(
                  text: LanguageLocalizations.of(context).select+"(${selectedSessions.length})",
                  backgroundColor: ColorStyle.themeColor,
                  textColor: ColorStyle.white,
                  radius: 10,
                  onPressed: (){
                    Navigator.of(context).pop(selectedSessions);
                  },
                ),
              )
            ]
        ).init(context),
        backgroundColor: ColorStyle.white,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            color: ColorStyle.white,
            child: Column(
              children: [


                Container(
                  color: ColorStyle.white,
                  child: Container(
                    margin: EdgeInsets.only(left: 15,right: 15,top: 10,bottom: 10),
                    padding: EdgeInsets.only(left: 15,right: 15),
                    decoration: BoxDecoration(
                        color: ColorStyle.editBackgroundColor,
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
                            )
                        )
                      ],
                    ),
                  ),
                ),

                Expanded(
                    child: ListView.builder(
                      itemCount: sessions.length,
                      itemBuilder: (context,index){
                        Session session = sessions[index];
                        return GestureDetector(
                          child: Container(
                            height: 80,
                            padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                            decoration: BoxDecoration(
                                border: Border(bottom: BorderSide(width: 1,color: ColorStyle.lineColor))
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  child: Container(
                                    child: SessionAvatar(session,width: 50,height: 50,radius: 10),
                                    width: 50,
                                    height: 50,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                Container(width: 15,),
                                Expanded(
                                    child: Container(
                                      padding: EdgeInsets.fromLTRB(0, 15, 15, 15),
                                      child: Column(
                                        children: [
                                          Text(session.name ?? "",style: Constant.boldText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                                          Expanded(child: Container()),
                                          Text(TextUtils.simplifyAddress(session.contact),style: Constant.subText,),
                                        ],
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                      ),
                                    )
                                ),

                                Text(session.getLastLoginTime(context) ?? "",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                Container(width: 10,),
                                if(selectedSessions.contains(session)) Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                      color: ColorStyle.themeColor,
                                      borderRadius: BorderRadius.circular(50),
                                      border: Border.all(width: 2,color: ColorStyle.themeColor)
                                  ),
                                  child: Icon(Icons.done,size: 14,color: ColorStyle.white,),
                                  padding: EdgeInsets.all(2),
                                  alignment: Alignment.center,
                                ),
                                if(!selectedSessions.contains(session)) Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                      color: ColorStyle.white,
                                      borderRadius: BorderRadius.circular(50),
                                      border: Border.all(width: 2,color: ColorStyle.gray)
                                  ),
                                )
                              ],
                            ),
                          ),
                          onTap: (){
                            if(selectedSessions.contains(session)){
                              selectedSessions.remove(session);
                            }else{
                              selectedSessions.add(session);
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


  Future<void> getSessions() async {
    sessions.clear();
    List<Object?>? list = await DBManager.getSessions(Global.profile.currentAccount!.address!);
    List<Session> selectedList = [];
    list?.forEach((element) async {
      if(element is String){
        Session session = Session.fromJson(jsonDecode(element));
        session.createColor();
        if(session.type == 2){
          sessions.add(session);
          selectedSessions.forEach((element) {
            if(session.chatId == element?.chatId){
              selectedList.add(session);
            }
          });
          sessions.sort((a, b) => a.time!.compareTo(b.time!));
          print(sessions.length);
          setState(() {});
        }
      }
    });
    setState(() {
      selectedSessions = selectedList;
    });
  }

}
