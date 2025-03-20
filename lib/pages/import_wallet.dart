import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/pages/import_wallet_mnemonic_first.dart';
import 'package:FlutterProject/pages/import_wallet_private_key_first.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';

import 'package:local_auth/local_auth.dart';
import 'package:uuid/uuid.dart';

import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/web3_wallet.dart';
import '../models/account.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';
import 'import_wallet_mnemonic.dart';
import 'import_wallet_private_key.dart';


class ImportWalletScreen extends StatefulWidget {


  @override
  State createState() => new _ImportWalletScreenState();

}

class _ImportWalletScreenState extends State<ImportWalletScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  TextEditingController wordsController = TextEditingController();
  SwiperController _pageSwiperController = SwiperController();
  bool _accept = false;

  bool isMnemonic = true;
  int tabIndex = 0;
  String? mnemonic;
  String? privateKey;
  String? walletName;
  String? password;
  String? passwordAgain;

  var tabList = [];

  var pages = [
    ImportWalletMnemonicScreen(),
    ImportWalletPrivateKeyScreen(),
  ];



  final LocalAuthentication auth = LocalAuthentication();
  bool useBiometrics = false;
  bool canAuthenticate = false;

  @override
  void initState() {
    super.initState();
    checkSupport();
    if(Global.hideScreen){
      Future.delayed(Duration(milliseconds: 1000),(){
        FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
      });
    }

  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if(Global.hideScreen){
      FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
    }
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    if(tabList.isEmpty){
      tabList.add(LanguageLocalizations.of(context).mnemonic);
      tabList.add(LanguageLocalizations.of(context).private_key);
    }
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).import_wallet,
          actions: [
            // GestureDetector(
            //   child: Image.asset("images/icon_scan.png",color: ColorHolder.icon,),
            //   onTap: () async {
            //     var result = await Navigator.of(context).pushNamed("scan");
            //     if(result != null){
            //       setState(() {
            //         if(isMnemonic){
            //           var page = pages[tabIndex];
            //           (page as ImportWalletMnemonicFirstScreen).setText(result as String);
            //         }else{
            //           var page = pages[tabIndex];
            //           (page as ImportWalletPrivateKeyFirstScreen).setText(result as String);
            //         }
            //       });
            //     }
            //   },
            // )
          ]
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(3),
                    decoration: BoxDecoration(
                        color: ColorHolder.card,
                        borderRadius: BorderRadius.circular(50)
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: tabList.map((e) {
                        return GestureDetector(
                          child: Container(
                            padding: EdgeInsets.fromLTRB(15, 6, 15, 6),
                            alignment: Alignment.bottomCenter,
                            decoration: BoxDecoration(
                                color: tabList.indexOf(e) == tabIndex ? ColorHolder.buttonWhite : ColorHolder.card,
                                borderRadius: BorderRadius.circular(50)
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ShaderMask(
                                  child: Text(e ?? "",style: TextStyle(fontSize: 14),),
                                  shaderCallback: (Rect bounds) {
                                    return LinearGradient(
                                      colors: tabList.indexOf(e) == tabIndex ? ColorStyle.buttonBackgroundColors : [ColorHolder.text,ColorHolder.text],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ).createShader(bounds);
                                  },
                                  blendMode: BlendMode.srcIn,
                                ),
                              ],
                            ),
                          ),
                          onTap: (){
                            setState(() {
                              tabIndex = tabList.indexOf(e);
                              isMnemonic = e == LanguageLocalizations.of(context).mnemonic;
                              _pageSwiperController.move(tabIndex);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    margin: EdgeInsets.only(left: 15,right: 15),
                  )
                ],
              ),


              Expanded(
                  child: Swiper(
                    controller: _pageSwiperController,
                    itemCount: pages.length,
                    onIndexChanged: (index){
                      setState(() {
                        tabIndex = index;
                      });
                    },
                    autoplay: false,
                    loop: false,
                    itemBuilder: (BuildContext context,int index){
                      return pages[index];
                    },
                  )
              )



            ],
          ),
        )
    );

  }


  void checkSupport() async {
    final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
    if(canAuthenticateWithBiometrics){
      canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();
      setState(() {
        canAuthenticate = canAuthenticate;
      });
    }
  }


}
