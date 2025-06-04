import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/style/style_holder.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class CreateWalletNoPasswordScreen extends StatefulWidget {

  @override
  State createState() => new _CreateWalletNoPasswordScreenState();

}

class _CreateWalletNoPasswordScreenState extends State<CreateWalletNoPasswordScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  bool _accept = false;

  static String? walletName;

  String? number = "1";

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
          title: LanguageLocalizations.of(context).create_wallet,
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

                Container(
                  margin: EdgeInsets.fromLTRB(15, 15, 15, 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      SmartTextField(
                        title: LanguageLocalizations.of(context).create_wallet_count,
                        hintText: LanguageLocalizations.of(context).max_create_count,
                        textInputType: TextInputType.number,
                        hideLine: true,
                        onChanged: (value){
                          number = value;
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
                                children: [
                                  TextSpan(text: LanguageLocalizations.of(context).already_read_and_agree,style: Constant.subText),
                                  TextSpan(text: "《",style: Constant.subText),
                                  TextSpan(
                                      text: LanguageLocalizations.of(context).user_agreement,
                                      style: TextStyle(color: ColorStyle.themeLightColor),
                                      recognizer: TapGestureRecognizer()..onTap = (){
                                        Global.toUserAgreement(context);
                                      }
                                  ),
                                  TextSpan(text: "》",style: Constant.subText),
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
                  child: MainButton(LanguageLocalizations.of(context).create_wallet,onTap: () async {
                    if(_accept){
                      if(walletName == null || walletName!.isEmpty){
                        showError(context, LanguageLocalizations.of(context).enter_wallet_name);
                        return;
                      }
                      if(number == null || number!.isEmpty){
                        number = "1";
                      }
                      if(double.parse(number.toString()) > 10){
                        showError(context, LanguageLocalizations.of(context).max_create_wallet);
                        return;
                      }


                      _createWallet(context,number,Global.profile.password);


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


  static void _createWallet(BuildContext context, String? number, String? password) async {
    ValueNotifier<String> tipNotifier = ValueNotifier<String>('正在创建钱包...');
    showDynamicLoading(context, tipNotifier);

    int count = int.tryParse(number ?? '1') ?? 1;
    if (count > 10) count = 10;

    Future(() async {
      if (count == 1) {
        var info = {'name': '$walletName', 'password': password};
        var account = await compute(_createWalletItem, info);
        await DBManager.saveAccount(account);
        try {
          await Api().addAddress(account?.address!, account?.name, account?.getAvatar());
          if (!TextUtils.isEmpty(Global.pushToken)) {
            await Api().userAddToken(account?.address, Global.pushToken);
          }
        } catch (_) {}
      } else {
        for (int index = 0; index < count; index++) {
          tipNotifier.value = '正在创建第 ${index + 1} 个钱包...';

          var info = {'name': '$walletName${index + 1}', 'password': password};
          var account = await compute(_createWalletItem, info);
          await DBManager.saveAccount(account);
          try {
            await Api().addAddress(account?.address!, account?.name, account?.getAvatar());
            if (!TextUtils.isEmpty(Global.pushToken)) {
              await Api().userAddToken(account?.address, Global.pushToken);
            }
          } catch (_) {}
        }
      }

      Navigator.of(context).pop();
      Navigator.of(context).pop(true);
      showSuccess(context, LanguageLocalizations.of(context).wallet_create_success);
    });
  }




  static Future<Account?> _createWalletItem(dynamic info) async {
    var mnemonic = Web3Wallet.createMnemonic();
    try {
      Account account = Account();
      account.mnemonic = mnemonic;
      account.name = info["name"];
      account.password = info["password"];
      await account.createAddressWithMnemonic(mnemonic,name: account.name);
      account.getDecodePrivateKey();
      account.encodeInfo();
      return account;
    } catch (ex) {
      print(ex.toString());
    }
    return null;

  }

  static void showDynamicLoading(BuildContext context, ValueNotifier<String> tipNotifier) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return Center(
          child: Container(
            decoration: BoxDecoration(
              color: ColorStyle.cardBackgroundColor,
              borderRadius: BorderRadius.circular(3.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10.0,
                )
              ],
            ),
            padding: EdgeInsets.all(16),
            margin: EdgeInsets.all(16),
            constraints: BoxConstraints(minHeight: 120, minWidth: 180),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  height: 30,
                  width: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: ColorHolder.icon,
                  ),
                ),
                const SizedBox(height: 20),
                ValueListenableBuilder<String>(
                  valueListenable: tipNotifier,
                  builder: (context, value, _) {
                    return Text(
                      value,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }


}
