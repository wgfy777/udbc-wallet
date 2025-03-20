import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/contact.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/bottom_sheet.dart';
import '../common/message_manager.dart';
import '../common/style/common_style.dart';
import '../models/message.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_button.dart';
import '../widgets/smart_text_field.dart';


class ContactInfoScreen extends StatefulWidget {

  ContactInfoScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _ContactInfoScreenState();

}

class _ContactInfoScreenState extends State<ContactInfoScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  Contact? _contact;
  Session? _session;
  List<String?> momentImages = [];

  @override
  void initState() {
    _contact = widget.arguments?["contact"];
    getSession();
    getMoments();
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
        ).init(context),
        backgroundColor: ColorStyle.editTextBackgroundColor,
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
                  color: ColorStyle.white,
                  margin: EdgeInsets.only(bottom: 15),
                  padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                  child: Row(
                    children: [
                      ClipRRect(
                        child: ContactAvatar(_contact),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      Container(width: 15,),
                      Expanded(
                          child: Column(
                            children: [
                              Text("${_contact?.nickname}",style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                              Container(height: 5,),
                              Text(TextUtils.simplifyAddress(_contact?.address),style: Constant.subText,),
                            ],
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                          )
                      ),
                      


                    ],
                  ),
                ),

                // TabItem(title: LanguageLocalizations.of(context).moments,
                //     icon: Image.asset("images/icon_moments.png"),
                //     leftSubWidget: momentPreviews(),
                //     height: 70,
                //     onTap: (){
                //   Navigator.of(context).pushNamed("moments_of_user",arguments: {"contact":_contact});
                // }),


                if(_session == null && _contact?.address != Global.profile.currentAccount?.address) GestureDetector(
                  child: Container(
                    margin: EdgeInsets.only(top: 15),
                    height: 50,
                    width: double.infinity,
                    color: ColorStyle.white,
                    alignment: Alignment.center,
                    child: Text(LanguageLocalizations.of(context).add_friend,style: TextStyle(color: ColorStyle.red),),
                  ),
                  onTap: () async {
                    await Navigator.of(context).pushNamed("search_friend",arguments: {"text":_contact?.address});
                  },
                ),


                if(_session != null && _contact?.address != Global.profile.currentAccount?.address) Container(
                  height: 50,
                  margin: EdgeInsets.only(top: 15),
                  width: double.infinity,
                  color: ColorStyle.white,
                  child: SmartButton(
                    child: Text(LanguageLocalizations.of(context).chat,),
                    onPressed:  (){
                      Navigator.pushNamedAndRemoveUntil(
                          context,
                          'session',
                          ModalRoute.withName('/'),arguments:  {"session":_session}
                      );
                    } ,
                  ),
                ),


              ],
            ),
          ),
        )
    );

  }

  void getSession() async {
    var list = await DBManager.getSessions(Global.profile.currentAccount?.address);
    list?.forEach((element) {
      if(element is String){
        Session session = Session.fromJson(jsonDecode(element));
        if(session.contact == _contact?.address){
          setState(() {
            _session = session;
          });
        }
      }
    });
  }


  Widget momentPreviews(){
    int index = 0;
    return Row(
      children: momentImages.map((e) {
        if(index > 3) return Container();
        index++;
        return Container(
          margin: EdgeInsets.only(right: 5),
          child: CachedNetworkImage(
            width: 36,
            height: 36,
            imageUrl: e!,
            fit: BoxFit.cover,
            placeholder: (context, url) => Icon(Icons.image),
            errorWidget: (context, url, error) => Icon(Icons.image),
          ),
        );
      }).toList(),
    );
  }


  Future<void> getMoments() async {

    try{
      var result = await Api(context).friendCircleOfUser(address: Global.profile.currentAccount?.address,
        userAddress: _contact?.address,
        pageNum: 1,
      );

      result?.list?.forEach((element) {
        element?.imageList?.forEach((element) {
          momentImages.add(element);
        });
      });
      setState(() {

      });
    }catch(e){
      print(e);
    }

  }
}




