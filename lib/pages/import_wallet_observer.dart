import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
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

import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class ImportWalletObserverScreen extends StatefulWidget {

  @override
  State createState() => new _ImportWalletObserverScreenState();

}

class _ImportWalletObserverScreenState extends State<ImportWalletObserverScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  TextEditingController wordsController = TextEditingController();
  bool _accept = false;

  String? address;
  String? walletName;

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
          title: LanguageLocalizations.of(context).add_observer_wallet,
          actions: [
            // GestureDetector(
            //   child: Image.asset("images/icon_scan.png",color: ColorHolder.icon,),
            //   onTap: () async {
            //     var result = await Navigator.of(context).pushNamed("scan");
            //     if(result != null){
            //       setState(() {
            //         wordsController.text = result as String;
            //         address = wordsController.text;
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
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.all(Constant.pagePadding),
                  decoration: BoxDecoration(
                      color: ColorHolder.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: ColorStyle.transparent)
                  ),
                  child: Column(
                    children: [
                      TextField(
                        onChanged: (value){
                          setState(() {
                            address = value;
                          });
                        },
                        maxLines: 3,
                        controller: wordsController,
                        decoration: InputDecoration(
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                            hintText: LanguageLocalizations.of(context).enter_observer_wallet,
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
                                          color: ColorHolder.buttonWhite,
                                          borderRadius: BorderRadius.circular(50)
                                      ),
                                      padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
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
                                          address = result as String?;
                                          wordsController.text = address ?? "";
                                        });
                                      }
                                    },
                                  ),
                                  Container(width: 10,),
                                  GestureDetector(
                                    child: Container(
                                      decoration: BoxDecoration(
                                          color: ColorHolder.buttonWhite,
                                          borderRadius: BorderRadius.circular(50)
                                      ),
                                      padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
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
                                          address = data.text.toString();
                                          wordsController.text = address ?? "";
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
                                      style: TextStyle(color: ColorHolder.text),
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
                      if(address == null || address!.isEmpty){
                        showError(context, LanguageLocalizations.of(context).please_import_mnemonic);
                        return;
                      }
                      if(walletName == null || walletName!.isEmpty){
                        showError(context, LanguageLocalizations.of(context).enter_wallet_name);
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

                      if(account != null){
                        Navigator.of(context).pop();
                        showError(context,LanguageLocalizations.of(context).have_the_wallet);
                        return;
                      }

                      account = Account();
                      account?.setAddress(address);
                      account?.type = "1";
                      account?.name = walletName;
                      DBManager.saveAccount(account);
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
