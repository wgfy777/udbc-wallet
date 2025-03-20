import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';

import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../common/bottom_sheet.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../models/network.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class WalletManageDetailScreen extends StatefulWidget {

  WalletManageDetailScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _WalletManageDetailScreenState();

}

class _WalletManageDetailScreenState extends State<WalletManageDetailScreen> with WidgetsBindingObserver {


  FocusNode _blankNode = FocusNode();

  Account? account;
  Network? network;
  bool refresh = false;

  @override
  void initState() {
    account = widget.arguments?["account"];
    if(!TextUtils.isEmpty(account?.password)){
      Global.profile.password = account?.password;
    }
    super.initState();
    if(Global.hideScreen){
      Future.delayed(Duration(milliseconds: 500),(){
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
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).account_detail,
          returnValue: refresh
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Column(
            children: [

              Container(height: 20,),

              GestureDetector(
                child: Stack(
                  children: [
                    AccountAvatar(account,width: 64,height: 64),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Icon(Icons.photo_camera,color: Colors.black.withOpacity(0.7),size: 20,),
                    )
                  ],
                ),
                onTap: (){
                  selectAvatar();
                },
              ),

              Container(height: 10,),
              Text("${account?.name}",style: TextStyle(fontWeight: FontWeight.w400,fontSize: 20,),maxLines: 1,overflow: TextOverflow.ellipsis,),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(TextUtils.simplifyAddress(account?.getAddress()),maxLines: 1,style: TextStyle(color: ColorStyle.subTextColor,fontSize: 14,),),
                  // Text(account!.getAddress().toString(),maxLines: 2,style: TextStyle(color: ColorStyle.subTextColor,fontSize: 14,),),
                  Container(width: 5,),
                  GestureDetector(
                    child: Image.asset("images/icon_copy.png",color: ColorHolder.subText,),
                    onTap: (){
                      Clipboard.setData(ClipboardData(text:account!.getAddress()!));
                      showSuccessTop(context, LanguageLocalizations.of(context).copy_success,account!.getAddress()!);
                    },
                  )
                ],
              ),

              Container(height: 40,),

              TabItem(title: LanguageLocalizations.of(context).change_wallet_name,rightSubTitle: "${account?.name}", onTap: (){
                showEnterText(
                    context,
                    content: account?.name,
                    autofocus: true,
                    limit: 20,
                    title: LanguageLocalizations.of(context).change_wallet_name,
                    hintText: LanguageLocalizations.of(context).please_enter_wallet_name,
                    onConfirm: (value) async {
                      try{
                        showLoading(context);
                        await Api(context).userUpdate(account?.address, value, account?.avatar);
                        setState(() {
                          account?.name = value;
                        });
                        if(Global.profile.currentAccount?.address == account?.address){
                          Provider.of<UserModel>(context, listen: false).account = account;
                        }
                        await DBManager.saveAccount(account);
                        refresh = true;
                        Navigator.of(context).pop(true);
                      }catch(e){
                        Navigator.of(context).pop();
                      }
                    }
                );
              }),

              TabItem(title: LanguageLocalizations.of(context).change_avatar, onTap: (){
                selectAvatar();
              }),


              if(account?.getDecodePrivateKey() != null) TabItem(title: LanguageLocalizations.of(context).view_private_key, onTap: (){
                showIdentityVerification(context,onResult: (value) async {
                  if(value == true){
                    account?.encodeInfo();
                    if(account?.tronPrivateKey != null && account?.privateKey != null){
                      showSelectNetwork(context,onSelect: (value) async {
                        logPrint(value?.name);
                        logPrint(account?.getDecodePrivateKey(network: value));
                        await Navigator.of(context).pushNamed("backup_private_key",arguments: {"privateKey":account?.getDecodePrivateKey(network: value),"export":true});
                      },onlySelect: true,title: LanguageLocalizations.of(context).please_select_need_network_export);
                    }else{
                      await Navigator.of(context).pushNamed("backup_private_key",arguments: {"privateKey":account?.getDecodePrivateKey(),"export":true});
                      setState(() {
                        account?.showBackupMnemonic = false;
                        account?.backedUp = true;
                        DBManager.saveAccount(account);
                      });
                    }
                  }
                });
              }),


              if(account?.getDecodeMnemonic() != null) TabItem(title: LanguageLocalizations.of(context).view_mnemonic,rightSubWidget: Text(account?.backedUp == true ? "" : LanguageLocalizations.of(context).not_backed_up,style: TextStyle(color: ColorHolder.red,fontFamily: "MiSansRegular"),), onTap: (){
                showIdentityVerification(context,onResult: (value){
                  if(value == true){
                    account?.encodeInfo();
                    setState(() {
                      account?.showBackupMnemonic = false;
                      account?.backedUp = true;
                      DBManager.saveAccount(account);
                    });
                    Navigator.of(context).pushNamed("backup_mnemonic",arguments: {"name":account?.name,"mnemonic":account?.getDecodeMnemonic(),"export":true});
                  }
                });
              }),

              Expanded(child: Container()),

              Container(
                width: double.infinity,
                height: 50,
                margin: EdgeInsets.all(Constant.pagePadding),
                child: SubButton(LanguageLocalizations.of(context).delete_wallet,borderColor: ColorHolder.red,onTap: () async {
                  showEnterText(
                      context,
                      title: LanguageLocalizations.of(context).enter_delete,
                      hintText: LanguageLocalizations.of(context).please_enter,
                      authPop: false,
                      onConfirm: (value){
                        if(value?.trim() == "Delete"){
                          Navigator.of(context).pop();
                          Future.delayed(Duration(milliseconds: 300),(){
                            showIdentityVerification(
                                context,
                                title: LanguageLocalizations.of(context).enter_password_delete,
                                hintText: LanguageLocalizations.of(context).please_enter,
                                onResult: (value) async{
                                  if(value == true){
                                    try{
                                      await Api().userDelToken(account?.getAddress());
                                    }catch(e){

                                    }
                                    await deleteAccount(context,account);
                                    Navigator.of(context).pop(true);
                                  }
                                }
                            );
                          });
                        }else{
                          showError(context, LanguageLocalizations.of(context).distinguish_case);
                        }
                      }
                  );
                },borderRadius: BorderRadius.circular(50)),
              ),


            ],
          ),
        )
    );

  }

  Widget _createItem(String title,GestureTapCallback onTap){
    return GestureDetector(
      child: Container(
        height: 50,
        color: ColorStyle.pageBackgroundColor,
        padding: EdgeInsets.only(left: 15,right: 15),
        child: Row(
          children: [
            Text(title),
            Expanded(child: Container()),
            Icon(Icons.navigate_next),
          ],
        ),
      ),
      onTap: onTap,
    );
  }

  void selectAvatar(){
    showSelectPictureOrTakePhoto(context,showSystemAvatar: true, (value) async {
      try{
        showLoading(context);
        var path = value!["path"]!;
        if(TextUtils.isNumber(path)){
          account?.avatar = path;
        }else{
          File file = File(path);
          var result = await Api(context).upLoadFile(file, account?.address);
          account?.avatar = result["url"];
        }
        await Api(context).userUpdate(account?.address, account?.name,account?.avatar);
        await DBManager.saveAccount(account);
        if(Global.profile.currentAccount?.address == account?.address){
          Provider.of<UserModel>(context, listen: false).account = account;
        }
        refresh = true;
        setState(() {});
        Navigator.of(context).pop();
      }catch(e){
        Navigator.of(context).pop();
      }

    });
  }



}
