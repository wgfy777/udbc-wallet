import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/widget.dart';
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
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupEditNameScreen extends StatefulWidget {

  SessionGroupEditNameScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupEditNameScreenState();

}

class _SessionGroupEditNameScreenState extends State<SessionGroupEditNameScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  late TextEditingController _nameController;

  bool? refresh;
  Session? session;

  @override
  void initState() {
    _nameController = TextEditingController();
    session = widget.arguments?["session"];
    _nameController.text = session!.name!;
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
            title: LanguageLocalizations.of(context).edit_info,
            returnValue: refresh,
            actions: [
              GestureDetector(
                child: Container(
                  child: Text(LanguageLocalizations.of(context).save,),
                  height: double.infinity,
                  alignment: Alignment.center,
                  color: ColorStyle.pageBackgroundColor,
                  padding: EdgeInsets.only(left: 15,right: 15),
                ),
                onTap: () async {
                  FocusScope.of(context).requestFocus(_blankNode);
                  if(session?.groupMaster != Global.profile.currentAccount?.address && (session?.groupAdmins?.toString().contains(Global.profile.currentAccount!.address!) == false)){
                    showError(context, LanguageLocalizations.of(context).only_owner_modify_name);
                    return;
                  }
                  if(TextUtils.isEmpty(_nameController.text)){
                    showError(context, LanguageLocalizations.of(context).group_name_cannot_empty);
                    return;
                  }
                  try{
                    showLoading(context);
                    await Api(context).chatGroupUpdate(Global.profile.currentAccount?.address, session?.chatId,name: _nameController.text);
                    session?.name = _nameController.text;
                    await DBManager.saveSessionObject(session!);
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(true);
                  }catch(e){
                    Navigator.of(context).pop();
                    print(e);
                  }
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
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                Container(height: 30,),

                ClipRRect(
                  child: Container(
                    width: 80,
                    height: 80,
                    child: SessionAvatar(session,width: 80,height: 80,fontSize: 30),
                  ),
                  borderRadius: BorderRadius.circular(5),
                ),

                Container(height: 30,),
                Container(
                  padding: EdgeInsets.all(15),
                  child: SmartTextField(
                    controller: _nameController,
                    title: LanguageLocalizations.of(context).mingzi,
                    onChanged: (value){
                      setState(() {

                      });
                    },
                  ),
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


