import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';

import 'package:uuid/uuid.dart';
import 'package:bip39/bip39.dart' as bip39;

import '../common/api.dart';
import '../common/db_manager.dart';
import '../common/func.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class CreateMnemonicScreen extends StatefulWidget {

  CreateMnemonicScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _CreateMnemonicScreenState();

}

class _CreateMnemonicScreenState extends State<CreateMnemonicScreen> with WidgetsBindingObserver {

  final GlobalKey _key = new GlobalKey();

  var width = 30.0;

  FocusNode _blankNode = FocusNode();

  List<String> mnemonicList = [];
  List<int> mnemonicIndexList = [];
  String mnemonic = "";

  @override
  void initState() {
    super.initState();
    if(widget.arguments?["export"] == true){
      mnemonic = widget.arguments?["mnemonic"];
      mnemonicList = mnemonic.split(" ");
    }else{
      _createRandomMnemonic();
    }
    int index = 0;
    mnemonicList.forEach((element) {
      index++;
      mnemonicIndexList.add(index);
    });
    WidgetsBinding.instance.addPostFrameCallback((_){
      setState(() {
        width = _key.currentContext!.size!.width;
      });
    });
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
      if(widget.arguments?["export"] != true){
        FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
      }
    }
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).backup_mnemonic,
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

                  Text(LanguageLocalizations.of(context).record_following_mnemonic,style: Constant.titleText,),
                  Container(height: 6,),
                  Text(LanguageLocalizations.of(context).mnemonic_stash2,),

                  Container(height: 20,),

                  Container(
                    width: double.infinity,
                    key: _key,
                    child: Wrap(
                      children: mnemonicIndexList.map((e) {
                        return Container(
                          width: (width - 60) / 2,
                          padding: EdgeInsets.fromLTRB(20, 6, 0, 6),
                          margin: EdgeInsets.only(right: 20,bottom: 20,),
                          alignment: Alignment.centerLeft,
                          decoration: BoxDecoration(
                            color: ColorHolder.card,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text("${e}   ",style: TextStyle(color: ColorHolder.subText)),
                              Text(mnemonicList[e-1],),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    padding: EdgeInsets.only(top: 20,left: 20),
                    decoration: BoxDecoration(
                      color: ColorHolder.card,
                      borderRadius: BorderRadius.circular(5)
                    ),
                  ),

                  Container(height: 0,),

                  Text(LanguageLocalizations.of(context).mnemonic_remind,style: TextStyle(color: ColorHolder.subText,fontSize: 14),),

                  Container(height: 40,),

                  Container(
                    width: double.infinity,
                    height: 50,
                    child: MainButton(LanguageLocalizations.of(context).next,onTap: () async {
                      widget.arguments!["mnemonic"] = mnemonic;
                      var result = await Navigator.of(context).pushNamed("verify_mnemonic",arguments: widget.arguments);
                      if(result == true){
                        Navigator.of(context).pop(true);
                      }
                    },borderRadius: BorderRadius.circular(50)),
                  ),


                  Container(height: 20,),


                  if(widget.arguments!["export"] != true)Container(
                    width: double.infinity,
                    height: 50,
                    child: SubButton(LanguageLocalizations.of(context).later, onTap: (){
                      createAccount();
                    },borderRadius: BorderRadius.circular(50)),
                  ),


                  if(widget.arguments!["export"] == true)Container(
                    width: double.infinity,
                    height: 50,
                    child: SubButton(LanguageLocalizations.of(context).copy_mnemonic, onTap: (){
                      Clipboard.setData(ClipboardData(text:mnemonic));
                      showSuccess(context, LanguageLocalizations.of(context).copy_success);
                    },borderRadius: BorderRadius.circular(50)),
                  ),



                ],
              ),
            ),
          ),
        )
    );

  }

  void _createRandomMnemonic() {
    mnemonic = Web3Wallet.createMnemonic();
    setState(() {
      mnemonicList = mnemonic.split(" ");
    });
  }


  void createAccount() async {
    // showLoading(context);
    // var privateKey = Web3Wallet.createPrivateKey(mnemonic);
    // Account account = Account();
    // var address =  Web3Wallet.createPublicAddress(privateKey,name: widget.arguments!["name"],avatar: account.getAvatar());
    // if(address == null){
    //   showError(context, LanguageLocalizations.of(context).private_key_illegal);
    //   return;
    // }
    // try{
    //   Api().addAddress(address,widget.arguments!["name"],account.getAvatar());
    // }catch(e){
    //
    // }
    // account.mnemonic = mnemonic;
    // account.privateKey = privateKey;
    // account.address = address;
    // account.name = widget.arguments!["name"];
    // if(!TextUtils.isEmpty(widget.arguments!["password"])){
    //   Global.profile.password = widget.arguments!["password"];
    //   account.password = Global.profile.password;
    // }
    // if(widget.arguments!["useBiometrics"] != null){
    //   Global.profile.useBiometrics = widget.arguments!["useBiometrics"];
    // }
    // account.encodeInfo();
    // if(Global.profile.currentAccount == null){
    //   Global.profile.currentAccount = account;
    // }
    // // Global.saveProfile();
    // Navigator.of(context).pop();
    // // Navigator.of(context).pushNamed("create_wallet_success");
    //
    // Global.profile.isFirst = true;
    // Global.profile.firstCreateType = '0';
    // Global.saveProfile();
    // Navigator.of(context).pushNamedAndRemoveUntil("home", ModalRoute.withName('/'));

    showLoading(context);
    var privateKey = Web3Wallet.createPrivateKey(mnemonic);
    Account account = Account();
    var address =  Web3Wallet.createPublicAddress(privateKey,name: widget.arguments!["name"],avatar: account.getAvatar());
    if(address == null){
      showError(context, LanguageLocalizations.of(context).private_key_illegal);
      return;
    }
    try{
      Api().addAddress(address,widget.arguments!["name"],account.getAvatar());
    }catch(e){

    }
    account.mnemonic = mnemonic;
    account.privateKey = privateKey;
    account.address = address;
    account.name = widget.arguments!["name"];
    if(!TextUtils.isEmpty(widget.arguments!["password"])){
      Global.profile.password = widget.arguments!["password"];
      account.password = Global.profile.password;
    }
    if(widget.arguments!["useBiometrics"] != null){
      Global.profile.useBiometrics = widget.arguments!["useBiometrics"];
    }
    account.encodeInfo();
    if(Global.profile.currentAccount == null){
      Global.profile.currentAccount = account;
    }
    // Global.saveProfile();
    Navigator.of(context).pop();
    // Navigator.of(context).pushNamed("create_wallet_success");

    Global.profile.isFirst = true;
    Global.profile.firstCreateType = '0';
    // Global.saveProfile();
    Navigator.of(context).pushNamedAndRemoveUntil("home", ModalRoute.withName('/'));


  }

}
