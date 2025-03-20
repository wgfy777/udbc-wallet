import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/contact.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

import '../common/bottom_sheet.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/moment.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/smart_text_field.dart';


class MomentVisibilityScreen extends StatefulWidget {

  MomentVisibilityScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _MomentVisibilityScreenState();

}

class _MomentVisibilityScreenState extends State<MomentVisibilityScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  int? visibility;
  var selectedIndex = 0;
  List<Session?>? visibilityContacts = [];
  List<Session?>? notVisibilityContacts = [];
  var returnValue = {};
  bool? modify = false;

  @override
  void initState() {
    super.initState();
    visibility = widget.arguments?["visibility"];
    var contacts = widget.arguments?["contacts"];
    modify = widget.arguments?["modify"];
    if(modify == null){
      modify = false;
    }
    if(visibility != null){
      selectedIndex = visibility as int;
    }
    if(contacts != null){
      if(visibility == 2){
        visibilityContacts = contacts;
      }
      if(visibility == 3){
        notVisibilityContacts = contacts;
      }
    }
    returnValue["contacts"] = contacts;
    returnValue["visibility"] = selectedIndex;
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
          title: LanguageLocalizations.of(context).who_can_view,
          actions: [
            Container(
              padding: EdgeInsets.all(10),
              child: SmartButton(
                text: modify == true ? LanguageLocalizations.of(context).modify:LanguageLocalizations.of(context).done,
                backgroundColor: ColorStyle.themeColor,
                textColor: ColorStyle.white,
                radius: 10,
                onPressed: (){
                  Navigator.of(context).pop(returnValue);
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
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                  createItem(index: 0,title: LanguageLocalizations.of(context).public,subTitle: LanguageLocalizations.of(context).all_friends_visible),
                  createItem(index: 1,title: LanguageLocalizations.of(context).private,subTitle: LanguageLocalizations.of(context).self_visible),
                  createItem(index: 2,title: LanguageLocalizations.of(context).partially_visible,subTitle: LanguageLocalizations.of(context).selected_friends_visible),
                  createItem(index: 3,title: LanguageLocalizations.of(context).not_show_anyone,subTitle: LanguageLocalizations.of(context).selected_friends_not_visible),
              ],
            ),
          ),
        )
    );

  }

  Widget createItem({int? index,String? title,String? subTitle}){

    var selectedSessions = index == 2 ? visibilityContacts : notVisibilityContacts;
    return GestureDetector(
      child: Container(
        height: 60,
        color: ColorStyle.white,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 20,
              height: 20,
              padding: EdgeInsets.all(2),
              decoration: BoxDecoration(
                  border: Border.all(color: selectedIndex == index ? ColorStyle.themeColor : ColorStyle.mainTextColor,width: 1),
                  borderRadius: BorderRadius.circular(30)
              ),
              child: Container(
                child: Container(
                  decoration: BoxDecoration(
                      color: selectedIndex == index ? ColorStyle.themeColor : ColorStyle.white,
                      borderRadius: BorderRadius.circular(30)
                  ),
                ),
              ),
            ),
            Container(width: 10,),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title ?? ""),
                Text(subTitle ?? "",style: Constant.subText,),
              ],
            ),
            Expanded(child: Container()),
            if(selectedIndex == index) Container(
              height: 30,
              width: 100,
              alignment: Alignment.centerRight,
              child: Stack(
                children: selectedSessions!= null ? selectedSessions!.map((e) {
                  var item = e;
                  if(selectedSessions!.indexOf(e) > 4)return Container();
                  return Positioned(
                      right: selectedSessions!.indexOf(e)  * 15,
                      child: SessionAvatar(item,width: 30,height: 30)
                  );
                }).toList() : [],
              ),
            )
          ],
        ),
      ),
      onTap: () async {
        setState(() {
          selectedIndex = index ?? 0;
          returnValue["visibility"] = selectedIndex;
        });
        if(index == 2){
          var result = await Navigator.of(context).pushNamed("select_contact_page",arguments: {"selectedContacts":selectedSessions});
          setState(() {
            visibilityContacts = result as List<Session?>?;
            returnValue["contacts"] = visibilityContacts;
          });
        }
        if(index == 3){
          var result = await Navigator.of(context).pushNamed("select_contact_page",arguments: {"selectedContacts":selectedSessions});
          setState(() {
            notVisibilityContacts = result as List<Session?>?;
            returnValue["contacts"] = notVisibilityContacts;
          });
        }
      },
    );
  }


  Future<void> getMoments() async {

  }


}
