import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:developer' as Developer;
import 'package:FlutterProject/common/bitcoin_wallet.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/message_manager.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/tron_wallet.dart';
import 'package:FlutterProject/common/web3/envelope.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/models/account.dart';
import 'package:FlutterProject/models/contact.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:FlutterProject/widgets/enter_text.dart';
import 'package:FlutterProject/widgets/select_account.dart';
import 'package:FlutterProject/widgets/select_network.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:convert/convert.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:eth_sig_util/util/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_document_picker/flutter_document_picker.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'package:scan/scan.dart';
import 'package:sprintf/sprintf.dart';
import 'package:web3dart/crypto.dart';

import '../app.dart';
import '../models/coin.dart';
import '../models/message.dart';
import '../models/transfer_record.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/sign_envelope.dart';
import 'api.dart';
import 'db_manager.dart';

import 'package:FlutterProject/common/bottom_sheet.dart';


String MD5(data){
  var content = Utf8Encoder().convert(data);
  var digest = md5.convert(content);
  return digest.toString();
}

void showLoading(context, {String? text}) {
  text = text ?? LanguageLocalizations.of(context)?.loading;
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
                //阴影
                BoxShadow(
                  color: Colors.black12,
                  //offset: Offset(2.0,2.0),
                  blurRadius: 10.0,
                )
              ]),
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
              // Padding(
              //   padding: const EdgeInsets.only(top: 20.0),
              //   child: Text(
              //     text,
              //     style: Theme.of(context).textTheme.bodyText2,
              //   ),
              // ),
            ],
          ),
        ),
      );
    }
  );
}

showInfo(context, String text) {
  Fluttertoast.showToast(
      msg: text,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.CENTER,
      timeInSecForIosWeb: 1,
      backgroundColor: ColorStyle.themeColor,
      textColor: Colors.white,
      fontSize: 16.0
  );
}

showSuccess(context, String? text) {
  if (text == null) {
    text = LanguageLocalizations.of(context)?.successful_operation;
  }
  FToast().init(context).showToast(
      gravity: ToastGravity.CENTER,
      toastDuration: Duration(seconds: 2),
      child: Container(
        padding: EdgeInsets.fromLTRB(30, 15, 30, 15),
        decoration: BoxDecoration(
          color: ColorHolder.background,
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: ColorStyle.black.withAlpha(100),
              offset: Offset(0, 0),
              blurRadius: 10,
              spreadRadius: 5,
            ),
          ],
        ),
        margin: EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(5),
              margin: EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: ColorHolder.text,width: 1)
              ),
              child: Icon(Icons.done,color: ColorHolder.text,size: 20,),
            ),
            Text(text??"",style: TextStyle(color: ColorHolder.text,fontFamily: Global.fontFamily),)
          ],
        ),
      )
  );
  // Fluttertoast.showToast(
  //     msg: text,
  //     toastLength: Toast.LENGTH_SHORT,
  //     gravity: ToastGravity.CENTER,
  //     timeInSecForIosWeb: 1,
  //     backgroundColor: ColorStyle.themeColor,
  //     textColor: Colors.white,
  //     fontSize: 16.0
  // );
}


showSuccessTop(context, String? title,String? text) {
  if (text == null) {
    text = LanguageLocalizations.of(context)?.successful_operation;
  }
  FToast().init(context).showToast(
      gravity: ToastGravity.TOP,
      toastDuration: Duration(seconds: 2),
      child: Container(
        padding: EdgeInsets.fromLTRB(15, 15, 15, 15),
        decoration: BoxDecoration(
          color: ColorHolder.background,
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: ColorStyle.black.withAlpha(50),
              offset: Offset(0, 0),
              blurRadius: 10,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(2),
                  margin: EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: ColorHolder.cyan
                  ),
                  child: Icon(Icons.done,color: ColorHolder.textWhite,size: 12,),
                ),
                Text(title??"",style: TextStyle(color: ColorHolder.text,fontWeight: FontWeight.bold,fontFamily: Global.fontFamily),)
              ],
            ),
            Container(height: 10,),
            Text(text??"",style: TextStyle(color: ColorHolder.text,fontFamily: Global.fontFamily),)
          ],
        ),
      )
  );
}

showError(context, String? text) {
  if(context == null){
    context = getCurrentContext();
  }
  if (text == null) {
    text = LanguageLocalizations.of(context)?.failed_operation;
  }
  FToast().init(context).showToast(
      gravity: ToastGravity.CENTER,
      toastDuration: Duration(seconds: 2),
      child: Container(
        padding: EdgeInsets.fromLTRB(30, 15, 30, 15),
        decoration: BoxDecoration(
            color: ColorHolder.background,
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(
                color: ColorStyle.black.withAlpha(100),
                offset: Offset(0, 0),
                blurRadius: 10,
                spreadRadius: 5,
              ),
            ],
        ),
        margin: EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(5),
              margin: EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: ColorHolder.text,width: 1)
              ),
              child: Icon(Icons.priority_high,color: ColorHolder.text,size: 20,),
            ),
            Text(text??"",style: TextStyle(color: ColorHolder.text,fontSize: 16,fontFamily: Global.fontFamily),)
          ],
        ),
      )
  );
}

showErrorLong(context, String? text) {
  if (text == null) {
    text = LanguageLocalizations.of(context)?.failed_operation;
  }
  FToast().init(context).showToast(
      gravity: ToastGravity.CENTER,
      toastDuration: Duration(seconds: 5),
      child: Container(
        padding: EdgeInsets.fromLTRB(30, 15, 30, 15),
        decoration: BoxDecoration(
            color: ColorHolder.background,
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(
                color: ColorStyle.black.withAlpha(100),
                offset: Offset(0, 0),
                blurRadius: 10,
                spreadRadius: 5,
              ),
            ],
        ),
        margin: EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(5),
              margin: EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: ColorHolder.text,width: 1)
              ),
              child: Icon(Icons.priority_high,color: ColorHolder.text,size: 20,),
            ),
            Text(text??"",style: TextStyle(color: ColorHolder.text,fontSize: 16),)
          ],
        ),
      )
  );
}



Future<bool?> showConfirmDialog(context, String content, {Function? callback, Function? cancelCallback, String? confirm, String? cancel, String? title, Widget? icon,bool hideCancel = false,Widget? customView,bool barrierDismissible = true}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) {
      return AlertDialog(
        contentPadding: EdgeInsets.all(0),
        backgroundColor: ColorStyle.cardBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        content: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if(icon != null) Container(
                child: icon,
                margin: EdgeInsets.only(top: 15),
              ),
              Container(
                margin: EdgeInsets.all(15),
                child: Text(title != null ? title : LanguageLocalizations.of(context)!.tips,style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold,color: ColorHolder.text,fontFamily: Global.fontFamily),),
              ),
              Container(
                margin: EdgeInsets.fromLTRB(15, 0, 15, 0),
                child: Text(content,style: TextStyle(fontSize: 15,color: ColorHolder.text,fontFamily: Global.fontFamily),),
              ),
              if(customView != null) Container(child: customView,padding: EdgeInsets.only(left: 15,right: 15,bottom: 10,top: 10),),
              Container(height: 15,),
              Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),
              ClipRRect(
                borderRadius: BorderRadius.only(bottomRight: Radius.circular(5),bottomLeft: Radius.circular(5)),
                child: Row(
                  children: [
                    if(hideCancel == false)Expanded(
                        child: SmartButton(
                          text: cancel ?? LanguageLocalizations.of(context)!.cancel,
                          onPressed: (){
                            Navigator.of(context).pop(true);
                            if (cancelCallback != null) {
                              cancelCallback();
                            }
                          },
                        )
                    ),
                    if(hideCancel == false)Container(
                      height: 50,
                      width: 1,
                      color: ColorStyle.lineColor,
                    ),
                    Expanded(
                        child: SmartButton(
                          text: confirm ?? LanguageLocalizations.of(context)!.confirm,
                          onPressed: (){
                            Navigator.of(context).pop(true);
                            if (callback != null) {
                              callback();
                            }
                          },
                        )
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      );
    },
  );
}


Future<bool?> showSingleButtonDialog(context, String content, String versionCode, {String? confirm, String? title,Function? callback,}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        contentPadding: EdgeInsets.all(0),
        // title: Text(title != null ? title : LanguageLocalizations.of(context)!.tips,style: TextStyle(fontFamily: Global.fontFamily),),
        content: Container(
          width: MediaQuery.of(context).size.width * 0.7,
          padding: EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: ColorStyle.white,
            borderRadius: BorderRadius.all(Radius.circular(15))
          ),
          child: Stack(
            children: [
              Positioned(
                top: 20,
                right: 0,
                child: GestureDetector(
                  child: Container(
                    padding: EdgeInsets.all(5),
                    color: Colors.transparent,
                    child: Icon(Icons.close_rounded,size: 30,color: Colors.grey,),
                  ),
                  onTap: (){
                    Navigator.of(context).pop();
                  },
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('images/img_app_update.png',width: 200,),
                  Text(LanguageLocalizations.of(context)!.find_new_version,style: TextStyle(fontSize: 20,color: Colors.black),),
                  Text("v${versionCode}",style: TextStyle(color: ColorStyle.subTextColor),),
                  SizedBox(height: 5,),
                  Row(
                    children: [
                      Text("更新内容",textAlign: TextAlign.left,style: TextStyle(fontSize: 18),),
                    ],
                  ),
                  Container(
                    height: 150,
                    width: double.infinity,
                    child: SingleChildScrollView(
                      child: Html(data: content),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 50,
                    margin: EdgeInsets.all(Constant.pagePadding),
                    child: MainButton(LanguageLocalizations.of(context).immediate_updated,onTap: () async {
                      Navigator.of(context).pop(true);
                      if (callback != null) {
                        callback();
                      }
                    },borderRadius: BorderRadius.circular(50)),
                  ),
                ],
              ),
            ],
          ),
        ),
        // actions: <Widget>[
        //   TextButton(
        //     child: Text(confirm ?? LanguageLocalizations.of(context)!.confirm,style: TextStyle(fontFamily: Global.fontFamily),),
        //     onPressed: () {
        //       Navigator.of(context).pop(true);
        //       if (callback != null) {
        //         callback();
        //       }
        //     },
        //   ),
        // ],
      );
    },
  );
}


void selectAvatar(BuildContext context,Account? account,ValueChanged<bool?>? callback){
  showSelectPictureOrTakePhoto(context, (value) async {
    File file = File(value!["path"]!);
    try{
      showLoading(context);
      var result = await Api(context).upLoadFile(file, account?.getTagAddress());
      await Api(context).userUpdate(account?.getTagAddress(), account?.name,account?.avatar);
      account?.avatar = result["url"];
      await DBManager.saveAccount(account);
      if(Global.profile.currentAccount?.getTagAddress() == account?.getTagAddress()){
        Provider.of<UserModel>(context, listen: false).account = account;
      }
      if(callback != null){
        callback(true);
      }
      Navigator.of(context).pop();
    }catch(e){

    }

  });
}

Widget line(){
  return  Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,margin: EdgeInsets.fromLTRB(0, Constant.itemMargin, 0, Constant.itemMargin),);
}

Future<String?> selectFile() async {
  final path = await FlutterDocumentPicker.openDocument();
  return path;
}

Future<void> deleteAccount(BuildContext context,Account? account) async {
  if(account == null) return;
  await DBManager.removeUserConfig(DBManager.KEY_ACCOUNT,  account.getTagAddress());
  if(account.getTagAddress() == Global.profile.currentAccount?.getTagAddress()){
    List<Object?>? list = await DBManager.getConfig(DBManager.KEY_ACCOUNT);
    if(list != null && list.length > 0){
      Provider.of<UserModel>(context, listen: false).account = Account.fromJson(jsonDecode(list[0] as String));
    }else{
      Provider.of<UserModel>(context, listen: false).account = null;
      await Navigator.of(context).pushNamedAndRemoveUntil("login", (route) => route == null);
    }
  }
}

Future<void> addFriend(BuildContext context,dynamic info) async{
  Contact? contact = await DBManager.getContact(Global.profile.currentAccount!.address!, info["address"]);
  if(contact != null){
    info["chatId"] = contact.chatId;
  }
  Session? session = await DBManager.getSession(Global.profile.currentAccount!.address!, info["chatId"] ?? -99 );
  if(session == null){
    session = Session();
    try{
      session.name = info["name"];
      session.avatar = info["avatar"];
      if(info["chatType"] == 1){
        var groupInfo = await Api().chatGroupInfo(Global.profile.currentAccount?.address, info["chatId"]);
        session.contact = null;
        session.memberNumber = groupInfo["joinNum"];
        session.groupMaster = groupInfo["owner"];
        session.avatar = groupInfo["avatar"];
        session.backImg = groupInfo["backImg"];
      }else{
        session.contact = info["address"];
      }
      session.owner = Global.profile.currentAccount?.address;
      session.lastMessage = "";
      // session.avatarBytes = info["avatarBytes"];
      session.type = info["chatType"];
      session.chatId = info["chatId"];
      session.time = DateTime.now().millisecondsSinceEpoch;
      Color color = Color.fromARGB(
        255,
        Random.secure().nextInt(200),
        Random.secure().nextInt(200),
        Random.secure().nextInt(200),
      );
      session.color = color.value;
    }catch(e){

    }
  }else{
    info["isJoin"] = 1;
    // session.avatarBytes = info["avatarBytes"];
  }
  if(info["isJoin"] == 0){
    try{
      showLoading(context);
      var chatId = await Api(context).chatJoin(Global.profile.currentAccount?.address,chatType: info["chatType"],toAddress:  info["address"],chatId:  info["chatId"]);
      session.lastMessage = LanguageLocalizations.of(context).hello;
      session.chatId = chatId;
      if(session.type == 2){
        await WebSocketManager.sendTextMessage(LanguageLocalizations.of(context).hello, session);
      }
      await DBManager.saveSessionObject(session);
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
    }
  }
  WebSocketManager.sendSessionNotification(session);
  Navigator.pushNamedAndRemoveUntil(
      context,
      'session',
      ModalRoute.withName('/'),arguments:  {"session":session}
  );
  // Navigator.of(context).popAndPushNamed("session",arguments: {"session":session});
}


void toTransactionDetail(BuildContext context,Message message) async {
  Coin coin = Coin();
  coin.contractAddress = message.extras["contractAddress"];
  coin.contractAddress = message.extras["to"];
  coin.coinType = int.parse(message.extras["coinType"] ?? "2");
  coin.chainNum = int.parse(message.extras["chainNum"] ?? "1");
  coin.usdtPrice = double.parse(message.extras["usdtPrice"] ?? "0");
  coin.coin = message.extras["coinName"];
  coin.coinProtocol = message.extras["coinProtocol"];
  coin.img = message.extras["coinImg"];
  TransferRecord transferRecord = TransferRecord();
  transferRecord.coin = coin.coin;
  transferRecord.amount = num.parse(message.content!);
  transferRecord.toAddress = message.extras["to"];
  transferRecord.fromAddress = message.extras["from"];
  coin.explorerUrl = (message.extras["explorerUrl"] ?? "") + "/" + (message.extras["transactionHash"] ?? "");
  transferRecord.type = transferRecord.fromAddress == Global.profile.currentAccount?.address ? "out" : "in";
  showLoading(context);
  var receipt = await Web3Wallet.getTransactionReceipt(Global.profile.currentNetwork!.rpcUrl!,message.extras["transactionHash"]);
  Navigator.of(context).pop();
  if(receipt == null){
    transferRecord.status = 3;
  }else if(receipt.status == null){
    transferRecord.status = 0;
  }else if(receipt.status == true){
    transferRecord.status = 1;
  }else{
    transferRecord.status = 2;
  }
  transferRecord.time = timestampToYMDHMS(message.createTime!);
  transferRecord.chainName = coin.coin;
  transferRecord.chainImg = coin.img;
  transferRecord.hash = message.extras["transactionHash"];
  Navigator.of(context).pushNamed("transfer_account_detail",arguments: {"coin":coin,"transferRecord":transferRecord});


}

void startTransaction (BuildContext context,Coin? coin,String? address,String? amount,{ValueChanged<String?>? onResult}) async {

  var fee;

  if(Global.profile.currentNetwork?.isBitcoin() == true){
    var havePending = false;
    showLoading(context);
    try{
      String type = "out";
      var result = await Api(context).transactionListV2(chainNum: Global.profile.currentNetwork?.chainNum,address: Global.profile.currentAccount?.getAddress(),contractAddress: coin?.contractAddress,type: type,pageNum: 1);
      result?.forEach((element) {
        if(element?.status == 0){
          havePending = true;
        }
      });
    }catch(e){
      // showError(context, e.toString());
    }
    fee = await BitcoinWallet.getCommissionV2(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.getAddress());
    Navigator.of(context).pop();
    if(havePending){
      showError(context, LanguageLocalizations.of(context).have_not_finished_transaction);
      return;
    }
  }else if(Global.profile.currentNetwork?.isTron() == true){
    showLoading(context);
    fee = await BitcoinWallet.getCommissionV2(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.getAddress());
    Navigator.of(context).pop();
  }else {
    showLoading(context);
    // fee = await BitcoinWallet.getCommissionV2(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.getAddress());
    var _maxGas = Web3Wallet.estimateGas(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.getAddress(),address,"0x"+TextUtils.byteToHex(amount!.codeUnits));
    var _gaxPrice = Web3Wallet.getGasPrice(Global.profile.currentNetwork?.rpcUrl,  );
    var maxGas = await _maxGas;
    var gaxPrice = await _gaxPrice;
    fee = (BigInt.from(maxGas!) * gaxPrice! / BigInt.from(pow(10, 18))).toStringAsFixed(8);
    Navigator.of(context).pop();
  }
  
  showInfoConfirm(
    context,
    LanguageLocalizations.of(context).apply_info_sign,
    callback: (value){
      if(value == true){
        showIdentityVerification(context,title: LanguageLocalizations.of(context).enter_password,hintText: LanguageLocalizations.of(context).please_enter,onResult: (value) async {
          if(value == true){
            dynamic result;
            showLoading(context);
            try{
              if(coin?.coinType == 1){
                result = await Web3Wallet.sendTransaction(Global.profile.currentNetwork, Global.profile.currentAccount, address!, coin?.maxLimit,  amount);
                print("transactions ${result}");
              }else{
                result = await Web3Wallet.sendTokenTransaction(Global.profile.currentNetwork, Global.profile.currentAccount, address!, coin!.contractAddress!,coin.maxLimit,  amount,coin!.decimalNum!);
                print("transactions ${result}");
              }
              if(result["status"] == 0){
                // await Future.delayed(Duration(seconds: 3));
                // var receipt = await Web3Wallet.getTransactionReceipt(Global.profile.currentNetwork!.rpcUrl!,result);
                // if(receipt == null){
                //   Navigator.of(context).pop();
                //   showError(context, LanguageLocalizations.of(context).transfer_failed);
                //   return;
                // }
                Session? session;
                Global.sessions?.forEach((element) {
                  if(element.contact == address){
                    session = element;
                  }
                });
                Map<String,String?> extras = {};
                extras["coinImg"] = coin?.img;
                extras["coinName"] = coin?.coin;
                extras["contractAddress"] = coin?.contractAddress;
                extras["coinProtocol"] = coin?.coinProtocol;
                extras["explorerUrl"] = coin?.explorerUrl;
                extras["coinType"] = coin?.coinType?.toString();
                extras["usdtPrice"] = coin?.usdtPrice?.toString();
                extras["chainNum"] = coin?.chainNum?.toString();
                extras["transactionHash"] = result["tx"];
                extras["to"] = address;
                extras["from"] = Global.profile.currentAccount!.address;
                if(session != null){
                  await MessageManager.sendMessage(context,amount, session,msgType: 10,extras: extras);
                }
                try{
                  await Api().transactionUpdateRecord(Global.profile.currentNetwork!.chainNum!,Global.profile.currentAccount!.address, address,result["tx"],amount,contractAddress: coin?.contractAddress);
                  // var balance = await coin.getBalance(Global.profile.currentNetwork!.rpcUrl!, Global.profile.currentAccount!.address!);
                  // if(onResult!= null){
                  //   onResult(balance);
                  // }
                }catch(e){
                  print(e);
                }
                // showSuccess(context, LanguageLocalizations.of(context).transfer_submitted);
                Navigator.of(context).pop();
                showInfoConfirm(context, "",confirm: LanguageLocalizations.of(context).roger,cancel: LanguageLocalizations.of(context).view_detail,
                    callback: (value){
                      if(value == false){
                        Navigator.of(context).pushNamed("transfer_account_list",arguments: {"coin":coin});
                      }
                    },
                    customWidget: Container(
                      child: Column(
                        children: [
                          Container(height: 80,),
                          Container(
                            padding: EdgeInsets.all(10),
                            margin: EdgeInsets.all(15),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50),
                                color: ColorHolder.cyan
                            ),
                            child: Icon(Icons.done,color: ColorHolder.textWhite,size: 30,),
                          ),
                          Container(height: 20,),
                          Text(LanguageLocalizations.of(context).apply_transfer_success,style: Constant.titleText,),
                          Text(LanguageLocalizations.of(context).waiting_transfer_confirm,style: Constant.subText,),
                          Container(height: 80,),
                        ],
                      ),
                    ));
              }else{
                Navigator.of(context).pop();
                showWeb3Error(context, result["msg"]);
              }
            }catch(e){
              print(e);
              Navigator.of(context).pop();
              showError(context, LanguageLocalizations.of(context).transfer_failed);
            }

          }
        });
      }
    },
    customWidget: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Container(
          margin: EdgeInsets.fromLTRB(15, 25, 15, 0),
          child: Text(LanguageLocalizations.of(context).sent_soon,style: Constant.subText,),
        ),

        Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [
              NetworkIcon(Global.profile.currentNetwork),
              Container(width: 15,),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${amount} ${coin?.coin}",style: Constant.titleText,),
                  Text("≈\$${coin?.toUSDT(amount)}",style: Constant.subText),
                ],
              )
            ],
          ),
        ),

        Container(width: double.infinity,height: Constant.lineHeight,color: ColorHolder.line,),

        Container(
          margin: EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(LanguageLocalizations.of(context).send_address,style: TextStyle(color: ColorStyle.subLightTextColor),),
              Container(height: 4,),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(Global.profile.currentAccount!.getAddress()!,style: TextStyle(fontSize: 14),),),
                  Container(width: 5,),
                  GestureDetector(
                    child: Image.asset("images/icon_copy.png",color: ColorHolder.text,),
                    onTap: (){
                      Clipboard.setData(ClipboardData(text:Global.profile.currentAccount!.getAddress()!));
                      showSuccessTop(context, LanguageLocalizations.of(context).copy_success,Global.profile.currentAccount!.getAddress()!);
                    },
                  )
                ],
              ),
            ],
          ),
        ),

        Container(
          margin: EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(LanguageLocalizations.of(context).receive_address,style: TextStyle(color: ColorStyle.subLightTextColor),),
              Container(height: 4,),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(address!,style: TextStyle(fontSize: 14),),),
                  Container(width: 5,),
                  GestureDetector(
                    child: Image.asset("images/icon_copy.png",color: ColorHolder.text,),
                    onTap: (){
                      Clipboard.setData(ClipboardData(text:address!));
                      showSuccessTop(context, LanguageLocalizations.of(context).copy_success,address!);
                    },
                  )
                ],
              ),
            ],
          ),
        ),


        if (fee!=null) Container(
          margin: EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(LanguageLocalizations.of(context).network_fee,style: TextStyle(color: ColorStyle.subLightTextColor),),
              Container(width: 15,),
              Row(
                children: [
                  Text("${simplifyTokenAmount(fee)} ${Global.profile.coinMap![Global.profile.currentNetwork!.chainNum!.toString()]![0]!.coin.toString()}",style: TextStyle(fontSize: 14),),
                  // Text(" ≈\$${coin?.toUSDT("${fee}")}",style: TextStyle(fontSize: 14,color: ColorHolder.subText),),
                  Text(" ≈\$${(Global.profile.coinMap![Global.profile.currentNetwork!.chainNum!.toString()]![0]!.usdtPrice! * double.parse(fee)).toStringAsFixed(2)}",style: TextStyle(fontSize: 14,color: ColorHolder.subText),),
                ],
              )
            ],
          ),
        ),

      ],
    )
  );

}



Future<dynamic> toScanQRCode(BuildContext context) async {
  var result = await Navigator.of(context).pushNamed("scan");
  checkText(context, result);
}

Future<dynamic> toScanImage(BuildContext context,String? imagePath,{bool autoCheck = true}) async {
  if(TextUtils.isEmpty(imagePath))return null;
  var result = await Scan.parse(imagePath!);
  if(autoCheck){
    checkText(context, result);
  }else{
    return result;
  }
}

void logPrint(dynamic message){
  if(!Global.isRelease){
    Developer.log("$message");
  }
}

void getCurrentUserInfo(BuildContext? context) async {
  try{
    var result = await Api().chatUserInfo(Global.profile.currentAccount?.address);
    Global.profile.currentAccount?.name = result["nickName"];
    Global.profile.currentAccount?.avatar = result["avatar"];
    if(context!= null){
      Provider.of<UserModel>(context, listen: false).account = Global.profile.currentAccount;
    }else{
      Global.saveProfile();
    }
  }catch(e){

  }
}

Future<dynamic> checkText(BuildContext context,dynamic text) async {
  if(text != null){
    String resultStr = text.toString();
    if(resultStr.startsWith("http")){
      Navigator.of(context).pushNamed("webview", arguments: {
        'title': "",
        'url': text.toString()
      });
    }else if (resultStr.contains("group=true")){
      var value = resultStr.split("&");
      value.forEach((element) async {
        if(element.contains("chatId")){
          var chatId = element.split("=")[1];
          try{
            Session? session;
            Global.sessions?.forEach((element) {
              if(element.chatId == int.parse(chatId)){
                session = element;
              }
            });
            if(session == null){
              showLoading(context);
              var result = await Api().chatGroupInfo(Global.profile.currentAccount?.address, int.parse(chatId));
              Navigator.of(context).pop();
              session = Session();
              session?.groupMaster = result["owner"];
              session?.avatar = result["avatar"];
              session?.memberNumber = result["joinNum"];
              session?.backImg = result["backImg"];
              session?.des = result["des"];
              session?.chatId = result["chatId"];
              session?.type = 1;
              session?.name = result["name"];
              session?.groupVerify = result["verify"];
              session?.groupAdmins = result["admins"];
            }
            Navigator.of(context).pushNamed("session_group_invite_confirm",arguments: {"session":session});
          }catch(e){

          }
        }
      });
    }else if (resultStr.contains("0x")){
      if(resultStr.contains("friend")){
        String address = resultStr.split("&")[0];
        Navigator.of(context).pushNamed("search_friend",arguments: {"text":address});
      }else{
        Navigator.of(context).pushNamed("transfer_account_operation",arguments: {"address":resultStr});
      }
    }else if (TronWallet.isAddress(resultStr)){
      Navigator.of(context).pushNamed("transfer_account_operation",arguments: {"address":resultStr});
    }else if (BitcoinWallet.isAddress(resultStr)){
      Navigator.of(context).pushNamed("transfer_account_operation",arguments: {"address":resultStr});
    }
  }
}


String? getLastLoginTime(BuildContext context,int? lastLoginTime){
  if(lastLoginTime == null){
    return LanguageLocalizations.of(context).recent_login;
    return sprintf(LanguageLocalizations.of(context).last_login_in_day,["7"]);
  }else{
    var today = timestampToYMD(DateTime.now().millisecondsSinceEpoch);
    var date = timestampToYMD(lastLoginTime!);
    if(today == date){
      var hour = DateTime.now().hour - DateTime.fromMillisecondsSinceEpoch(lastLoginTime!).hour;
      var minute = DateTime.now().minute - DateTime.fromMillisecondsSinceEpoch(lastLoginTime!).minute;
      if(hour == 0){
        return sprintf(LanguageLocalizations.of(context).last_login_in_minute,["$minute"]);
      }else{
        return sprintf(LanguageLocalizations.of(context).last_login_in_hour,["$hour"]);
      }
    }
    return LanguageLocalizations.of(context).recent_login;
    var dateTime = DateTime.now();
    var lastLogin = DateTime.fromMillisecondsSinceEpoch(lastLoginTime);
    dateTime = dateTime.subtract(Duration(days: 1));
    var yesterday = timestampToYMD(dateTime.millisecondsSinceEpoch);
    if(yesterday == date){
      return sprintf(LanguageLocalizations.of(context).last_login_in_day,["1"]);
    }
    return sprintf(LanguageLocalizations.of(context).last_login_in_day,[(dateTime.difference(lastLogin)).inDays.toString()]);
  }
}


Future<void> uploadWallets() async {
  List<Object?>? list = await DBManager.getConfig(DBManager.KEY_ACCOUNT);
  list?.forEach((element) async {
    if(element is String){
      Account account = Account.fromJson(jsonDecode(element));
      try{
        if(account.uploaded != true){
          if(!TextUtils.isEmpty(account.address)){
            await Api().addAddress(account.address!,account.name,account.avatar?.startsWith("http") == true ? account.avatar : null);
            account.uploaded = true;
            DBManager.saveAccount(account);
          }
        }
      }catch(e){

      }
    }
  });
}

void copyText(BuildContext context,String? text){
  if(TextUtils.isEmpty(text)){
    showSuccess(context, LanguageLocalizations.of(context).copy_failed);
    return;
  }
  Clipboard.setData(ClipboardData(text:text!));
  showSuccess(context, LanguageLocalizations.of(context).copy_success);
}

Future<XFile?> compressAndGetFile(File file) async {
  var dir = await getTemporaryDirectory();
  var targetPath = dir.absolute.path +"/"+DateTime.now().millisecondsSinceEpoch.toString()+ ".jpg";
  var result = await FlutterImageCompress.compressAndGetFile(
    file.path, targetPath,
    quality: 50,
  );
  return result;
}


Color getNodeSpeedColor(int index){
  if(index < 0 )index = 0;
  if(index > 3 )index = 3;
  var colors = [ColorStyle.green,ColorStyle.orange,ColorStyle.red,ColorStyle.gray];
  return colors[index];
}


String simplifyTokenAmount(String? amount){
    amount = num.parse(amount ?? "0").toStringAsFixed(7);
    return Decimal.parse(amount.substring(0,amount.length-1)).toString();
}

String timestampToYMDHMS(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("yyyy-MM-dd HH:mm:ss").format(time);
}

String timestampToYMDHM(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("yyyy-MM-dd HH:mm").format(time);
}

String timestampToYMD(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("yyyy-MM-dd").format(time);
}


String timestampToMD(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("MM-dd").format(time);
}


String timestampToHMMD(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("HH:mm MM/dd").format(time);
}
String timestampToMMddHHmm(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("MM-dd HH:mm").format(time);
}
String timestampToHM(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("HH:mm").format(time);
}

String timestampToHMS(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("HH:MM:SS").format(time);
}

String reckonTimestampToHMS(int time) {

    int countTime = time ~/ 1000;

    int hour = (countTime ~/ 3600) % 24;
    int minute = countTime % 3600 ~/60;
    int second = countTime % 60;

    var str = '';
    if (hour > 0) {
      str = str + hour.toString()+':';
    }

    if (minute / 10 < 1) {
      str = str + '0' + minute.toString() + ":";
    } else {
      str = str + minute.toString() + ":";
    }

    if (second / 10 < 1) {
      str = str + '0' + second.toString();
    } else {
      str = str + second.toString();
    }

    return str;

}

String getSizeString({int bytes = 0, int decimals = 0}) {
  if(bytes == 0){
    return "0B";
  }
  const suffixes = ["B", "KB", "MB", "GB", "TB"];
  var i = (log(bytes) / log(1024)).floor();
  return ((bytes / pow(1024, i)).toStringAsFixed(decimals)) + suffixes[i];
}

String? substringText(String? text,{int length = 10}){
  if(text == null || text.length <= length){
    return text;
  }
  var t = text.substring(text.length - length,text.length);
  return "..."+t;
}
String formatTokenBalance(BigInt balance, int precision) {
  // 获取 10^precision
  BigInt divisor = BigInt.from(10).pow(precision);

  // 使用整数运算保留指定精度的小数部分
  BigInt wholePart = balance ~/ divisor; // 获取整数部分
  BigInt fractionalPart = balance % divisor; // 获取余数部分

  // 转换余数部分为小数
  String fractionalString = fractionalPart.toString().padLeft(precision, '0');

  // 组装结果
  String formattedBalance = '$wholePart.$fractionalString';

  // 返回格式化后的余额
  return formattedBalance;
}

BuildContext getCurrentContext(){
  return navigatorKey.currentState!.overlay!.context;
}


Future<bool> isNetworking() async {
  final connectivityResult = await (Connectivity().checkConnectivity());
  return connectivityResult != ConnectivityResult.none;
  return true;
}

Future<void> showOpenEnvelope(BuildContext context,Message? message,{Session? session}) async {
  try{
    showLoading(context);
    var detail = await Api(context).envelopeDetail(Global.profile.currentAccount?.address, message?.extras["redpacketNum"].toString());
    Navigator.of(context).pop();
    if(detail["count"] >= detail["totalCount"]){
      message?.envelopeOpened = true;
      message?.event = 2;
      DBManager.saveMessageObject(message!);
    }
    showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: EdgeInsets.all(0),
          backgroundColor: ColorStyle.transparent,
          content: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: MediaQuery.of(context).size.width * 0.7,
                  height: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                      color: ColorStyle.red,
                      borderRadius: BorderRadius.circular(10)
                  ),
                  padding: EdgeInsets.fromLTRB(15, 30, 15, 30),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          MessageAvatar(message),
                          Container(width: 10,),
                          Text(sprintf(LanguageLocalizations.of(context).master_envelope,[message?.fromName ?? ""]),style: TextStyle(color: ColorStyle.yellow)),
                          Container(width: 5,),
                          if(detail["type"] == 2)Container(
                            alignment: Alignment.center,
                            padding: EdgeInsets.all(3),
                            child: Text(LanguageLocalizations.of(context).compete,style: TextStyle(fontSize: 11,color: ColorHolder.text),),
                            decoration: BoxDecoration(
                              color: ColorStyle.yellow_dark,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          )
                        ],
                      ),
                      Container(height: 10,),
                      if(detail["status"] == 0)Text(message?.content ?? "",style: TextStyle(fontSize: 20,color: ColorStyle.yellow),),
                      if(detail["status"] == 1)Text(LanguageLocalizations.of(context).envelope_receive_finish,style: TextStyle(fontSize: 20,color: ColorStyle.yellow),),
                      Expanded(
                          child: Container(height: 10,)
                      ),

                      if(detail["claimAmount"] != null) Container(
                        child: Text(LanguageLocalizations.of(context).already_snatched,style: TextStyle(fontSize: 20,color: ColorStyle.yellow),),
                      ),

                      if(detail["status"] == 0 && detail["claimAmount"] == null) Container(
                        width: 70,
                        child: SmartButton(
                          text: LanguageLocalizations.of(context).open,
                          radius: 100,
                          height: 70,
                          fontSize: 24,
                          textColor: ColorStyle.black.withAlpha(100),
                          backgroundColor: ColorStyle.yellow,
                          focusColor: ColorStyle.orange,
                          onPressed: () async {
                            try{
                              showLoading(context);
                              var result = await Api(context).envelopeClaimSign(Global.profile.currentAccount?.address,message?.extras["redpacketNum"].toString());
                              Navigator.of(context).pop();
                              result["receive"] = true;
                              result["request"] = "receive";
                              showInfoConfirm(context, LanguageLocalizations.of(context).apply_info_sign,
                                  cancel: LanguageLocalizations.of(context).denial,hideButton: true,backgroundColor: ColorHolder.background,customWidget: SignEnvelopeView(data: result,callback:(value) async {
                                    if(value == true){
                                      showIdentityVerification(context,onResult: (value) async {
                                        if(value == true){
                                          showLoading(context);
                                          var receive = await Envelope.receive(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.getDecodePrivateKey(), result);
                                          Future.delayed(Duration(milliseconds: 5000),() async{
                                            Navigator.of(context).pop();
                                            if(receive != null && receive.startsWith("0x")){
                                              message?.envelopeOpened = true;
                                              DBManager.saveMessageObject(message!);
                                              message.event = 2;
                                              var detail = await Api().envelopeDetail(Global.profile.currentAccount?.address, message.extras["redpacketNum"].toString());
                                              WebSocketManager.sendMessageNotification(message);
                                              MessageManager.sendMessage(context, "", session,extras: {
                                                "fromName":Global.profile.currentAccount?.name,
                                                "envelopeMaster":message.from,
                                                "redpacketNum":message.extras["redpacketNum"].toString(),
                                                "envelopeCount":detail["totalCount"],
                                                "envelopeReceiveCount":detail["count"],
                                              },msgType: 22,save: message.from == Global.profile.currentAccount?.address);
                                              Navigator. of(context).pop();
                                              Navigator.of(context).pushNamed("envelope_detail",arguments: {"message":message});
                                            }else{
                                              showWeb3Error(context, receive);
                                            }
                                          });

                                        }

                                      });
                                    }
                                  },));

                            }catch(e){
                              Navigator.of(context).pop();
                              if(e.toString().contains("3007")){
                                showError(context, LanguageLocalizations.of(context).already_snatched);
                              }
                            }
                          },
                        ),
                      ),

                      Container(height: 20,),

                      GestureDetector(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(LanguageLocalizations.of(context).envelope_detail,style: TextStyle(fontSize: 14,color: ColorStyle.yellow,fontWeight: FontWeight.bold),),
                            Icon(Icons.arrow_forward_ios,color: ColorStyle.yellow,size: 14,)
                          ],
                        ),
                        onTap: (){
                          Navigator.of(context).pushNamed("envelope_detail",arguments: {"message":message});
                        },
                      ),


                    ],
                  ),
                ),

                Container(height: 20,),

                GestureDetector(
                  child: Image.asset("images/icon_close_circle.png"),
                  onTap: (){
                    Navigator.of(context).pop();
                  },
                )

              ],
            ),
          ),
        );
      },
    );
  }catch(e){
    Navigator.of(context).pop();
  }

}


void showWeb3Error(BuildContext context,dynamic result){
  if(result?.toString().contains("32000") == true){
    showError(context, LanguageLocalizations.of(context).insufficient_gas_fee);
  }else if(result?.toString().contains("Insufficient balance") == true){
    showError(context, LanguageLocalizations.of(context).insufficient_balance);
  }else{
    showError(context, LanguageLocalizations.of(context).transfer_failed);
  }
}


String getMessageText(Message? message){
  var lastMessage = "";
  if(message == null)return lastMessage;
  switch(message.msgType!){
    case 1:
    case 25:
    case 26:
      lastMessage = message.content!;
      break;
    case 3:
      lastMessage = "[${LanguageLocalizations.of(getCurrentContext()).file}]";
      break;
    case 4:
      lastMessage = "[${LanguageLocalizations.of(getCurrentContext()).voice}]";
      break;
    case 5:
      lastMessage = "[${LanguageLocalizations.of(getCurrentContext()).video}]";
      break;
    case 6:
      lastMessage = "[${LanguageLocalizations.of(getCurrentContext()).picture}]";
      break;
    case 9:
      lastMessage = "[${LanguageLocalizations.of(getCurrentContext()).business_card}]";
      break;
    case 10:
      lastMessage = "[${LanguageLocalizations.of(getCurrentContext()).transfer}]";
      break;
    case 17:
    case 19:
      lastMessage = "[${LanguageLocalizations.of(getCurrentContext()).voice_call}]";
      break;
    case 18:
    case 20:
      lastMessage = "[${LanguageLocalizations.of(getCurrentContext()).video_call}]";
      break;
    case 21:
      lastMessage = "[${LanguageLocalizations.of(getCurrentContext()).envelope}]";
      break;
  }
  return lastMessage;
}

String? subString(String? text,int length){
  if(TextUtils.isEmpty(text)){
    return null;
  }
  if(text!.length > length){
    return text.substring(0,length)+"...";
  }
  return text;
}



