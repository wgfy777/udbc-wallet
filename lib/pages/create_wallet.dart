import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/enter_password.dart';
import 'package:FlutterProject/widgets/password_text_field.dart';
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

import '../common/api.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/web3_wallet.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_password_field.dart';
import '../widgets/smart_text_field.dart';


class CreateWalletScreen extends StatefulWidget {

  @override
  State createState() => new _CreateWalletScreenState();

}

class _CreateWalletScreenState extends State<CreateWalletScreen> with WidgetsBindingObserver {


  final _p1TextFieldFocusNode = FocusNode();
  final _p2TextFieldFocusNode = FocusNode();


  var p1Controller = TextEditingController();
  var p2Controller = TextEditingController();

  final LocalAuthentication auth = LocalAuthentication();
  bool useBiometrics = false;
  bool canAuthenticate = false;

  FocusNode _blankNode = FocusNode();

  String? walletName;
  String? password;
  String? passwordAgain;
  String? number;
  bool _accept = false;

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
    p1Controller.dispose();
    p2Controller.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).create_wallet,
          actions: [
            // GestureDetector(
            //   child: Image.asset("images/icon_scan.png"),
            //   onTap: () async {
            //     var result = await Navigator.of(context).pushNamed("scan");
            //     if(result != null){
            //       setState(() {
            //         wordsController.text = result as String;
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
                  margin: EdgeInsets.fromLTRB(0, Constant.pagePadding, 0, 0),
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
                      Container(height: 10,color: ColorHolder.line,),


                      // Container(
                      //   margin: EdgeInsets.fromLTRB(15, 15, 15, 0),
                      //   child: Column(
                      //     crossAxisAlignment: CrossAxisAlignment.start,
                      //     children: [
                      //
                      //       SmartTextField(
                      //         title: LanguageLocalizations.of(context).create_wallet_count,
                      //         hintText: LanguageLocalizations.of(context).max_create_count,
                      //         textInputType: TextInputType.number,
                      //         hideLine: true,
                      //         onChanged: (value){
                      //           number = value;
                      //         },
                      //       ),
                      //
                      //     ],
                      //   ),
                      // ),
                      // Container(height: 10,color: ColorHolder.line,),


                      Container(
                        margin: EdgeInsets.fromLTRB(15, 15, 15, 15),
                        child: Stack(
                          children: [
                            SmartTextField(
                              title: LanguageLocalizations.of(context).set_token_password,
                              hintText: LanguageLocalizations.of(context).enter_password_not_digits,
                              obscureText: true,
                              onChanged: (value){
                                setState(() {
                                  password = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),

                      Container(height: 10,color: ColorHolder.line,),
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
                      // Container(height: 10,),
                      // Text(LanguageLocalizations.of(context).not_save_your_password,style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),

                    ],
                  ),
                ),

                Container(height: 10,color: ColorHolder.line,),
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
                          ),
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

                      if(number == null || number!.isEmpty){
                        number = "1";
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
                        showError(context, LanguageLocalizations.of(context).passwords_are_different);
                        return;
                      }

                      if(password != passwordAgain){
                        showError(context, LanguageLocalizations.of(context).passwords_are_different);
                        return;
                      }


                      var didAuthenticate = false;

                      if (useBiometrics) {
                        try {
                          didAuthenticate = await auth.authenticate(
                              localizedReason: LanguageLocalizations.of(context).authorize_use_biometrics,
                              options: const AuthenticationOptions(useErrorDialogs: false)
                          );
                          if(!didAuthenticate){
                            showError(context, LanguageLocalizations.of(context).verification_failed);
                          }
                        } on PlatformException {
                          showError(context, LanguageLocalizations.of(context).verification_failed);
                        }
                      }

                      if(number == "1"){
                        Navigator.of(context).pushNamed("backup_mnemonic",arguments: {"name":walletName,"password":password,"useBiometrics":(useBiometrics && didAuthenticate)});
                      }else{
                        createWallet();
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

  void checkSupport() async {
    final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
    if(canAuthenticateWithBiometrics){
      canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();
      final List<BiometricType> availableBiometrics = await auth.getAvailableBiometrics();
      if (availableBiometrics.contains(BiometricType.fingerprint)) {
        setState(() {
          canAuthenticate = canAuthenticate;
        });
      }

    }
  }



  void createWallet() async {

    showLoading(context);
    int count = int.parse(number!);
    if(count > 10){
      count = 10;
    }
    if(!TextUtils.isEmpty(password)){
      Global.profile.password = password;
    }
    Future.delayed(Duration(milliseconds: 500),() async{
      if(count == 1){
        await createWalletItem(walletName!,0);
        Navigator.of(context).pop();
      }else{
        for (var index = 0;index<count;index++) {
          // await compute(createWalletItem, index);
          var account = await createWalletItem('$walletName${index+1}',index);
          if(index == 0){
            Global.profile.currentAccount = account;
            Global.saveProfile();
          }
          if(index == count - 1){
            Navigator.of(context).pop();
          }
        }
      }
      Navigator.of(context!).pushNamedAndRemoveUntil("home", (Route route) =>false);
    });


  }


  Future<Account?> createWalletItem(String name,int index) async {
    print("createWalletItem${index}");
    var mnemonic = Web3Wallet.createMnemonic();
    var privateKey = Web3Wallet.createPrivateKey(mnemonic);
    Account account = Account();
    var address = Web3Wallet.createPublicAddress(privateKey,name: "$name",avatar: account.getAvatar());
    if(address == null){
      return null;
    }
    try{
      Api().addAddress(address,walletName,account.getAvatar());
    }catch(e){

    }
    account.mnemonic = mnemonic;
    account.name = "$name";
    account.password = password;
    await account.createAddressWithMnemonic(mnemonic,name: name);
    account.getDecodePrivateKey();
    account.encodeInfo();
    try {
      if(TextUtils.isEmpty(Global.pushToken) == false){
        await Api().userAddToken(account.address,Global.pushToken);
      }
    } catch (ex) {
      print(ex?.toString());
    }
    await DBManager.saveAccount(account);
    return account;

  }



}
