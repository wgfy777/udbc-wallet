import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/network.dart';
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
import '../common/bottom_sheet.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/tron_wallet.dart';
import '../common/web3_wallet.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_password_field.dart';
import '../widgets/smart_text_field.dart';
import '../widgets/tab_item.dart';


class ImportWalletPrivateKeyFirstScreen extends StatefulWidget {

  _ImportWalletPrivateKeyFirstScreenState? _importWalletPrivateKeyFirstScreenState;

  @override
  State createState() => _importWalletPrivateKeyFirstScreenState = _ImportWalletPrivateKeyFirstScreenState();

  void setText(String? text){
    _importWalletPrivateKeyFirstScreenState?.setText(text);
  }

}

class _ImportWalletPrivateKeyFirstScreenState extends State<ImportWalletPrivateKeyFirstScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();



  TextEditingController wordsController = TextEditingController();
  bool _accept = false;
  Network? network;

  String? privateKey;
  String? walletName;
  String? password;
  String? passwordAgain;

  final LocalAuthentication auth = LocalAuthentication();
  bool useBiometrics = false;
  bool canAuthenticate = false;
  List<Network?>? networks;

  @override
  void initState() {
    super.initState();
    getNetworks();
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
        privateKey = text;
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
                      color: ColorHolder.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: ColorStyle.transparent)
                  ),
                ),

                Container(height: 10,color: ColorStyle.lineColor,),

                TabItem(title: network == null ? LanguageLocalizations.of(context).please_select_main_network : network!.name,
                    showNext: false,
                    rightSubWidget: Icon(Icons.keyboard_arrow_down),
                    icon: network == null ? null : NetworkIcon(network),
                    onTap: (){
                      if(networks == null){
                        getNetworks();
                      }
                      if(networks == null){
                        return;
                      }
                      showSelectNetwork(context,onSelect: (value){
                        setState(() {
                          network = value;
                          Global.profile.currentNetwork = value;
                          Global.saveProfile();
                        });
                      },onlySelect: true,networks: networks,title: LanguageLocalizations.of(context).please_select_need_network_import);
                    }),

                Container(height: 10,color: ColorStyle.lineColor,),

                Container(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Container(height: 10,),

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
                      if(TextUtils.isEmpty(privateKey)){
                        showError(context, LanguageLocalizations.of(context).please_import_private_key);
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


                      if(network == null){
                        showError(context, LanguageLocalizations.of(context).please_select_main_network);
                      }else{
                        createAccount(network,didAuthenticate);
                      }


                    }else{
                      showError(context, LanguageLocalizations.of(context).please_agree_agreement);
                    }
                  },borderRadius: BorderRadius.circular(50)),
                ),



              ],
            ),
          )
        )
    );

  }

  Future<void> getNetworks() async {
    try{
      networks = await Api(context).chainHotList();
    }catch(e){

    }
  }

  Future<void> createAccount(Network? network,bool didAuthenticate) async {
    showLoading(context);
    var address;
    if(network?.isTron() == true){
      address = TronWallet.createPublicAddress(privateKey!,name: walletName);
    }else if(network?.isBitcoin() == true){
      address = BitcoinWallet.createPublicAddress(privateKey!,name: walletName);
    }else{
      address = Web3Wallet.createPublicAddress(privateKey!,name: walletName);
    }
    if(address == null){
      showError(context, LanguageLocalizations.of(context).private_key_illegal);
      return;
    }
    Account account = Account();
    try{
      Api().addAddress(address,walletName,account.getAvatar());
    }catch(e){

    }
    if(network?.isTron() == true){
      account.tronAddress = address;
    }else if(network?.isBitcoin() == true){
      account.bitcoinAddress = address;
    }else{
      account.address = address;
    }
    if(network?.isTron() == true){
      account.tronPrivateKey = privateKey;
    }else if(network?.isBitcoin() == true){
      account.bitcoinPrivateKey = privateKey;
    }else{
      account.privateKey = privateKey;
    }
    account.name = walletName;
    account.password = password;
    await DBManager.saveAccount(account);
    try {
      if(TextUtils.isEmpty(Global.pushToken) == false){
        await Api().userAddToken(account.address,Global.pushToken);
      }
    } catch (ex) {
      print(ex?.toString());
    }
    if(!TextUtils.isEmpty(password)){
      Global.profile.password = password;
    }
    account.encodeInfo();
    Global.profile.useBiometrics = didAuthenticate;
    Global.profile.currentAccount = account;
    Global.saveProfile();
    Navigator.of(context).pop();
    Navigator.of(context).pop(true);
    // Navigator.of(context).pushNamed("create_wallet_success");
    Global.profile.isFirst = true;
    Global.profile.firstCreateType = '1';
    Global.saveProfile();
    Navigator.of(context).pushNamedAndRemoveUntil("home", ModalRoute.withName('/'));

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
