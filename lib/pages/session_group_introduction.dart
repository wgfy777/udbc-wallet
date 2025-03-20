import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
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
import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupIntroductionScreen extends StatefulWidget {

  SessionGroupIntroductionScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupIntroductionScreenState();

}

class _SessionGroupIntroductionScreenState extends State<SessionGroupIntroductionScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool? refresh;

  @override
  void initState() {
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
          title: LanguageLocalizations.of(context).chat_info,
          returnValue: refresh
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
                  height: 90,
                  color: ColorStyle.cardBackgroundColor,
                  margin: EdgeInsets.only(bottom: 15),
                  padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                  child: Row(
                    children: [
                      ClipRRect(
                        child: Container(
                          width: 60,
                          height: 60,
                          child: CachedNetworkImage(
                            fit: BoxFit.cover,
                            imageUrl: "",
                            placeholder: (context, url) => Icon(Icons.image),
                            errorWidget: (context, url, error) => Icon(Icons.image),
                          ),
                          color: ColorStyle.gray,
                        ),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      Container(width: 15,),
                      Expanded(
                          child: Column(
                            children: [
                              Text("名称",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                              Container(height: 5,),
                              Text("0x193...84884",style: Constant.subText,),
                            ],
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                          )
                      ),


                    ],
                  ),
                ),

                Container(
                  padding: EdgeInsets.only(left: 15,right: 15),
                  color: ColorStyle.white,
                  child: SwitchTabItem(title: LanguageLocalizations.of(context).topping, onCharged: (value){

                  }),
                ),
                Container(
                  padding: EdgeInsets.only(left: 15),
                  margin: EdgeInsets.only(bottom: 15,top: 15),
                  color: ColorStyle.white,
                  child: Column(
                    children: [
                      Container(
                        child: TabItem(title: LanguageLocalizations.of(context).share_card,onTap: (){

                        },),
                        margin: EdgeInsets.only(right: 15),
                      ),
                      Container(height: 1,color: ColorStyle.lineColor,margin: EdgeInsets.only(left: 15),),

                      Container(
                        child: TabItem(title: LanguageLocalizations.of(context).clear_chat_record,onTap: (){
                          showConfirmDialog(context, LanguageLocalizations.of(context).sure_clear_chat_record,callback: (){
                            DBManager.removeContactMessages(Global.profile.currentAccount!.address!, 1);
                            setState(() {
                              refresh = true;
                            });
                          });
                        },),
                        margin: EdgeInsets.only(right: 15),
                      ),
                      Container(height: 1,color: ColorStyle.lineColor,margin: EdgeInsets.only(left: 15),),

                      Container(
                        child: TabItem(title: LanguageLocalizations.of(context).auto_clear,
                          rightSubTitle: "3天",
                          onTap: (){

                        },),
                        margin: EdgeInsets.only(right: 15),
                      ),
                    ],
                  ),
                ),


                GestureDetector(
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    color: ColorStyle.white,
                    alignment: Alignment.center,
                    child: Text(LanguageLocalizations.of(context).delete_session,style: TextStyle(color: ColorStyle.red),),
                  ),
                  onTap: (){

                  },
                )



              ],
            ),
          ),
        )
    );

  }


}


void showSelectCountry(context, ValueChanged<dynamic> onValue){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return ClipRRect(
          borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
          child: Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.8,
            color: ColorStyle.colorF5F5F5,
            child: Column(
              children: [
                
              ],
            ),
          ),
        );
      }, context: context);
}


