import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/bitcoin_wallet.dart';
import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/tron_wallet.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';

import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/db_manager.dart';
import '../common/encrypt_utils.dart';
import '../common/style/common_style.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';
import '../widgets/tab_item.dart';


class ImportWalletPrivateKeyScreen extends StatefulWidget {

  @override
  State createState() => new _ImportWalletPrivateKeyScreenState();

}

class _ImportWalletPrivateKeyScreenState extends State<ImportWalletPrivateKeyScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  TextEditingController wordsController = TextEditingController();
  bool _accept = false;

  String? privateKey;
  String? walletName;
  Network? network = Global.profile.currentNetwork;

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
        //   title: LanguageLocalizations.of(context).private_key_import,
        //   actions: [
        //     GestureDetector(
        //       child: Image.asset("images/icon_scan.png",color: ColorHolder.icon,),
        //       onTap: () async {
        //         var result = await Navigator.of(context).pushNamed("scan");
        //         if(result != null){
        //           setState(() {
        //             wordsController.text = result as String;
        //             privateKey = wordsController.text;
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
                  child: Column(
                    children: [
                      TextField(
                        onChanged: (value){
                          setState(() {
                            privateKey = value;
                          });
                        },
                        maxLines: 3,
                        controller: wordsController,
                        decoration: InputDecoration(
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                            hintText: LanguageLocalizations.of(context).enter_private_key_or_scan,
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
                                          privateKey = result as String?;
                                          wordsController.text = privateKey ?? "";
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
                                          privateKey = data.text.toString();
                                          wordsController.text = privateKey ?? "";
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
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: ColorStyle.transparent)
                  ),
                ),
                Container(height: 10,color: ColorStyle.lineColor,),
                TabItem(title: network == null ? LanguageLocalizations.of(context).please_select_main_network : network!.name,
                    showNext: false,
                    rightSubWidget: Icon(Icons.keyboard_arrow_down),
                    icon: network == null ? null : NetworkIcon(network),
                    onTap: () {
                      showSelectNetwork(context,onSelect: (value){
                        setState(() {
                          network = value;
                        });
                  },onlySelect: true,title: LanguageLocalizations.of(context).please_select_need_network_import);
                }),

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
                      if(network == null){
                        showError(context, LanguageLocalizations.of(context).please_select_main_network);
                      }else{
                        createAddress(network);
                      }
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



  void createAddress(Network? network) async {
    if(privateKey == null || privateKey!.isEmpty){
      showError(context, LanguageLocalizations.of(context).please_import_private_key);
      return;
    }
    if(walletName == null || walletName!.isEmpty){
      showError(context, LanguageLocalizations.of(context).enter_wallet_name);
      return;
    }

    showLoading(context);
    var address;

    try{
      if(network?.isTron() == true){
        address = TronWallet.createPublicAddress(privateKey!,name: walletName);
      }else if(network?.isBitcoin() == true){
        address = BitcoinWallet.createPublicAddress(privateKey!,name: walletName);
      }else{
        address = Web3Wallet.createPublicAddress(privateKey!,name: walletName);
      }
    }catch(e){
      Navigator.of(context).pop();
      showError(context, LanguageLocalizations.of(context).private_key_illegal);
      return;
    }
    // 422 321 429

    if(address == null){
      showError(context, LanguageLocalizations.of(context).private_key_illegal);
      return;
    }
    Account? account;
    List<Object?>? list = await DBManager.getConfig(DBManager.KEY_ACCOUNT);
    list?.forEach((element) {
      if(element is String){
        Account a = Account.fromJson(jsonDecode(element));
        if(a.address == address || a.tronAddress == address || a.bitcoinAddress == address){
          account = a;
        }
      }
    });
    if(account == null){
      account = Account();
      try{
        Api().addAddress(address,walletName,account?.getAvatar());
      }catch(e){

      }
      if(network?.isTron() == true){
        account?.tronAddress = address;
      }else if(network?.isBitcoin() == true){
        account?.bitcoinAddress = address;
      }else{
        account?.address = address;
      }
      if(network?.isTron() == true){
        account?.tronPrivateKey = privateKey;
      }else if(network?.isBitcoin() == true){
        account?.bitcoinPrivateKey = privateKey;
      }else{
        account?.privateKey = privateKey;
      }
      account?.name = walletName;
      account?.password = Global.profile.password;
      account?.backedUp = true;
      account?.encodeInfo();
      DBManager.saveAccount(account);
    }else{
      Navigator.of(context).pop();
      showError(context,LanguageLocalizations.of(context).have_the_wallet);
      return;
    }

    Navigator.of(context).pop();
    showSuccess(context, LanguageLocalizations.of(context).wallet_import_success);
    Navigator.of(context).pop(true);

  }



}
