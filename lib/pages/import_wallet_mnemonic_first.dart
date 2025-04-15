import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/bitcoin_wallet.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/style/style_holder.dart';
import '../common/text.dart';
import '../common/tron_wallet.dart';
import '../common/web3_wallet.dart';
import '../models/account.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_password_field.dart';
import '../widgets/smart_text_field.dart';


class ImportWalletMnemonicFirstScreen extends StatefulWidget {

  _ImportWalletMnemonicFirstScreenState? _mportWalletMnemonicFirstScreenState;

  @override
  State createState() => _mportWalletMnemonicFirstScreenState = _ImportWalletMnemonicFirstScreenState();

  void setText(String? text){
    _mportWalletMnemonicFirstScreenState?.setText(text);
  }

}

class _ImportWalletMnemonicFirstScreenState extends State<ImportWalletMnemonicFirstScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();




  TextEditingController wordsController = TextEditingController();
  bool _accept = false;

  String? mnemonic;
  String? walletName;
  String? password;
  String? passwordAgain;

  final LocalAuthentication auth = LocalAuthentication();
  bool useBiometrics = false;
  bool canAuthenticate = false;

  @override
  void initState() {
    super.initState();
    checkSupport();
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void setText(String? text){
    setState(() {
      if(!TextUtils.isEmpty(text)){
        wordsController.text = text!;
        mnemonic = text;
      }
    });
  }



  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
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
                  margin: EdgeInsets.fromLTRB(Constant.pagePadding, Constant.pagePadding, Constant.pagePadding, 10),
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
                  decoration: BoxDecoration(
                      color: ColorHolder.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: ColorStyle.transparent)
                  ),
                ),


                Container(height: 10,color: ColorStyle.lineColor,),

                Container(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Container(
                        margin: EdgeInsets.fromLTRB(15, 15, 15, 15),
                        child: SmartTextField(
                          title: LanguageLocalizations.of(context).wallet_name,
                          hintText: LanguageLocalizations.of(context).enter_wallet_name,
                          onChanged: (value){
                            walletName = value;
                          },
                        ),
                      ),

                      Container(height: 10,color: ColorStyle.lineColor,),

                      Container(
                        margin: EdgeInsets.fromLTRB(15, 15, 15, 15),
                        child: SmartTextField(
                          title: LanguageLocalizations.of(context).set_token_password,
                          hintText: LanguageLocalizations.of(context).enter_password_not_digits,
                          obscureText: true,
                          onChanged: (value){
                            password = value;
                          },
                        ),
                      ),

                      Container(height: 10,color: ColorStyle.lineColor,),

                      Container(
                        margin: EdgeInsets.fromLTRB(15, 15, 15, 15),
                        child: SmartTextField(
                          title: LanguageLocalizations.of(context).confirm_password,
                          hintText: LanguageLocalizations.of(context).confirm_password,
                          obscureText: true,
                          onChanged: (value){
                            passwordAgain = value;
                          },
                        ),
                      ),

                      Container(height: 10,color: ColorStyle.lineColor,),

                      // Text(LanguageLocalizations.of(context).not_save_your_password,style: TextStyle(fontSize: 12,color: ColorStyle.hintTextColor),),




                    ],
                  ),
                ),

                if(canAuthenticate) SwitchTabItem(
                  switchValue: useBiometrics,
                  title: LanguageLocalizations.of(context).whether_enable_biometric_login,
                  onCharged: (value){
                    setState(() {
                      useBiometrics = value;
                    });
                  },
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
                      if(TextUtils.isEmpty(mnemonic)){
                        showError(context, LanguageLocalizations.of(context).please_import_mnemonic);
                        return;
                      }
                      if(TextUtils.isEmpty(walletName)){
                        showError(context, LanguageLocalizations.of(context).enter_wallet_name);
                        return;
                      }
                      if(TextUtils.isEmpty(password)){
                        showError(context, LanguageLocalizations.of(context).enter_password_not_digits);
                        return;
                      }
                      if(password!.length < 8 ){
                        showError(context, LanguageLocalizations.of(context).enter_password_not_digits);
                        return;
                      }
                      if(TextUtils.isEmpty(passwordAgain)){
                        showError(context, LanguageLocalizations.of(context).enter_password_not_digits);
                        return;
                      }
                      if(password != passwordAgain){
                        showError(context, LanguageLocalizations.of(context).passwords_are_different);
                        return;
                      }

                      var valid = Web3Wallet.isValidMnemonic(mnemonic!);
                      if(!valid){
                        showError(context, LanguageLocalizations.of(context).mnemonic_check_failed);
                        return;
                      }
                      var didAuthenticate = false;
                      if(useBiometrics){
                        try {
                          didAuthenticate = await auth.authenticate(
                              localizedReason: LanguageLocalizations.of(context).authorize_use_biometrics,
                              options: const AuthenticationOptions(biometricOnly: true));
                          if(!didAuthenticate){
                            showError(context, LanguageLocalizations.of(context).verification_failed);
                          }
                        } on PlatformException {
                          showError(context, LanguageLocalizations.of(context).verification_failed);
                        }
                      }

                      showLoading(context);
                      Future.delayed(Duration(milliseconds: 500),() async {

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
                        Account? account = Account();
                        try{
                          Api().addAddress(ethAddress,walletName,account?.getAvatar());
                        }catch(e){

                        }
                        account?.mnemonic = mnemonic;
                        await account?.createAddressWithMnemonic(mnemonic,name: walletName);
                        account?.getDecodePrivateKey();
                        account?.password = password;
                        account?.name = walletName;
                        account.backedUp = true;
                        account?.encodeInfo();
                        DBManager.saveAccount(account);
                        Global.profile.currentAccount = account;
                        Global.profile.password = password;
                        Navigator.of(context).pop();
                        // showSuccess(context, LanguageLocalizations.of(context).wallet_import_success);
                        Navigator.of(context).pop(true);
                        // Navigator.of(context).pushNamed("create_wallet_success");

                        Global.profile.isFirst = true;
                        Global.profile.firstCreateType = '2';
                        Global.saveProfile();
                        Navigator.of(context).pushNamedAndRemoveUntil("home", ModalRoute.withName('/'));
                      });

                      // Navigator.of(context).pushNamed("create_wallet_success");
                      return; // 直接跳转成功
                      Navigator.of(context).pushNamed("verify_mnemonic",arguments: {"name":walletName,"password":password,"mnemonic":mnemonic,"useBiometrics":(useBiometrics && didAuthenticate)});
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
