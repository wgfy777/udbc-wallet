import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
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


class ImportCreateAccountScreen extends StatefulWidget {


  @override
  State createState() => new _ImportCreateAccountScreenState();

}

class _ImportCreateAccountScreenState extends State<ImportCreateAccountScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();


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
          title: LanguageLocalizations.of(context).create_method,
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
              mainAxisSize: MainAxisSize.min,
              children: [

                createItem("images/icon_wallet_add.png",
                    LanguageLocalizations.of(context).create_wallet,
                    LanguageLocalizations.of(context).synchronize_wallet_to_network,
                    false,
                    () async {
                      var result = await Navigator.of(context).pushNamed("create_wallet_no_password");
                      if (result != null && result == true) {
                        Navigator.of(context).pop(true);
                      }
                    }
                ),

                createItem("images/icon_wallet_wallet.png",
                    LanguageLocalizations.of(context).private_key_import,
                    LanguageLocalizations.of(context).use_mnemonic_or_private_import,
                    false,
                        () async {
                      var result = await Navigator.of(context).pushNamed("import_wallet");
                      if (result != null && result == true) {
                        Navigator.of(context).pop(true);
                      }
                    }
                ),

                createItem("images/icon_wallet_observer.png",
                    LanguageLocalizations.of(context).add_observer_wallet,
                    LanguageLocalizations.of(context).no_import_private_key,
                    false,
                    () async {
                      var result = await Navigator.of(context).pushNamed("import_wallet_observer");
                      if (result != null && result == true) {
                        Navigator.of(context).pop(true);
                      }
                    }
                ),


              ],
            ),
          ),
        )
    );

  }



  Widget createItem(String icon,String title,String subTitle,bool showRecommend,GestureTapCallback onTap){
    return SmartButton(
      onPressed: onTap,
      height: 100,
      child: Container(
        child: Row(
          children: [
            Container(width: 15,),
            Image.asset(icon,width: 30,height: 30,),
            Container(width: 20,),
            Expanded(
                child: Container(
                  child: Row(
                    children: [
                      Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(title,style: TextStyle(fontSize: 16,fontWeight: FontWeight.w400),),
                              Text(subTitle,style: Constant.subText),
                            ],
                          )
                      ),
                      if(showRecommend)Container(
                        padding: EdgeInsets.fromLTRB(6, 3, 6, 3),
                        margin: EdgeInsets.only(right: 10),
                        child: Text(LanguageLocalizations.of(context).recommend,style: TextStyle(fontSize: 10,color: ColorHolder.textWhite),),
                        decoration: BoxDecoration(
                          color: ColorStyle.yellow_dark,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      Image.asset("icon_arrow_right.png".getAsset(),color: ColorHolder.icon,)
                    ],
                  ),
                )
            ),
            Container(width: 10,),
          ],
        ),
      ),
    );
  }





}
