import 'dart:convert';
import 'dart:math';


import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:blockchain_utils/blockchain_utils.dart';
import 'package:http/http.dart' as http;

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/models/account.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_js/flutter_js.dart';
import 'package:on_chain/on_chain.dart';
import 'package:on_chain/tron/tron.dart' as tron;
import 'package:bip39/bip39.dart' as bip39;
import 'package:bip32/bip32.dart' as bip32;

import 'package:grpc/grpc_or_grpcweb.dart' as grpc;
import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:hex/hex.dart';
import 'package:web3dart/crypto.dart';
import 'package:web3dart/web3dart.dart';

import 'api.dart';

class TronWallet{

  // static String rpcUrl = "https://api.trongrid.io";
  static String rpcUrl = "https://api.trongrid.io";
  // static String rpcUrl = "https://api.shasta.trongrid.io/jsonrpc";

  static final JavascriptRuntime javascriptRuntime = getJavascriptRuntime(forceJavascriptCoreOnAndroid: false);

  static bool isAddress(String? address){
    if(TextUtils.isEmpty(address)){
      return false;
    }
    try{
      final tronAddress = TronAddress(address!);
      return true;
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

  static String? createPublicAddress(String? privateKey,{String? name}){
    if(TextUtils.isEmpty(privateKey)){
      return null;
    }
    try{
      final TronPrivateKey tronPrivateKey = TronPrivateKey(privateKey!);
      // try{
      //   Api().addAddress(tronPrivateKey.publicKey().toAddress().toAddress(),name,null);
      // }catch(e){
      //
      // }
      return tronPrivateKey.publicKey().toAddress().toAddress();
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
    final child1 = root.derivePath("m/44'/195'/0'/0/0");
    return bytesToHex(child1.privateKey!.toList());
  }



  static String? createAddressByPrivateKey(String? privateKey){
    if(privateKey == null){
      return null;
    }
    final TronPrivateKey prv = TronPrivateKey(privateKey);
    final publicKey = prv.publicKey();
    final address = publicKey.toAddress();
    return address.toHex();
  }


  static Future<String> getBalance(String? rpcUrl,String? address) async {
    if(TextUtils.isEmpty(address)){
      return "0.0";
    }
    Dio dio = Dio();
    try {
      var response = await dio.get("${rpcUrl}/v1/accounts/${address}");
      var data = response.data["data"];
      logPrint(jsonEncode(data));
      if(response.data["success"] == true && response.data["data"].length > 0){
        var balance = response.data["data"][0]["balance"] / 1000000;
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

  // static Future<String> getBalance2(String? address) async {
  //   if(TextUtils.isEmpty(address)){
  //     return "0.0";
  //   }
  //   try {
  //     return Web3Wallet.getBalance(rpcUrl, address);
  //   } catch (e) {
  //     print(e);
  //     return "0.0";
  //   }
  // }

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


  static Future<String> getTokenBalanceV2(String? rpcUrl,String? address,String? contractAddress) async {
    if(address == null){
      return "0.0";
    }
    Dio dio = Dio();
    try {
      var response = await dio.get("https://apilist.tronscan.org/api/account?address=${address}&includeToken=true");
      if(response.data["trc20token_balances"] != null && response.data["trc20token_balances"].length > 0){
        var balance = "0.0";
        (response.data["trc20token_balances"] as List).forEach((element) {
          if(element["tokenId"].toString() == contractAddress){
            // var b = num.parse(element["balance"]) / pow(10, element["tokenDecimal"]);
            var b = num.parse(element["balance"]);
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
    Dio dio = Dio();
    try {
      var data = {};
      data["owner_address"] = account.getAddress();
      // data["owner_address"] = "TZ4UXDV5ZhNW7fb2AMSbgfAEZ7hWsnYS2g";
      data["to_address"] = toAddress;
      data["amount"] = BigInt.tryParse(amount)?.toInt();
      data["visible"] = true;
      var response = await dio.post("${rpcUrl}/wallet/createtransaction",data: data,
          options: Options(
              contentType: "application/json",
              headers: { "Content-Type": "application/json",}
              )
      );
      // var response = await dio.post("https://api.shasta.trongrid.io/wallet/createtransaction",data: data,
      //     options: Options(
      //         contentType: "application/json",
      //         headers: { "Content-Type": "application/json",}
      //         )
      // );
      if (response.statusCode == 200) {
        var txID = response.data["txID"];
        var rawData = response.data["raw_data"];
        var rawDataHex = response.data["raw_data_hex"];
        var sign = await broadcastTransaction(rpcUrl, rawData,rawDataHex, account.getDecodePrivateKey());
        // var sign = await getTransactionSign(rpcUrl, rawData,rawDataHex, account.getDecodePrivateKey());
      }else{
        return null;
      }
    } catch (e) {
      print(e);
      return "0.0";
    }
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


  static Future<dynamic> sendTransactionV2(String? rpcUrl,Account? account,String? toAddress,dynamic amount) async {
    if(TextUtils.isEmpty(rpcUrl) || account == null || toAddress == null){
      return {};
    }

    final TronPrivateKey tronPrivateKey = TronPrivateKey(createPrivateKey(account.getDecodeMnemonic()!)!);

    final rpc = TronProvider(TronHTTPProvider(url: rpcUrl!));
    final ownerAddress = tronPrivateKey.publicKey().toAddress();
    final receiverAddress = TronAddress(toAddress);

    final transferContract = TransferContract(
      amount: TronHelper.toSun(amount),
      ownerAddress: ownerAddress,
      toAddress: receiverAddress,
    );

    final request = await rpc.request(TronRequestCreateTransaction.fromContract(
        transferContract,
        visible: false));
    if (!request.isSuccess) {
      var resultObj = {};
      resultObj["status"] = 1;
      resultObj["tx"] = "";
      resultObj["msg"] = request.error ?? request.respose;
      return resultObj;
    }
    final rawTr = request.transactionRaw!.copyWith(feeLimit: TronHelper.toSun("1"));
    final sign = tronPrivateKey.sign(rawTr.toBuffer());
    final transaction = tron.Transaction(rawData: rawTr, signature: [sign]);
    final raw = BytesUtils.toHexString(transaction.toBuffer());
    var result = await rpc.request(TronRequestBroadcastHex(transaction: raw));
    if(result.isSuccess){
      logPrint(result.txId);
      var resultObj = {};
      resultObj["status"] = 0;
      resultObj["tx"] = result.txId;
      resultObj["msg"] = "";
      return resultObj;
    }else{
      logPrint(result.error);
      var resultObj = {};
      resultObj["status"] = 1;
      resultObj["tx"] = "";
      resultObj["msg"] = result.error ?? result.respose;
      return resultObj;
    }


  }


  static Future<dynamic> sendTokenTransactionV2(String? rpcUrl,Account? account,String? toAddress,dynamic amount,String? contractAddress, int? decimalNum) async {
    if(TextUtils.isEmpty(rpcUrl) || account == null || TextUtils.isEmpty(toAddress) || amount == null || TextUtils.isEmpty(contractAddress)){
      return null;
    }

    final TronPrivateKey tronPrivateKey = TronPrivateKey(createPrivateKey(account.getDecodeMnemonic()!)!);
    logPrint(tronPrivateKey.publicKey().toAddress().toAddress());

    final rpc = TronProvider(TronHTTPProvider(url: rpcUrl!));
    final ownerAddress = tronPrivateKey.publicKey().toAddress();
    final receiverAddress = TronAddress(toAddress!);


    // Define the TRC-20 transfer function fragment.
    final trc20Transfer = AbiFunctionFragment.fromJson({
      "inputs": [
        {"internalType": "address","baseType": "address", "name": "to", "type": "address"},
        {"internalType": "uint256","baseType": "uint256", "name": "amount", "type": "uint256"}
      ],
      "constant":false,
      "name": "transfer",
      "payable":false,
      "outputs": [
        {"internalType": "bool","baseType": "bool", "name": "", "type": "bool"}
      ],
      "stateMutability": "nonpayable",
      "type": "function"
    }, true);
    BigInt? amountValue;
    if(decimalNum! > 10){
      amountValue = BigInt.from(num.parse(amount ?? "0") * pow(10, decimalNum-10));
      amountValue = amount * BigInt.from(pow(10, 10));
    }else{
      amountValue = BigInt.from(num.parse(amount ?? "0") * pow(10, decimalNum));
    }

    final transferParams = [receiverAddress, amountValue];

    final encodedParams = trc20Transfer.encodeHex(transferParams);

    // var smartContract = TronRequestTriggerSmartContract
    //     .fromMethod(
    //     ownerAddress: ownerAddress,
    //     contractAddress: TronAddress(contractAddress!),
    //     function: trc20Transfer,
    //     params: transferParams,
    // );


    // final contract = TriggerSmartContract(
    //     ownerAddress: ownerAddress,
    //     contractAddress: TronAddress(contractAddress!),
    //     data: trc20Transfer.encode(transferParams));


    final estimateContract = await rpc.request(
        TronRequestTriggerSmartContract(
          ownerAddress: ownerAddress,
          contractAddress: TronAddress(contractAddress!),
          data: encodedParams
        )
    );
    if (!estimateContract.isSuccess) {
      logPrint(estimateContract.error);
      var resultObj = {};
      resultObj["status"] = 1;
      resultObj["tx"] = "";
      resultObj["msg"] = estimateContract.error ?? estimateContract.respose;
      return resultObj;
    }

    final rawTr = estimateContract.transactionRaw!.copyWith(feeLimit: TronHelper.toSun("50"));
    final sign = tronPrivateKey.sign(rawTr.toBuffer());
    final transaction = tron.Transaction(rawData: rawTr, signature: [sign]);

    // return await broadcastTransactionV2(rpcUrl, transaction.toHex);

    var result = await rpc.request(TronRequestBroadcastHex(transaction: transaction.toHex));
    if(result.isSuccess){
      logPrint(result.txId);
      var resultObj = {};
      resultObj["status"] = 0;
      resultObj["tx"] = result.txId;
      resultObj["msg"] = "";
      return resultObj;
    }else{
      logPrint(result.error);
      var resultObj = {};
      resultObj["status"] = 1;
      resultObj["tx"] = "";
      resultObj["msg"] = result.error ?? result.respose;
      return resultObj;
    }


  }



  static Future<dynamic> triggerSmartContract(String? rpcUrl,String? ownerAddress,String? contractAddress,String? functionSelector,dynamic parameter,BigInt? feeLimit,BigInt? callValue) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(ownerAddress) || TextUtils.isEmpty(contractAddress)){
      return null;
    }
    Dio dio = Dio();
    try {
      var data = {};
      data["owner_address"] = ownerAddress;
      data["contract_address"] = contractAddress;
      data["function_selector"] = functionSelector;
      data["parameter"] = parameter;
      data["fee_limit"] = feeLimit;
      data["call_value"] = callValue;
      data["visible"] = true;
      var response = await dio.post("${rpcUrl}/wallet/triggersmartcontract",data: data,
          options: Options(
              contentType: "application/json",
              headers: { "Content-Type": "application/json",}
              )
      );
      if (response.statusCode == 200) {
        return response.data;
      }else{
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }


  static Future<dynamic> broadcastTransaction(String? rpcUrl,dynamic rawData,String? rawDataHex,String? privateKey) async {
    if(TextUtils.isEmpty(rpcUrl) || rawData == null || TextUtils.isEmpty(privateKey)){
      return null;
    }
    Dio dio = Dio();
    try {
      var data = {};
      data["raw_data"] = rawData;
      data["raw_data_hex"] = rawDataHex;
      var response = await dio.post("${rpcUrl}/wallet/broadcasttransaction",data: data,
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

  static Future<dynamic> broadcastTransactionV2(String? rpcUrl,String? hex) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(hex)){
      return null;
    }
    Dio dio = Dio();
    try {
      var data = {};
      data["transaction"] = hex;
      var response = await dio.post("${rpcUrl}/wallet/broadcasthex",data: data,
          options: Options(
              contentType: "application/json",
              headers: { "Content-Type": "application/json",}
              )
      );
      if (response.statusCode == 200) {
        logPrint("broadcastTransactionV2 ${response.data}");
        if(response.data["result"] == true){
          var resultObj = {};
          resultObj["status"] = 0;
          resultObj["tx"] = response.data["txid"];
          resultObj["msg"] = "";
          return resultObj;
        }else{
          var resultObj = {};
          resultObj["status"] = 1;
          resultObj["tx"] = "";
          resultObj["msg"] = response.data["message"];
          return resultObj;
        }
      }else{
        var resultObj = {};
        resultObj["status"] = 1;
        resultObj["tx"] = "";
        resultObj["msg"] = "";
        return resultObj;
      }
    } catch (e) {
      print(e);
      var resultObj = {};
      resultObj["status"] = 1;
      resultObj["tx"] = "";
      resultObj["msg"] = "";
      return resultObj;
    }
  }




  static final payableContractTest = {
    "entrys": [
      {
        "outputs": [
          {"type": "uint256"},
          {"type": "uint256"}
        ],
        "name": "PayWithTRX",
        "stateMutability": "Payable",
        "type": "Function"
      },
      {
        "outputs": [
          {"type": "uint256"},
          {"type": "uint256"}
        ],
        "name": "PayWithTrc10",
        "stateMutability": "Payable",
        "type": "Function"
      },
      {
        "inputs": [
          {"name": "toAddress", "type": "address"},
          {"name": "id", "type": "trcToken"},
          {"name": "amount", "type": "uint256"}
        ],
        "name": "TransferTokenTo",
        "stateMutability": "Payable",
        "type": "Function"
      },
      {
        "outputs": [
          {"type": "uint256"}
        ],
        "inputs": [
          {"type": "address"}
        ],
        "name": "orderTokenValues",
        "stateMutability": "View",
        "type": "Function"
      },
      {
        "outputs": [
          {"type": "uint256"}
        ],
        "inputs": [
          {"type": "address"}
        ],
        "name": "orderValue",
        "stateMutability": "View",
        "type": "Function"
      }
    ]
  };

}

class TronHTTPProvider implements TronServiceProvider {

  TronHTTPProvider(
      {required this.url,
        http.Client? client,
        this.defaultRequestTimeout = const Duration(seconds: 30)})
      : client = client ?? http.Client();
  @override
  final String url;
  final http.Client client;
  final Duration defaultRequestTimeout;

  @override
  Future<Map<String, dynamic>> get(TronRequestDetails params,
      [Duration? timeout]) async {
    final response = await client.get(Uri.parse(params.url(url)), headers: {
      'Content-Type': 'application/json'
    }).timeout(timeout ?? defaultRequestTimeout);
    final data = json.decode(response.body) as Map<String, dynamic>;
    return data;
  }

  @override
  Future<Map<String, dynamic>> post(TronRequestDetails params,
      [Duration? timeout]) async {
    final response = await client
        .post(Uri.parse(params.url(url)),
        headers: {'Content-Type': 'application/json'},
        body: params.toRequestBody())
        .timeout(timeout ?? defaultRequestTimeout);
    final data = json.decode(response.body) as Map<String, dynamic>;
    return data;
  }


  
}