import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/bitcoin_wallet.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/tron_wallet.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';

import 'package:uuid/uuid.dart';
import 'package:web3dart/web3dart.dart';

import '../common/api.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class ImportWalletMnemonicScreen extends StatefulWidget {

  @override
  State createState() => new _ImportWalletMnemonicScreenState();

}

class _ImportWalletMnemonicScreenState extends State<ImportWalletMnemonicScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  TextEditingController wordsController = TextEditingController();
  bool _accept = false;

  String? mnemonic;
  String? walletName;

  @override
  void initState() {
    super.initState();
    // Future.delayed(Duration(milliseconds: 1000),(){
    //   FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
    // });
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        // appBar: Appbar(
        //   title: LanguageLocalizations.of(context).mnemonic_import,
        //   actions: [
        //     GestureDetector(
        //       child: Image.asset("images/icon_scan.png",color: ColorHolder.icon,),
        //       onTap: () async {
        //         var result = await Navigator.of(context).pushNamed("scan");
        //         if(result != null){
        //           setState(() {
        //             wordsController.text = result as String;
        //             mnemonic = wordsController.text;
        //           });
        //         }
        //       },
        //     )
        //   ]
        // ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 10),
                Container(height: 10,color: ColorStyle.lineColor,),
                Container(
                  // margin: EdgeInsets.all(Constant.pagePadding),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: ColorStyle.transparent)
                  ),
                  child: Column(
                    children: [
                      TextField(
                        onChanged: (value){
                          setState(() {
                            mnemonic = value;
                          });
                        },
                        maxLines: 3,
                        controller: wordsController,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.all(15),
                          border: InputBorder.none,
                          hintText: LanguageLocalizations.of(context).enter_mnemonic_or_scan,
                          hintStyle: Constant.hintText
                        ),
                        style: TextStyle(
                          fontSize: 14,
                        ),
                      ),


                      Container(
                        padding: EdgeInsets.fromLTRB(Constant.pagePadding, 0, Constant.pagePadding, Constant.pagePadding),
                        child: Stack(
                          children: [
                            Align(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  GestureDetector(
                                    child: Container(
                                      decoration: BoxDecoration(
                                          color: ColorHolder.card,
                                          borderRadius: BorderRadius.circular(50)
                                      ),
                                      padding: EdgeInsets.fromLTRB(10, 8, 10, 8),
                                      child: Row(
                                        children: [
                                          Image.asset("images/icon_scan.png",color: ColorHolder.icon,width: 12,),
                                          Container(width: 4,),
                                          Text(LanguageLocalizations.of(context).scan,style: TextStyle(fontSize: 13),)
                                        ],
                                      ),
                                    ),
                                    onTap: () async {
                                      var result = await Navigator.of(context).pushNamed("scan");
                                      if(result != null){
                                        setState(() {
                                          mnemonic = result as String?;
                                          wordsController.text = mnemonic ?? "";
                                        });
                                      }
                                    },
                                  ),
                                  Container(width: 10,),
                                  GestureDetector(
                                    child: Container(
                                      decoration: BoxDecoration(
                                          color: ColorHolder.card,
                                          borderRadius: BorderRadius.circular(50)
                                      ),
                                      padding: EdgeInsets.fromLTRB(10, 8, 10, 8),
                                      child: Row(
                                        children: [
                                          Image.asset("images/icon_copy3.png",color: ColorHolder.icon,width: 12,),
                                          Container(width: 4,),
                                          Text(LanguageLocalizations.of(context).paste,style: TextStyle(fontSize: 13),)
                                        ],
                                      ),
                                    ),
                                    onTap: () async {
                                      ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
                                      if(data != null && data.text != null){
                                        setState(() {
                                          mnemonic = data.text.toString();
                                          wordsController.text = mnemonic ?? "";
                                        });
                                      }
                                    },
                                  ),

                                ],
                              ),
                              alignment: Alignment.bottomRight,
                            )
                          ],
                        ),
                      ),

                    ],
                  ),
                ),



                Container(height: 10,color: ColorStyle.lineColor,),

                Container(
                  margin: EdgeInsets.fromLTRB(15, 15, 15, 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      SmartTextField(
                        title: LanguageLocalizations.of(context).wallet_name,
                        hintText: LanguageLocalizations.of(context).enter_wallet_name,
                        hideLine: true,
                        onChanged: (value){
                          walletName = value;
                        },
                      ),

                    ],
                  ),
                ),

                Container(height: 10,color: ColorStyle.lineColor,),

                Row(
                  children: [

                    Checkbox(
                        value: _accept,
                        activeColor: ColorStyle.themeLightColor,
                        onChanged: (value){
                          setState(() {
                            _accept = value!;
                          });
                        }
                    ),

                    Expanded(
                        child: RichText(
                            text: TextSpan(
                                style: TextStyle(fontFamily: "MiSansRegular"),
                                children: [
                                  TextSpan(text: LanguageLocalizations.of(context).already_read_and_agree,style: TextStyle(color: ColorHolder.subText)),
                                  TextSpan(text: "《",style: TextStyle(color: ColorHolder.subText)),
                                  TextSpan(
                                      text: LanguageLocalizations.of(context).user_agreement,
                                      style: TextStyle(color: ColorHolder.blue),
                                      recognizer: TapGestureRecognizer()..onTap = (){
                                        Global.toUserAgreement(context);
                                      }
                                  ),
                                  TextSpan(text: "》",style: TextStyle(color: ColorHolder.subText)),
                                ]
                            )
                        )
                    ),
                  ],
                ),


                Container(height: 10,),

                Container(
                  width: double.infinity,
                  height: 50,
                  margin: EdgeInsets.all(Constant.pagePadding),
                  child: MainButton(LanguageLocalizations.of(context).import_wallet,onTap: () async {
                    if(_accept){
                      if(mnemonic == null || mnemonic!.isEmpty){
                        showError(context, LanguageLocalizations.of(context).please_import_mnemonic);
                        return;
                      }
                      if(walletName == null || walletName!.isEmpty){
                        showError(context, LanguageLocalizations.of(context).enter_wallet_name);
                        return;
                      }

                      var valid = Web3Wallet.isValidMnemonic(mnemonic!);
                      if(!valid){
                        showError(context, LanguageLocalizations.of(context).mnemonic_check_failed);
                        return;
                      }
                      showLoading(context);
                      var ethPrivateKey = Web3Wallet.createPrivateKey(mnemonic!);
                      var tronPrivateKey = TronWallet.createPrivateKey(mnemonic!);
                      var bitcoinPrivateKey = BitcoinWallet.createPrivateKey(mnemonic!);
                      var ethAddress = Web3Wallet.createPublicAddress(ethPrivateKey,name: walletName);
                      var tronAddress = TronWallet.createPublicAddress(tronPrivateKey,name: walletName);
                      var bitcoinAddress = BitcoinWallet.createPublicAddress(bitcoinPrivateKey,name: walletName);
                      if(ethAddress == null || tronAddress == null || bitcoinAddress == null){
                        Navigator.of(context).pop();
                        showError(context, LanguageLocalizations.of(context).mnemonic_check_failed);
                        return;
                      }
                      Account? account;
                      List<Object?>? list = await DBManager.getConfig(DBManager.KEY_ACCOUNT);
                      list?.forEach((element) {
                        if(element is String){
                          Account a = Account.fromJson(jsonDecode(element));
                          if(a.address == ethAddress || a.tronAddress == tronAddress || a.bitcoinAddress == bitcoinAddress){
                            account = a;
                          }
                        }
                      });

                      if(account == null){
                        account = Account();
                        try{
                          Api().addAddress(ethAddress,walletName,account?.getAvatar());
                        }catch(e){

                        }
                        account?.mnemonic = mnemonic;
                        await account?.createAddressWithMnemonic(mnemonic,name: walletName);
                        account?.getDecodePrivateKey();
                        account?.password = Global.profile.password;
                        account?.name = walletName;
                        account?.backedUp = true;
                        account?.encodeInfo();
                      }else{
                        Navigator.of(context).pop();
                        showError(context,LanguageLocalizations.of(context).have_the_wallet);
                        return;
                      }
                      try {
                        if(TextUtils.isEmpty(Global.pushToken) == false){
                          await Api().userAddToken(account?.address,Global.pushToken);
                        }
                      } catch (ex) {
                        print(ex?.toString());
                      }
                      DBManager.saveAccount(account);
                      Navigator.of(context).pop();
                      showSuccess(context, LanguageLocalizations.of(context).wallet_import_success);
                      Navigator.of(context).pop(true);

                    }else{
                      showError(context, LanguageLocalizations.of(context).please_agree_agreement);
                    }
                  },borderRadius: BorderRadius.circular(50)),
                ),

              ],
            ),
          ),
        )
    );

  }




}
