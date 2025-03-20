import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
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


class SelectContactView extends StatefulWidget {

  final ValueChanged<List<Session?>?>? onSelect;
  final int? mixCount;
  final int? maxCount;
  final String? buttonText;
  final bool? isAddressShow;

  SelectContactView({
    Key? key,
    this.onSelect,
    this.maxCount = 1,
    this.buttonText,
    this.mixCount = 1,
    this.isAddressShow = false
  }) : super(key: key);

  @override
  State createState() => _SelectContactViewState();

}

class _SelectContactViewState extends State<SelectContactView> {

  List<Session> sessions = [];
  List<Session> searchSessions = [];
  List<Session> selectedSessions = [];



  @override
  void initState() {
    super.initState();
    getSessions();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorStyle.cardBackgroundColor,
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(
        children: [

          Container(
            padding: EdgeInsets.all(15),
            child: Stack(
              children: [

                Align(
                  child: Text(LanguageLocalizations.of(context).select_friends),
                  alignment: Alignment.center,
                ),

                Align(
                  child: GestureDetector(
                    child: Icon(Icons.clear,color: ColorHolder.icon,),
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
            color: ColorStyle.cardBackgroundColor,
            child: Container(
              margin: EdgeInsets.only(left: 15,right: 15,top: 10,bottom: 10),
              padding: EdgeInsets.only(left: 15,right: 15),
              decoration: BoxDecoration(
                  color: ColorHolder.editTextBackground,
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
                        onChanged: (text){
                          if(text == null || text.length == 0){
                            searchSessions.clear();
                            setState(() {
                              searchSessions.addAll(sessions);
                            });
                            return;
                          }
                          List<Session> arr = [];
                          for(int i = 0; i<sessions.length; i++ ){
                            if(sessions?[i].contact?.indexOf(text) != -1){
                              arr.add(sessions![i]);
                            }else if(sessions?[i].name?.indexOf(text) != -1){
                              arr.add(sessions![i]);
                            }
                          }
                          searchSessions.clear();
                          setState(() {
                            searchSessions = arr;
                          });
                        },
                      )
                  )
                ],
              ),
            ),
          ),

          searchSessions.length > 0 ? Expanded(
              child: ListView.builder(
                itemCount: searchSessions.length,
                itemBuilder: (context,index){
                  Session session = searchSessions[index];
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
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(session.name ?? "",style: TextStyle(color: ColorHolder.black),maxLines: 1,overflow: TextOverflow.ellipsis,),
                                        Text(session.getLastLoginTime(context) ?? "",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                      ],
                                    ),
                                    Expanded(child: Container()),
                                    // widget.isAddressShow ? Text(TextUtils.simplifyAddress(session.contact),style: Constant.subText,) :
                                    Text(session.contact.toString(),style: Constant.subText,),

                                  ],
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                ),
                              )
                          ),

                          if(widget.maxCount != 1) Container(width: 10,),
                          if(selectedSessions.contains(session) && widget.maxCount != 1) Image.asset("icon_selected.png".getAsset()),
                          if(!selectedSessions.contains(session) && widget.maxCount != 1) Image.asset("icon_select.png".getAsset())
                        ],
                      ),
                    ),
                    onTap: (){
                      if(widget.maxCount == 1){
                        selectedSessions.add(session);
                        widget.onSelect!(selectedSessions);
                        Navigator.of(context).pop();
                        return;
                      }

                      if(selectedSessions.contains(session)){
                        selectedSessions.remove(session);
                      }else{

                        if(selectedSessions.length < widget.maxCount!){
                          selectedSessions.add(session);
                        }

                      }
                      setState(() {});
                    },
                  );
                },
              )
          ) : Expanded(
            child: Container(
              padding: EdgeInsets.only(top: 100,bottom: 80),
              child: Column(
                children: [
                  Image.asset('images/img_no_data.png',width: 100,height: 100,),
                  SizedBox(height: 30,),
                  Text(LanguageLocalizations.of(context).none_data,style: TextStyle(color: ColorStyle.subTextColor),)
                ],
              ),
            ),
          ),





          if(widget.maxCount != 1) Container(
            width: double.infinity,
            height: 50,
            margin: EdgeInsets.all(15),
            child: MainButton(LanguageLocalizations.of(context).confirm,onTap: selectedSessions.length >= widget.mixCount! ? () {
              Navigator.of(context).pop();
              if(widget.onSelect != null){
                widget.onSelect!(selectedSessions);
              }
            } : null,borderRadius: BorderRadius.circular(50)),
          ),


        ],
      ),
    );

  }


  Future<void> getSessions() async {
    sessions.clear();
    List<Object?>? list = await DBManager.getSessions(Global.profile.currentAccount!.address!);
    list?.forEach((element) async {
      if(element is String){
        Session session = Session.fromJson(jsonDecode(element));
        session.createColor();
        if(session.type == 2){
          sessions.add(session);
          sessions.sort((a, b) => a.time!.compareTo(b.time!));
          print(sessions.length);
          setState(() {});
        }
      }
    });
    searchSessions.clear();
    searchSessions.addAll(sessions);
  }

}
