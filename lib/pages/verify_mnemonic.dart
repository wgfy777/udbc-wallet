import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/bitcoin_wallet.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/account.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';
import 'package:bip39/bip39.dart' as bip39;

import '../common/api.dart';
import '../common/db_manager.dart';
import '../common/tron_wallet.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../widgets/appbar.dart';


class VerifyMnemonicScreen extends StatefulWidget {

  VerifyMnemonicScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _VerifyMnemonicScreenState();

}

class _VerifyMnemonicScreenState extends State<VerifyMnemonicScreen> with WidgetsBindingObserver {

  final GlobalKey _key = new GlobalKey();

  var width = 30.0;

  FocusNode _blankNode = FocusNode();

  List<String> mnemonicList = [];
  Map<int,String> mnemonicVerifyMap = {};
  List<int> mnemonicIndexList = [];
  String? mnemonic;

  @override
  void initState() {
    super.initState();
    mnemonic = widget.arguments!["mnemonic"];
    mnemonicList = mnemonic!.split(" ");

    for (var i = 0; i < 3; i++) {
      var index = Random().nextInt(mnemonicList.length - 1) + 1;
      while (mnemonicIndexList.contains(index)) {
        index = Random().nextInt(mnemonicList.length - 1) + 1;
      }
      mnemonicIndexList.add(index);
    }

    mnemonicIndexList.sort((a, b) => a.compareTo(b));

    mnemonicList.sort((a, b) => Random().nextInt(4) - 1);


    mnemonicIndexList.forEach((element) {

    });

    WidgetsBinding.instance.addPostFrameCallback((_){
      setState(() {
        width = _key.currentContext!.size!.width;
      });
    });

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
          title: LanguageLocalizations.of(context).verify_mnemonic,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(LanguageLocalizations.of(context).verify_the_mnemonic,),

                  Container(height: 20,),

                  Container(
                    width: double.infinity,
                    key: _key,
                    child: Wrap(
                      spacing: 15,
                      children: mnemonicIndexList.map((e) {
                        return Container(
                          width: (width - 30) / 3,
                          padding: EdgeInsets.fromLTRB(0, 10, 0, 10),
                          alignment: Alignment.centerLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(sprintf(LanguageLocalizations.of(context).the_one,[e.toString()])),
                              Container(height: 10,),
                              GestureDetector(
                                child: Container(
                                  width: double.infinity,
                                  height: 40,
                                  alignment: Alignment.center,
                                  child: Text((mnemonicVerifyMap[e] ?? ""),),
                                  decoration: BoxDecoration(
                                      color: ColorHolder.card,
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(color: !TextUtils.isEmpty(mnemonicVerifyMap[e]) || (mnemonicIndexList.indexOf(e) > 0 && TextUtils.isEmpty(mnemonicVerifyMap[mnemonicIndexList[mnemonicIndexList.indexOf(e) - 1]])) ? ColorHolder.card : ColorHolder.text,width: Constant.lineHeight)
                                  ),
                                ),
                                onTap: (){
                                  mnemonicVerifyMap.remove(e);
                                  setState(() {
                                    mnemonicVerifyMap = mnemonicVerifyMap;
                                  });
                                },
                              )
                            ],
                          ),
                        );
                      }).toList(),
                    ),

                  ),


                  Container(height: 20,),

                  Container(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 20,
                      children: mnemonicList.map((e) {
                        return GestureDetector(
                          onTap: (){

                            if(mnemonicVerifyMap.toString().contains(e))return;

                            for (var i = 0; i < mnemonicIndexList.length; i++) {
                              if(mnemonicVerifyMap[mnemonicIndexList[i]] == null){
                                mnemonicVerifyMap[mnemonicIndexList[i]] = e;
                                print(e);
                                break;
                              }
                            }

                            setState(() {
                              mnemonicVerifyMap = mnemonicVerifyMap;
                            });
                          },
                          child: Container(
                            width: (width - 60) / 4,
                            padding: EdgeInsets.fromLTRB(0, 10, 0, 10),
                            margin: EdgeInsets.only(bottom: 20),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                color: ColorStyle.pageBackgroundColor,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: ColorStyle.lineColor,width: 1)
                            ),
                            child: Text(e,style: TextStyle(color: mnemonicVerifyMap.toString().contains(e) ? ColorHolder.subText : ColorHolder.text ),),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  Container(height: 40,),

                  Container(
                    width: double.infinity,
                    height: 50,
                    child: MainButton(widget.arguments?["export"] == true ? LanguageLocalizations.of(context).confirm : LanguageLocalizations.of(context).confirm,onTap: mnemonicVerifyMap.length == mnemonicIndexList.length ? () async {
                      checkMnemonic();
                    } : null,borderRadius: BorderRadius.circular(50)),
                  ),


                  // Container(height: 20,),
                  //
                  // Container(
                  //   width: double.infinity,
                  //   height: 50,
                  //   child: CupertinoButton(
                  //       color: ColorStyle.white,
                  //       minSize: double.infinity,
                  //       disabledColor: ColorStyle.white,
                  //       borderRadius: BorderRadius.circular(Constant.buttonRadius),
                  //       child: Text(LanguageLocalizations.of(context).later,style: TextStyle(color: ColorStyle.themeColor ),),
                  //       onPressed: () {
                  //         Navigator.of(context).pop();
                  //       }
                  //   ),
                  // ),

                ],
              ),
            ),
          ),
        )
    );

  }

  void checkMnemonic(){
    var check = true;
    var list = mnemonic!.split(" ");
    mnemonicIndexList.forEach((element) {
      if(list[element-1] != mnemonicVerifyMap[element]){
        check = false;
      }
    });
    if(check){
      if(widget.arguments?["export"] == true){
        showError(context, LanguageLocalizations.of(context).mnemonic_check_success);
        Navigator.of(context).pop(true);
      }else{
        createAccount();
      }
    }else{
      showError(context, LanguageLocalizations.of(context).mnemonic_check_failed);
    }
  }

  void createAccount() async {
    var valid = Web3Wallet.isValidMnemonic(widget.arguments!["mnemonic"]!);
    if(!valid){
      showError(context, LanguageLocalizations.of(context).mnemonic_check_failed);
      return;
    }
    showLoading(context);
    Future.delayed(Duration(milliseconds: 500),() async {
      var ethPrivateKey = Web3Wallet.createPrivateKey(widget.arguments!["mnemonic"]);
      var ethAddress = Web3Wallet.createPublicAddress(ethPrivateKey,name: widget.arguments!["name"]);
      if(ethAddress == null){
        showError(context, LanguageLocalizations.of(context).mnemonic_check_failed);
        return;
      }
      Account account = Account();
      account.mnemonic = widget.arguments!["mnemonic"];
      await account.createAddressWithMnemonic(mnemonic,name: widget.arguments!["name"]);
      account.getDecodePrivateKey();
      if(!TextUtils.isEmpty(widget.arguments!["password"])){
        Global.profile.password = widget.arguments!["password"];
      }
      account.password = Global.profile.password;
      account.name = widget.arguments!["name"];
      account.encodeInfo();
      if(widget.arguments!["useBiometrics"] != null){
        Global.profile.useBiometrics = widget.arguments!["useBiometrics"];
      }
      if(Global.profile.currentAccount == null){
        Global.profile.currentAccount = account;
      }
      Global.saveProfile();
      // DBManager.saveUserConfig(DBManager.KEY_ACCOUNT, jsonEncode(account.toJson()), account.address!);
      Navigator.of(context).pop();
      Navigator.of(context).pushNamedAndRemoveUntil("home", (route) => route == null);
    });
  }


}
