import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/web3/bitcoin_bdk.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:bitcoin_base/bitcoin_base.dart';
import 'package:blockchain_utils/blockchain_utils.dart';
import 'package:flutter_bitcoin/flutter_bitcoin.dart';
import 'package:http/http.dart' as http;

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/models/account.dart';
import 'package:dio/dio.dart';
import 'package:on_chain/on_chain.dart';
import 'package:bip39/bip39.dart' as bip39;
import 'package:bip32/bip32.dart' as bip32;

import 'package:hex/hex.dart';
import 'package:web3dart/crypto.dart';

import 'api.dart';

class BitcoinWallet{

  static String rpcUrl = "https://go.getblock.io/c946fd895a3e4d828914733746c2d3db";
  static String _taprootPath = "m/86'/0'/0'/0/0";
  static String _legacyPath = "m/44'/0'/0'/0/0";


  static bool isAddress(String? address){
    if(TextUtils.isEmpty(address)){
      return false;
    }
    try{
      return Address.validateAddress(address!, bitcoin);
    }catch(e){
      return false;
    }
  }

  static String? createAddress(String? mnemonic){
    if(TextUtils.isEmpty(mnemonic)){
      return null;
    }
    final privateKey = createPrivateKey(mnemonic);
    final address = createPublicAddress(privateKey);
    return address;
  }

  static String? createTaprootAddress(String? mnemonic){
    if(TextUtils.isEmpty(mnemonic)){
      return null;
    }
    final privateKey = createPrivateKey(mnemonic);
    final pk = ECPrivate.fromHex(privateKey!);
    return pk.getPublic().toTaprootAddress().toAddress(BitcoinNetwork.mainnet);
  }

  static String? createPublicAddress(String? privateKey,{String? name}){
    if(TextUtils.isEmpty(privateKey)){
      return null;
    }
    try{
      final pk = ECPrivate.fromWif(privateKey!, netVersion: BitcoinNetwork.mainnet.wifNetVer);
      // try{
      //   Api().addAddress(pk.getPublic().toAddress().toAddress(BitcoinNetwork.mainnet),name,null);
      // }catch(e){
      //
      // }
      return pk.getPublic().toAddress().toAddress(BitcoinNetwork.mainnet);
    }catch(e){
      showError(getCurrentContext(), LanguageLocalizations.of(getCurrentContext()).private_key_illegal);
      return null;
    }
  }


  static String? createPrivateKey(String? mnemonic){
    if(TextUtils.isEmpty(mnemonic)){
      return null;
    }

    final seed = bip39.mnemonicToSeed(mnemonic!);
    final root = bip32.BIP32.fromSeed(seed);
    final child1 = root.derivePath(_legacyPath);
    final pk = ECPrivate.fromHex(bytesToHex(child1.privateKey!.toList()));
    return pk.toWif();
  }

  static String? createAddressByPrivateKey(String? privateKey){
    if(privateKey == null){
      return null;
    }
    final pk = ECPrivate.fromWif(privateKey, netVersion: BitcoinNetwork.mainnet.wifNetVer);
    return pk.getPublic().toAddress().toAddress(BitcoinNetwork.mainnet);
  }


  static Future<String?> getCommission(String? rpcUrl,String? address) async {
    if(TextUtils.isEmpty(address)){
      return "0.00015";
    }
    Dio dio = Dio();
    try {
      var feeData = {
        "method": "estimatesmartfee",
        "params": [25],
        "jsonrpc": "2.0",
        "id": DateTime.now().millisecondsSinceEpoch
      };
      var feeResponse = await dio.post(rpcUrl!,data:feeData);
      if(feeResponse.data["result"]!= null){
        return (feeResponse.data["result"]["feerate"]).toString();
      }else{
        return "0.00015";
      }
    } catch (e) {
      print(e);
      return "0.00015";
    }
  }

  static Future<String?> getCommissionV2(String? rpcUrl,String? address) async {
    var fee = "0.00015";
    if(TextUtils.isEmpty(address)){
      return fee;
    }
    try {
      var response = await Api().getFee(address, Global.profile.currentNetwork?.chainNum);
      if(response != null){
        fee = response["bestTransactionFee"];
        logPrint(fee);
        return fee;
      }else{
        return fee;
      }
    } catch (e) {
      print(e);
      return fee;
    }
  }

  static Future<String> getBalance(String? rpcUrl,String? address) async {
    if(TextUtils.isEmpty(address)){
      return "0.0";
    }
    Dio dio = Dio();
    try {
      // var response = await dio.get("https://blockchain.info/balance?active=${address}");
      var response = await Api().getBalance(address, Global.profile.currentNetwork?.chainNum);
      if(response != null){
        var balance = response["balance"];
        logPrint(balance.toString());
        return balance.toString();
      }else{
        return "0.0";
      }
    } catch (e) {
      print(e);
      return "0.0";
    }
  }

  static Future<String> getBalanceV2() async {
    var bitcoinBdk = BitcoinBdk();
    bitcoinBdk.blockchain = await bitcoinBdk.lib.initializeBlockchain(false);
    var aliceMnemonic = await bitcoinBdk.lib.createMnemonicWithString('${Global.profile.currentAccount?.getDecodeMnemonic()}');
    var descriptor = await bitcoinBdk.lib.createDescriptor(aliceMnemonic);
    var aliceWallet = await bitcoinBdk.lib.restoreWallet(descriptor);
    bitcoinBdk.aliceWallet = aliceWallet;
    bitcoinBdk.lib.sync(bitcoinBdk.blockchain!, bitcoinBdk.aliceWallet);
    var balance = await bitcoinBdk.getBalance(bitcoinBdk.aliceWallet);
    logPrint("getBalanceV2");
    logPrint(balance.total.toString());
    return balance.total.toString();
  }

  static Future<String> getBalanceV3(String? rpcUrl,String? address) async {
    Dio dio = Dio();
    num balance = 0;
    try {
      var unspentResponse = await dio.get("https://blockchain.info/unspent?active=${address}");
      if(unspentResponse.data["unspent_outputs"] == null || unspentResponse.data["unspent_outputs"].length == 0){
        var resultObj = {};
        resultObj["status"] = 1;
        resultObj["tx"] = "";
        resultObj["msg"] = "";
        return "0.0";
      }
      for(int i = 0;i<unspentResponse.data["unspent_outputs"].length;i++){
        var item = unspentResponse.data["unspent_outputs"][i];
        var value = item["value"] as int;
        if(item["confirmations"] > 0){
          balance = balance + value;
        }
      }
    } catch (e) {
      return "0.0";
    }
    return (balance / pow(10, 8)).toString();
  }

  static Future<String> getTokenBalance(String? rpcUrl,String? address,String? contractAddress) async {
    if(address == null){
      return "0.0";
    }
    Dio dio = Dio();
    try {
      var response = await dio.get("${rpcUrl}/v1/accounts/${address}");
      if(response.data["success"] == true && response.data["data"].length > 0 && response.data["data"][0]["trc20"].length > 0){
        var balance = "0.0";
        (response.data["data"][0]["trc20"] as List).forEach((element) {
          var b = element[contractAddress];
          if(b != null){
            // balance = (num.parse(b) / pow(10, 18)).toString();
            balance = b.toString();
          }
        });
        return balance;
      }else{
        return "0.0";
      }
    } catch (e) {
      print(e);
      return "0.0";
    }
  }

  static Future<dynamic> sendTransaction(String? rpcUrl,Account? account,String? toAddress,dynamic amount) async {
    if(TextUtils.isEmpty(rpcUrl) || account == null || TextUtils.isEmpty(toAddress) || amount == null){
      return null;
    }
    const network = BitcoinNetwork.mainnet;

    Dio dio = Dio();
    try {
      final alice = ECPair.fromWIF(account.getDecodePrivateKey()!);
      // var unspentResponse = await dio.get("https://blockchain.info/unspent?active=${account.getAddress()}");
      var unspentResponse = await Api().getUTXO(account.getAddress(), Global.profile.currentNetwork?.chainNum);

      if(unspentResponse == null || unspentResponse.length == 0){
        var resultObj = {};
        resultObj["status"] = 1;
        resultObj["tx"] = "";
        resultObj["msg"] = "";
        return resultObj;
      };
      final txb = new TransactionBuilder();
      txb.setVersion(2);
      num balance = 0;


      var feeResponse = await getCommissionV2(rpcUrl, account.getAddress());
      logPrint("feeResponse");
      print(feeResponse);
      var disburse = ((num.parse(amount) + num.parse(feeResponse!)) * pow(10, 8)).toInt();
      BigInt disburseAmount = BigInt.parse(disburse.toString());
      var needAmount = disburseAmount.toInt();
      List outputs = [];
      for(int i = 0;i<unspentResponse.length;i++){
        var item = unspentResponse[i];
        var value = (num.parse(item["unspentAmount"]) * pow(10, 8)).toInt();
        if(needAmount > 0 && item["confirm"] >= 2){
          balance = balance + value;
          txb.addInput(item["txid"], num.parse(item["index"]).toInt());
          needAmount = needAmount - value;
          outputs.add(item);
        }
      }
      txb.addOutput(toAddress, BigInt.from(num.parse(amount) * pow(10, 8)).toInt());
      logPrint(balance);
      logPrint("disburse");
      logPrint(disburse);
      int change = balance.toInt() - disburse;
      if(change < 0){
        var resultObj = {};
        resultObj["status"] = 1;
        resultObj["tx"] = "";
        resultObj["msg"] = "Insufficient balance";
        return resultObj;
      }
      txb.addOutput(account.getAddress(), change);
      outputs.forEach((element) {
        txb.sign(vin: outputs.indexOf(element), keyPair: alice);
      });
      print(change);


      var txId = txb.buildIncomplete().toHex();
      logPrint("transactionId");
      logPrint(txId);
      var data = {
        "method": "sendrawtransaction",
        "params": [txId],
        "jsonrpc": "2.0",
        "id": DateTime.now().millisecondsSinceEpoch
      };
      var transactionResponse = await dio.post(rpcUrl!,data: data,);
      var transactionResponseData = transactionResponse.data;
      logPrint("transactionResponseData");
      logPrint(jsonEncode(transactionResponseData));
      var resultObj = {};
      if(transactionResponseData["error"] == null){
        resultObj["status"] = 0;
        resultObj["tx"] = transactionResponseData["result"];
        resultObj["msg"] = "";
      }else{
        resultObj["status"] = 1;
        resultObj["tx"] = "";
        resultObj["msg"] = transactionResponseData["error"];
      }
      return resultObj;
    } catch (e) {
      logPrint("responseDataError");
      print(e.toString());
      var resultObj = {};
      resultObj["status"] = 1;
      resultObj["tx"] = "";
      resultObj["msg"] = "";
      return resultObj;
    }
  }

  static Future<dynamic> sendTransactionV2(String? rpcUrl,Account? account,String? toAddress,dynamic amount) async {
    if(TextUtils.isEmpty(rpcUrl) || account == null || TextUtils.isEmpty(toAddress) || amount == null){
      return null;
    }
    const network = BitcoinNetwork.mainnet;

    Dio dio = Dio();
    try {
      final alice = ECPair.fromWIF(account.getDecodePrivateKey()!);
      var unspentResponse = await dio.get("https://blockchain.info/unspent?active=${account.getAddress()}");
      // var unspentResponse = await Api().getUTXO(account.getAddress(), Global.profile.currentNetwork?.chainNum);

      if(unspentResponse.data["unspent_outputs"] == null || unspentResponse.data["unspent_outputs"].length == 0){
        var resultObj = {};
        resultObj["status"] = 1;
        resultObj["tx"] = "";
        resultObj["msg"] = "";
        return resultObj;
      }
      final txb = new TransactionBuilder();
      txb.setVersion(2);
      num balance = 0;


      var feeResponse = await getCommissionV2(rpcUrl, account.getAddress());
      logPrint("feeResponse");
      print(feeResponse);
      var disburse = ((num.parse(amount) + num.parse(feeResponse!)) * pow(10, 8)).toInt();
      BigInt disburseAmount = BigInt.parse(disburse.toString());
      var needAmount = disburseAmount.toInt();
      List outputs = [];
      for(int i = 0;i<unspentResponse.data["unspent_outputs"].length;i++){
        var item = unspentResponse.data["unspent_outputs"][i];
        var value = item["value"] as int;
        if(needAmount > 0 && item["confirmations"] >= 6){
          balance = balance + value;
          txb.addInput(item["tx_hash_big_endian"], item["tx_output_n"]);
          needAmount = needAmount - value;
          outputs.add(item);
        }
      }
      txb.addOutput(toAddress, BigInt.from(num.parse(amount) * pow(10, 8)).toInt());
      logPrint(balance);
      logPrint("disburse");
      logPrint(disburse);
      int change = balance.toInt() - disburse;
      if(change < 0){
        var resultObj = {};
        resultObj["status"] = 1;
        resultObj["tx"] = "";
        resultObj["msg"] = "Insufficient balance";
        return resultObj;
      }
      txb.addOutput(account.getAddress(), change);
      outputs.forEach((element) {
        txb.sign(vin: outputs.indexOf(element), keyPair: alice);
      });
      print(change);


      var txId = txb.buildIncomplete().toHex();
      logPrint("txId");
      print(txId);
      var data = {
        "method": "sendrawtransaction",
        "params": [txId],
        "jsonrpc": "2.0",
        "id": DateTime.now().millisecondsSinceEpoch
      };
      var transactionResponse = await dio.post(rpcUrl!,data: data,);
      var transactionResponseData = transactionResponse.data;
      logPrint("transactionResponseData");
      logPrint(jsonEncode(transactionResponseData));
      var resultObj = {};
      if(transactionResponseData["error"] == null){
        resultObj["status"] = 0;
        resultObj["tx"] = transactionResponseData["result"];
        resultObj["msg"] = "";
      }else{
        resultObj["status"] = 1;
        resultObj["tx"] = "";
        resultObj["msg"] = transactionResponseData["error"];
      }
      return resultObj;
    } catch (e) {
      logPrint("responseDataError");
      print(e.toString());
      var resultObj = {};
      resultObj["status"] = 1;
      resultObj["tx"] = "";
      resultObj["msg"] = "";
      return resultObj;
    }
  }

  static Future<dynamic> sendTransactionV3(String? rpcUrl,Account? account,String? toAddress,dynamic amount) async {
    if(TextUtils.isEmpty(rpcUrl) || account == null || TextUtils.isEmpty(toAddress) || amount == null){
      return null;
    }
    const network = BitcoinNetwork.mainnet;

    Dio dio = Dio();
    try {
      var unspentResponse = await dio.get("https://blockchain.info/unspent?active=${account.getAddress()}");
      if(unspentResponse.data["unspent_outputs"] == null || unspentResponse.data["unspent_outputs"].length == 0)return{};
      final alice = ECPair.fromWIF(account.getDecodePrivateKey()!);
      final txb = new TransactionBuilder();
      txb.setVersion(2);
      txb.addInput(unspentResponse.data["unspent_outputs"][0]["tx_hash"], 0);
      // for(int i = 0;i<unspentResponse.data["unspent_outputs"].length;i++){
      // }
      BigInt bigAmount = BigInt.from(num.parse(amount ?? "0") * pow(10, 8));
      txb.addOutput(toAddress, bigAmount.toInt());
      txb.sign(vin: 0, keyPair: alice);


      var txId = txb.build().toHex();
      logPrint("txId");
      print(txId);


    } catch (e) {
      logPrint("responseDataError");
      print(e.toString());
      return {};
    }
    return {};
  }

  static Future<dynamic> sendTokenTransaction(String? rpcUrl,String? formAddress,String? toAddress,dynamic amount,String? contractAddress) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(formAddress) || TextUtils.isEmpty(toAddress) || amount == null){
      return null;
    }

    Dio dio = Dio();
    try {
      var data = {};
      data["owner_address"] = formAddress;
      data["parameter"] = toAddress;
      data["contract_address"] = toAddress;
      data["function_selector"] = "transfer(address,uint256)";
      data["fee_limit"] = 1000000000;
      data["call_value"] = 0;
      data["visible"] = true;
      var response = await dio.post("${rpcUrl}/wallet/createtransaction",data: data,
          options: Options(
              contentType: "application/json",
              headers: { "Content-Type": "application/json",}
              )
      );
      if (response.statusCode == 200) {
        var txID = response.data["txID"];
        var rawData = response.data["raw_data"];
      }else{
        return null;
      }
    } catch (e) {
      print(e);
      return "0.0";
    }
  }

  static Future<dynamic> getTransactionSign(String? rpcUrl,dynamic rawData,String? rawDataHex,String? privateKey) async {
    if(TextUtils.isEmpty(rpcUrl) || rawData == null || TextUtils.isEmpty(privateKey)){
      return null;
    }

    Dio dio = Dio();
    try {
      var data = {};
      data["transaction"] = {};
      data["transaction"]["raw_data"] = rawData;
      data["transaction"]["raw_data_hex"] = rawDataHex;
      data["privateKey"] = privateKey;
      var response = await dio.post("${rpcUrl}/wallet/gettransactionsign",data: data,
          options: Options(
              contentType: "application/json",
              headers: { "Content-Type": "application/json",}
              )
      );
      // var response = await dio.post("https://api.shasta.trongrid.io/wallet/gettransactionsign",data: data,
      //     options: Options(
      //         contentType: "application/json",
      //         headers: { "Content-Type": "application/json",}
      //         )
      // );
      if (response.statusCode == 200) {
        var txID = response.data["txID"];
        var rawData = response.data["raw_data"];
      }else{
        return null;
      }
    } catch (e) {
      print(e);
      return "0.0";
    }
  }



}
