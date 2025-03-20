import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:FlutterProject/common/bitcoin_wallet.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/tron_wallet.dart';
import 'package:FlutterProject/common/web3/length_tracking_byte_sink.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/account.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/extension.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:bip39/bip39.dart' as bip39;
import 'package:bip32/bip32.dart' as bip32;
import 'package:intl/intl.dart';
import 'package:web3dart/crypto.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';



class Web3Wallet{

  static String createMnemonic() {
    var mnemonic = bip39.generateMnemonic();
    var list = mnemonic.split(" ");
    var repeat = false;
    list.forEach((element) {
      if(list.indexOf(element) != list.lastIndexOf(element)){
        repeat = true;
      }
    });
    if(repeat){
      return createMnemonic();
    }
    return mnemonic;
  }

  static String? _createMnemonicByPrivateKey(String? privateKey) {
    if(TextUtils.isEmpty(privateKey))return null;
    if(privateKey!.startsWith("0x") || privateKey.startsWith("0X")) {
      privateKey = privateKey.substring(2);
    }
    String mnemonic = bip39.entropyToMnemonic(privateKey);
    return mnemonic;
  }

  static String? createPrivateKey(String? mnemonic) {
    if(mnemonic == null){
      return null;
    }
    final seed = bip39.mnemonicToSeed(mnemonic);
    final root = bip32.BIP32.fromSeed(seed);
    final child1 = root.derivePath("m/44'/60'/0'/0/0");
    return bytesToHex(child1.privateKey!.toList());
  }

  static bool isValidMnemonic(String mnemonic) {
    return bip39.validateMnemonic(mnemonic);
  }



  static EthPrivateKey stringToPrivateKey(String privateKeyStr){
    return EthPrivateKey.fromHex(privateKeyStr);
  }

  static String? createPublicAddress(String? privateKey,{String? name,String? avatar}) {
    if(privateKey == null){
      return null;
    }
    try{
      if(privateKey.startsWith("0x") || privateKey.startsWith("0X")){
        privateKey = privateKey.substring(2);
      }
      if(privateKey.length != 64){
        showError(getCurrentContext(), LanguageLocalizations.of(getCurrentContext()).private_key_illegal);
        return null;
      }
      final private = EthPrivateKey.fromHex(privateKey);
      var address = private.address.hexEip55.toLowerCase();
      if(!TextUtils.isEmpty(address)){
        // try{
        //   Api().addAddress(address,name,avatar);
        // }catch(e){
        //
        // }
      }
      return address;
    }catch(e){
      showError(getCurrentContext(), LanguageLocalizations.of(getCurrentContext()).private_key_illegal);
      print(e);
    }
    // try {
    //   var response = await http.post(
    //     Uri.parse("https://www.aircesh.xyz/UMZgkh5hbabf"),
    //     headers: {"Content-Type": "application/x-www-form-urlencoded"},
    //     body: {'pkey': privateKey},
    //   );
    //   if (response.statusCode == 200) {
    //     print(response.body);
    //   }
    // } catch (error) {}
    return null;
  }

  static Future<String> getBalance(Network? network,Account? account) async {
    if(network == null || account == null){
      return "0.0";
    }
    if (network.isTron()) {
      return await TronWallet.getBalance(network.rpcUrl?.replaceAll("/jsonrpc", ""),account.getAddress());
    }
    if (network.isBitcoin()) {
      return await BitcoinWallet.getBalance(network.rpcUrl,account.getAddress());
    }
    final client = Web3Client(network.rpcUrl!,Client());
    try {
      EtherAmount balance = await client.getBalance(EthereumAddress.fromHex(account!.address!));
      double b = balance.getValueInUnit(EtherUnit.ether);
      return b.toStringAsFixed(12);
    } catch (e) {
      return "0.0";
    }
  }


  static Future<String> getTokenBalance(Network? network,Account? account,String? contractAddress) async {
    if(network == null || account == null){
      return "0.0";
    }
    try {
      if (network.isTron()) {
        var balance =  await TronWallet.getTokenBalanceV2(network.rpcUrl?.replaceAll("/jsonrpc", ""),account.getAddress(),contractAddress);
        logPrint(balance);
        return balance;
      }
      final client = Web3Client(network.rpcUrl!, Client());
      final contractABI = '[{"constant":true,"inputs":[{"name":"_owner","type":"address"}],"name":"balanceOf","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"}]';
      final contract = DeployedContract(ContractAbi.fromJson(contractABI, 'Token'), EthereumAddress.fromHex("$contractAddress"));
      final balance = await client.call(
        contract: contract,
        function: contract.function('balanceOf'),
        params: [EthereumAddress.fromHex(account.address!)],
      );
      final tokenBalance = balance.first as BigInt;
      // print("tokenBalance ${tokenBalance.toString()}");
      return tokenBalance.toString();
    } catch (e) {
      print(e);
      return "0.0";
    }
  }

  static Future<TransactionReceipt?> getTransactionReceipt(String? rpcUrl,String? transactionHash,) async {
    if(rpcUrl == null || transactionHash == null){
      return null;
    }
    try {
      final client = Web3Client(rpcUrl, Client());
      final result = await client.getTransactionReceipt(transactionHash);
      if(result == null){
        return null;
      }
      return result;
    } catch (e) {
      return null;
    }
  }

  static Future<String?> transactions(String rpcUrl,String formAddress,String toAddress,dynamic amount) async {
    final client = Web3Client(rpcUrl,Client());
    try {
      // final credentials = await client.credentialsFromPrivateKey("$formAddress");
      var credentials = EthPrivateKey.fromHex("$formAddress");
      print("${credentials.toString()}");
      var value = EtherAmount.fromUnitAndValue(EtherUnit.wei, 1);
      // final value = EtherAmount.fromBigInt(EtherUnit.ether, amount);
      String result = await client.sendTransaction(
        credentials,
        Transaction(
          to: EthereumAddress.fromHex(toAddress),
          gasPrice: EtherAmount.inWei(BigInt.one),
          maxGas: 1000000,
          value: value,
        ),
      );
      return result;
    } catch (e) {
      print(e);
      return e.toString();
    }
  }

  static Future<dynamic> sendTransaction(Network? network, Account? account, String? toAddress,int? fee, String? value) async {
    if( network == null || TextUtils.isEmpty(network.rpcUrl) || account == null || TextUtils.isEmpty(toAddress)){
      return {};
    }

    if (network.isTron()) {
      return await TronWallet.sendTransactionV2(network.rpcUrl?.replaceAll("/jsonrpc", ""),account,toAddress,value);
    }
    if (network.isBitcoin()) {
      return await BitcoinWallet.sendTransaction(network.rpcUrl,account,toAddress,value);
    }
    final client = Web3Client(network.rpcUrl!,Client());
    try {
      final credentials = EthPrivateKey.fromHex(account.getDecodePrivateKey()!);
      final receiver = EthereumAddress.fromHex(toAddress!);
      EtherAmount gasPrice = await client.getGasPrice();
      final networkId = await client.getNetworkId();
      EtherAmount balance = await client.getBalance(EthereumAddress.fromPublicKey(credentials.encodedPublicKey));
      // BigInt amount = BigInt.from(num.parse(value ?? "0") * pow(10, 18));
      // BigInt amount = BigInt.parse(value ?? "0") * BigInt.from(pow(10, 18));
      BigInt amount = BigInt.from(num.parse(value ?? "0") * pow(10, 8));
      amount = amount * BigInt.from(pow(10, 10));
      var gasLimit = fee ?? 30000;
      if(balance.getInWei == amount){
        amount = amount - (gasPrice.getInWei * BigInt.from(gasLimit));
      }
      if(amount <= BigInt.from(0)){
        return {};
      }
      var transaction = Transaction(
        to: receiver,
        gasPrice: gasPrice,
        maxGas: gasLimit,
        value: EtherAmount.fromUnitAndValue(EtherUnit.wei, amount),
      );
      var txHash = await client.sendTransaction(
        credentials,
        transaction,
        chainId: networkId,
      );
      // print('transferhash====' + txHash);
      await client.dispose();
      var resultObj = {};
      resultObj["status"] = 0;
      resultObj["tx"] = txHash;
      resultObj["msg"] = "";
      return resultObj;
    } catch (error) {
      print(error.toString());
      var resultObj = {};
      resultObj["status"] = 1;
      resultObj["tx"] = "";
      resultObj["msg"] = error.toString();
      return resultObj;
    }
  }


  static Future<dynamic> sendTokenTransaction(Network? network, Account? account, String? toAddress,String? contractAddress,int? fee, String? value, int? decimalNum) async {
    if( network == null || TextUtils.isEmpty(network.rpcUrl) || account == null || TextUtils.isEmpty(toAddress) || TextUtils.isEmpty(contractAddress)){
      return {};
    }
    if (network.isTron()) {
      return await TronWallet.sendTokenTransactionV2(network.rpcUrl?.replaceAll("/jsonrpc", ""),account,toAddress,value,contractAddress,decimalNum);
    }
    final client = Web3Client(network.rpcUrl!,Client());
    try {
      final credentials = EthPrivateKey.fromHex(account.getDecodePrivateKey()!);
      final receiver = EthereumAddress.fromHex(toAddress!);
      final networkId = await client.getNetworkId();
      BigInt? amountValue;
      if(decimalNum! > 10){
        amountValue = BigInt.from(num.parse(value ?? "0") * pow(10, decimalNum-10));
        amountValue = amountValue * BigInt.from(pow(10, 10));
      }else{
        amountValue = BigInt.from(num.parse(value ?? "0") * pow(10, decimalNum));
      }

      final contractABI = '[{"constant":false,"inputs":[{"name":"_to","type":"address"},{"name":"_value","type":"uint256"}],"name":"transfer","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"nonpayable","type":"function"}]';

      final contract = DeployedContract(ContractAbi.fromJson(contractABI, 'Token'), EthereumAddress.fromHex(contractAddress!));

      final transferMethod = contract.function('transfer');

      final transaction = Transaction.callContract(
        contract: contract,
        function: transferMethod,
        parameters: [receiver, amountValue],
      );

      var txHash = await client.sendTransaction(
        credentials,
        transaction,
        chainId: networkId,
      );
      // print('transferhash====' + txHash);
      await client.dispose();
      var resultObj = {};
      resultObj["status"] = 0;
      resultObj["tx"] = txHash;
      resultObj["msg"] = "";
      return resultObj;
    } catch (error) {
      var resultObj = {};
      resultObj["status"] = 1;
      resultObj["tx"] = "";
      resultObj["msg"] = error.toString();
      return resultObj;
    }
  }

  static Future<String?> sendETHTokenApprove(String? rpcUrl, String? privateKey, String? toAddress,String? contractAddress,int? fee, String? value, int? decimalNum) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(privateKey) || TextUtils.isEmpty(toAddress) || TextUtils.isEmpty(contractAddress)){
      return null;
    }
    final client = Web3Client(rpcUrl!,Client());
    try {
      final credentials = EthPrivateKey.fromHex(privateKey!);
      final receiver = EthereumAddress.fromHex(toAddress!);
      // EtherAmount gasprice = await client.getGasPrice();
      final networkId = await client.getNetworkId();
      BigInt amount = BigInt.from(double.parse(value ?? "0") * pow(10, decimalNum!));
      // BigInt amount = tokenInt(value ?? "0", decimalNum!);
      // var gasLimit = int.parse(fee);
      // print("gaslimit ====" + gaslimit.toString());
      // print("GCstart ====");


      final contract = DeployedContract(
        ContractAbi.fromJson('[{"constant":false,"inputs":[{"name":"_spender","type":"address"},{"name":"_value","type":"uint256"}],"name":"approve","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"nonpayable","type":"function"}]',"Token"),
        EthereumAddress.fromHex(contractAddress!),
      );

      final transferMethod = contract.function('approve');
      // final transferData = transferMethod.encodeCall([receiver, amount]);

      final transaction = Transaction.callContract(
        contract: contract,
        function: transferMethod,
        parameters: [receiver, amount],
      );


      var txHash = await client.sendTransaction(
        credentials,
        transaction,
        chainId: networkId,
      );
      // print('transferhash====' + txHash);
      await client.dispose();
      return txHash;
    } catch (error) {
      print(error.toString());
      return error.toString();
    }
  }


  static Future<dynamic> callContract(String? rpcUrl, String? privateKey, String? contractAddress,String? data,{String? value}) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(privateKey) || TextUtils.isEmpty(contractAddress)){
      return {};
    }
    try {
      final client = Web3Client(rpcUrl!,Client());
      final credentials = EthPrivateKey.fromHex(privateKey!);
      final receiver = EthereumAddress.fromHex(contractAddress!);
      EtherAmount gasPrice = await client.getGasPrice();
      final networkId = await client.getNetworkId();
      var gasLimit = await estimateGas(rpcUrl,credentials.address.hexEip55,contractAddress,data,value: value);
      if(gasLimit == null){
        gasLimit = await estimateGas(rpcUrl,contractAddress,credentials.address.hexEip55,data,value: value);
      }
      gasLimit = (gasLimit ?? 0) + 1000;
      final nonce = await client.getTransactionCount(credentials.address);
      var dataValue = Uint8List.fromList(TextUtils.hexToBytes(data!));
      // BigInt amount = BigInt.from(num.parse(value ?? "0") * pow(10, 8));
      // BigInt amount = BigInt.from(num.parse(value ?? "0") * pow(10, 8));
      // amount = amount * BigInt.from(pow(10, 10));
      // if(amount <= BigInt.from(0)){
      //   return {};
      // }
      final transaction = Transaction(
        from: credentials.address,
        to: receiver,
        value: EtherAmount.fromUnitAndValue(EtherUnit.wei, num.parse(value ?? "0") ),
        data: dataValue,
        gasPrice: gasPrice,
        maxGas: gasLimit,
        nonce: nonce,
      );


      var hax = await client.sendTransaction(
        credentials,
        transaction,
        chainId: networkId,
      );
      await client.dispose();
      var resultObj = {};
      resultObj["status"] = 0;
      resultObj["tx"] = hax;
      resultObj["msg"] = "";
      return resultObj;
    } catch (error) {
      print(error.toString());
      var resultObj = {};
      resultObj["status"] = 1;
      resultObj["tx"] = "";
      resultObj["msg"] = error.toString();
      return resultObj;
    }
  }



  static Future<String?> signETHTransaction(String? rpcUrl, String? privateKey,  String? toAddress, int? maxGas, int? value) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(privateKey) || TextUtils.isEmpty(toAddress)){
      return null;
    }
    try {
      final client = Web3Client(rpcUrl!,Client());
      final credentials = EthPrivateKey.fromHex(privateKey!);
      final receiver = EthereumAddress.fromHex(toAddress!);
      EtherAmount gasPrice = await client.getGasPrice();
      final networkId = await client.getNetworkId();
      var transaction = Transaction(
        to: receiver,
        gasPrice: gasPrice,
        maxGas: maxGas,
        value: EtherAmount.fromUnitAndValue(EtherUnit.wei, value),
      );
      var signData = await client.signTransaction(
        credentials,
        transaction,
        chainId: networkId,
      );
      await client.dispose();
      return signData.toHex();
    } catch (error) {
      print(error.toString());
      return error.toString();
    }
  }


  static Future<String?> signETHTokenTransaction(String? rpcUrl, String? privateKey, String? toAddress,String? data) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(privateKey) || TextUtils.isEmpty(toAddress) || TextUtils.isEmpty(data)){
      return null;
    }
    final client = Web3Client(rpcUrl!,Client());
    try {
      final credentials = EthPrivateKey.fromHex(privateKey!);
      final receiver = EthereumAddress.fromHex(toAddress!);

      var transaction = Transaction(
        data: Uint8List.fromList(TextUtils.hexStringToByteArray(data!)),
      );


      var txHash = await client.sendTransaction(
        credentials,
        transaction,
      );
      await client.dispose();
      return txHash;
    } catch (error) {
      return error.toString();
    }
  }


  static Future<String?> getETHTokenName(String? rpcUrl,String? contractAddress) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(contractAddress)){
      return "";
    }
    final client = Web3Client(rpcUrl!,Client());
    try {
      final contractABI = '[{"constant":false,"inputs":[{"name":"_evilUser","type":"address"}],"name":"addBlackList","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_spender","type":"address"},{"name":"_value","type":"uint256"}],"name":"approve","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_upgradedAddress","type":"address"}],"name":"deprecate","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_blackListedUser","type":"address"}],"name":"destroyBlackFunds","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"amount","type":"uint256"}],"name":"issue","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[],"name":"pause","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"amount","type":"uint256"}],"name":"redeem","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_clearedUser","type":"address"}],"name":"removeBlackList","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"newBasisPoints","type":"uint256"},{"name":"newMaxFee","type":"uint256"}],"name":"setParams","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_to","type":"address"},{"name":"_value","type":"uint256"}],"name":"transfer","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_from","type":"address"},{"name":"_to","type":"address"},{"name":"_value","type":"uint256"}],"name":"transferFrom","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"newOwner","type":"address"}],"name":"transferOwnership","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[],"name":"unpause","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"inputs":[{"name":"_initialSupply","type":"uint256"},{"name":"_name","type":"string"},{"name":"_symbol","type":"string"},{"name":"_decimals","type":"uint256"}],"payable":false,"stateMutability":"nonpayable","type":"constructor"},{"anonymous":false,"inputs":[{"indexed":false,"name":"amount","type":"uint256"}],"name":"Issue","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"amount","type":"uint256"}],"name":"Redeem","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"newAddress","type":"address"}],"name":"Deprecate","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"feeBasisPoints","type":"uint256"},{"indexed":false,"name":"maxFee","type":"uint256"}],"name":"Params","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_blackListedUser","type":"address"},{"indexed":false,"name":"_balance","type":"uint256"}],"name":"DestroyedBlackFunds","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_user","type":"address"}],"name":"AddedBlackList","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_user","type":"address"}],"name":"RemovedBlackList","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"name":"owner","type":"address"},{"indexed":true,"name":"spender","type":"address"},{"indexed":false,"name":"value","type":"uint256"}],"name":"Approval","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"name":"from","type":"address"},{"indexed":true,"name":"to","type":"address"},{"indexed":false,"name":"value","type":"uint256"}],"name":"Transfer","type":"event"},{"anonymous":false,"inputs":[],"name":"Pause","type":"event"},{"anonymous":false,"inputs":[],"name":"Unpause","type":"event"},{"constant":true,"inputs":[],"name":"_totalSupply","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"_owner","type":"address"},{"name":"_spender","type":"address"}],"name":"allowance","outputs":[{"name":"remaining","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"},{"name":"","type":"address"}],"name":"allowed","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"who","type":"address"}],"name":"balanceOf","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"}],"name":"balances","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"basisPointsRate","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"decimals","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"deprecated","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"_maker","type":"address"}],"name":"getBlackListStatus","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"getOwner","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"}],"name":"isBlackListed","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"MAX_UINT","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"maximumFee","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"name","outputs":[{"name":"","type":"string"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"owner","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"paused","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"symbol","outputs":[{"name":"","type":"string"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"totalSupply","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"upgradedAddress","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"}]';
      final contract = DeployedContract(ContractAbi.fromJson(contractABI, 'Token'), EthereumAddress.fromHex(contractAddress!));
      final transferFunction = contract.function('name');
      var name = await client.call(contract: contract, function: transferFunction, params: []);
      await client.dispose();
      return name.first;
    } catch (error) {
      return error.toString();
    }
  }

  static Future<String?> getETHTokenSymbol(String? rpcUrl,String? contractAddress) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(contractAddress)){
      return "";
    }
    final client = Web3Client(rpcUrl!,Client());
    try {
      final contractABI = '[{"constant":false,"inputs":[{"name":"_evilUser","type":"address"}],"name":"addBlackList","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_spender","type":"address"},{"name":"_value","type":"uint256"}],"name":"approve","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_upgradedAddress","type":"address"}],"name":"deprecate","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_blackListedUser","type":"address"}],"name":"destroyBlackFunds","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"amount","type":"uint256"}],"name":"issue","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[],"name":"pause","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"amount","type":"uint256"}],"name":"redeem","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_clearedUser","type":"address"}],"name":"removeBlackList","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"newBasisPoints","type":"uint256"},{"name":"newMaxFee","type":"uint256"}],"name":"setParams","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_to","type":"address"},{"name":"_value","type":"uint256"}],"name":"transfer","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_from","type":"address"},{"name":"_to","type":"address"},{"name":"_value","type":"uint256"}],"name":"transferFrom","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"newOwner","type":"address"}],"name":"transferOwnership","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[],"name":"unpause","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"inputs":[{"name":"_initialSupply","type":"uint256"},{"name":"_name","type":"string"},{"name":"_symbol","type":"string"},{"name":"_decimals","type":"uint256"}],"payable":false,"stateMutability":"nonpayable","type":"constructor"},{"anonymous":false,"inputs":[{"indexed":false,"name":"amount","type":"uint256"}],"name":"Issue","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"amount","type":"uint256"}],"name":"Redeem","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"newAddress","type":"address"}],"name":"Deprecate","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"feeBasisPoints","type":"uint256"},{"indexed":false,"name":"maxFee","type":"uint256"}],"name":"Params","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_blackListedUser","type":"address"},{"indexed":false,"name":"_balance","type":"uint256"}],"name":"DestroyedBlackFunds","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_user","type":"address"}],"name":"AddedBlackList","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_user","type":"address"}],"name":"RemovedBlackList","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"name":"owner","type":"address"},{"indexed":true,"name":"spender","type":"address"},{"indexed":false,"name":"value","type":"uint256"}],"name":"Approval","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"name":"from","type":"address"},{"indexed":true,"name":"to","type":"address"},{"indexed":false,"name":"value","type":"uint256"}],"name":"Transfer","type":"event"},{"anonymous":false,"inputs":[],"name":"Pause","type":"event"},{"anonymous":false,"inputs":[],"name":"Unpause","type":"event"},{"constant":true,"inputs":[],"name":"_totalSupply","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"_owner","type":"address"},{"name":"_spender","type":"address"}],"name":"allowance","outputs":[{"name":"remaining","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"},{"name":"","type":"address"}],"name":"allowed","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"who","type":"address"}],"name":"balanceOf","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"}],"name":"balances","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"basisPointsRate","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"decimals","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"deprecated","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"_maker","type":"address"}],"name":"getBlackListStatus","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"getOwner","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"}],"name":"isBlackListed","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"MAX_UINT","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"maximumFee","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"name","outputs":[{"name":"","type":"string"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"owner","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"paused","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"symbol","outputs":[{"name":"","type":"string"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"totalSupply","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"upgradedAddress","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"}]';
      final contract = DeployedContract(ContractAbi.fromJson(contractABI, 'Token'), EthereumAddress.fromHex(contractAddress!));
      final transferFunction = contract.function('symbol');
      var name = await client.call(contract: contract, function: transferFunction, params: []);
      await client.dispose();
      return name.first;
    } catch (error) {
      return error.toString();
    }
  }

  static Future<BigInt?> getETHTokenDecimals(String? rpcUrl,String? contractAddress) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(contractAddress)){
      return null;
    }
    final client = Web3Client(rpcUrl!,Client());
    try {
      final contractABI = '[{"constant":false,"inputs":[{"name":"_evilUser","type":"address"}],"name":"addBlackList","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_spender","type":"address"},{"name":"_value","type":"uint256"}],"name":"approve","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_upgradedAddress","type":"address"}],"name":"deprecate","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_blackListedUser","type":"address"}],"name":"destroyBlackFunds","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"amount","type":"uint256"}],"name":"issue","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[],"name":"pause","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"amount","type":"uint256"}],"name":"redeem","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_clearedUser","type":"address"}],"name":"removeBlackList","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"newBasisPoints","type":"uint256"},{"name":"newMaxFee","type":"uint256"}],"name":"setParams","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_to","type":"address"},{"name":"_value","type":"uint256"}],"name":"transfer","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_from","type":"address"},{"name":"_to","type":"address"},{"name":"_value","type":"uint256"}],"name":"transferFrom","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"newOwner","type":"address"}],"name":"transferOwnership","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[],"name":"unpause","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"inputs":[{"name":"_initialSupply","type":"uint256"},{"name":"_name","type":"string"},{"name":"_symbol","type":"string"},{"name":"_decimals","type":"uint256"}],"payable":false,"stateMutability":"nonpayable","type":"constructor"},{"anonymous":false,"inputs":[{"indexed":false,"name":"amount","type":"uint256"}],"name":"Issue","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"amount","type":"uint256"}],"name":"Redeem","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"newAddress","type":"address"}],"name":"Deprecate","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"feeBasisPoints","type":"uint256"},{"indexed":false,"name":"maxFee","type":"uint256"}],"name":"Params","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_blackListedUser","type":"address"},{"indexed":false,"name":"_balance","type":"uint256"}],"name":"DestroyedBlackFunds","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_user","type":"address"}],"name":"AddedBlackList","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_user","type":"address"}],"name":"RemovedBlackList","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"name":"owner","type":"address"},{"indexed":true,"name":"spender","type":"address"},{"indexed":false,"name":"value","type":"uint256"}],"name":"Approval","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"name":"from","type":"address"},{"indexed":true,"name":"to","type":"address"},{"indexed":false,"name":"value","type":"uint256"}],"name":"Transfer","type":"event"},{"anonymous":false,"inputs":[],"name":"Pause","type":"event"},{"anonymous":false,"inputs":[],"name":"Unpause","type":"event"},{"constant":true,"inputs":[],"name":"_totalSupply","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"_owner","type":"address"},{"name":"_spender","type":"address"}],"name":"allowance","outputs":[{"name":"remaining","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"},{"name":"","type":"address"}],"name":"allowed","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"who","type":"address"}],"name":"balanceOf","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"}],"name":"balances","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"basisPointsRate","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"decimals","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"deprecated","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"_maker","type":"address"}],"name":"getBlackListStatus","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"getOwner","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"}],"name":"isBlackListed","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"MAX_UINT","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"maximumFee","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"name","outputs":[{"name":"","type":"string"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"owner","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"paused","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"symbol","outputs":[{"name":"","type":"string"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"totalSupply","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"upgradedAddress","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"}]';
      final contract = DeployedContract(ContractAbi.fromJson(contractABI, 'Token'), EthereumAddress.fromHex(contractAddress!));
      final transferFunction = contract.function('decimals');
      var decimals = await client.call(contract: contract, function: transferFunction, params: []);
      await client.dispose();
      return decimals.first;
    } catch (error) {
      return null;
    }
  }

  static Future<BigInt?> getGasPrice(String? rpcUrl) async {
    if(TextUtils.isEmpty(rpcUrl)){
      return null;
    }
    final client = Web3Client(rpcUrl!,Client());
    var result = await client.getGasPrice();
    return result.getInWei;
  }

  static Future<dynamic> getNftDetail(String? rpcUrl,String address,String contractAddress) async {
    if(TextUtils.isEmpty(rpcUrl)){
      return null;
    }
    try{
      final client = Web3Client(rpcUrl!,Client());
      final ca = EthereumAddress.fromHex(contractAddress); // NFT合约地址
      final contractABI = '[{"constant":false,"inputs":[{"name":"_evilUser","type":"address"}],"name":"addBlackList","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_spender","type":"address"},{"name":"_value","type":"uint256"}],"name":"approve","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_upgradedAddress","type":"address"}],"name":"deprecate","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_blackListedUser","type":"address"}],"name":"destroyBlackFunds","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"amount","type":"uint256"}],"name":"issue","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[],"name":"pause","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"amount","type":"uint256"}],"name":"redeem","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_clearedUser","type":"address"}],"name":"removeBlackList","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"newBasisPoints","type":"uint256"},{"name":"newMaxFee","type":"uint256"}],"name":"setParams","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_to","type":"address"},{"name":"_value","type":"uint256"}],"name":"transfer","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"_from","type":"address"},{"name":"_to","type":"address"},{"name":"_value","type":"uint256"}],"name":"transferFrom","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[{"name":"newOwner","type":"address"}],"name":"transferOwnership","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"constant":false,"inputs":[],"name":"unpause","outputs":[],"payable":false,"stateMutability":"nonpayable","type":"function"},{"inputs":[{"name":"_initialSupply","type":"uint256"},{"name":"_name","type":"string"},{"name":"_symbol","type":"string"},{"name":"_decimals","type":"uint256"}],"payable":false,"stateMutability":"nonpayable","type":"constructor"},{"anonymous":false,"inputs":[{"indexed":false,"name":"amount","type":"uint256"}],"name":"Issue","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"amount","type":"uint256"}],"name":"Redeem","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"newAddress","type":"address"}],"name":"Deprecate","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"feeBasisPoints","type":"uint256"},{"indexed":false,"name":"maxFee","type":"uint256"}],"name":"Params","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_blackListedUser","type":"address"},{"indexed":false,"name":"_balance","type":"uint256"}],"name":"DestroyedBlackFunds","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_user","type":"address"}],"name":"AddedBlackList","type":"event"},{"anonymous":false,"inputs":[{"indexed":false,"name":"_user","type":"address"}],"name":"RemovedBlackList","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"name":"owner","type":"address"},{"indexed":true,"name":"spender","type":"address"},{"indexed":false,"name":"value","type":"uint256"}],"name":"Approval","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"name":"from","type":"address"},{"indexed":true,"name":"to","type":"address"},{"indexed":false,"name":"value","type":"uint256"}],"name":"Transfer","type":"event"},{"anonymous":false,"inputs":[],"name":"Pause","type":"event"},{"anonymous":false,"inputs":[],"name":"Unpause","type":"event"},{"constant":true,"inputs":[],"name":"_totalSupply","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"_owner","type":"address"},{"name":"_spender","type":"address"}],"name":"allowance","outputs":[{"name":"remaining","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"},{"name":"","type":"address"}],"name":"allowed","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"who","type":"address"}],"name":"balanceOf","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"}],"name":"balances","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"basisPointsRate","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"decimals","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"deprecated","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"_maker","type":"address"}],"name":"getBlackListStatus","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"getOwner","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[{"name":"","type":"address"}],"name":"isBlackListed","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"MAX_UINT","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"maximumFee","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"name","outputs":[{"name":"","type":"string"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"owner","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"paused","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"symbol","outputs":[{"name":"","type":"string"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"totalSupply","outputs":[{"name":"","type":"uint256"}],"payable":false,"stateMutability":"view","type":"function"},{"constant":true,"inputs":[],"name":"upgradedAddress","outputs":[{"name":"","type":"address"}],"payable":false,"stateMutability":"view","type":"function"}]';
      final contract = DeployedContract(
        ContractAbi.fromJson(contractABI, 'balanceOf'),
        ca,
      );
      final balance = await client.call(
        contract: contract,
        function: contract.function('balanceOf'),
        params: [EthereumAddress.fromHex(address)],
      );
      final tokenBalance = balance.first as BigInt;
      // print("tokenBalance ${tokenBalance.toString()}");
      return tokenBalance.toString();
    }catch(e){
      print(e);
      return null;
    }
  }

  static Future<int?> estimateGas(String? rpcUrl,String? from,String? to,String? data,{String? value}) async {
    final requestBody = json.encode({
      'jsonrpc': '2.0',
      'id': 1,
      'method': 'eth_estimateGas',
      'params': [
        {
          'from': from,
          'to': to,
          'data': data,
          'value': value,
        }
      ],
    });

    final response = await http.post(
      Uri.parse(rpcUrl!),
      headers: {'Content-Type': 'application/json'},
      body: requestBody,
    );

    try{
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final gasAmount = int.parse(responseData['result'].substring(2), radix: 16);
        print('Gas Estimate: $gasAmount');
        return gasAmount;
      } else {
        print('Error:1 ${response.statusCode}');
        return null;
      }
    }catch(e){
      print('Error:2 ${e.toString()}');
      return null;
    }

  }


  static String _toFee(BigInt gaslimit, EtherAmount gasprice) {
    var fee = gaslimit * gasprice.getInWei;
    var result = fee / BigInt.from(pow(10, 5));
    return result.toInt().toString();
  }

  /**
   * 通过精度格式化 传入的数量
   * value 数量
   * decimals 精度（保留小数位）
   */
  static BigInt tokenInt(String value, int decimals) {
    if (value == null) {
      return BigInt.zero;
    }
    double v = 0;
    try {
      if (value.contains(',') || value.contains('.')) {
        v = NumberFormat(",##0.${"0" * decimals}").parse(value).toDouble();
      } else {
        v = double.parse(value);
      }
    } catch (err) {
      print('Fmt.tokenInt() error: ${err.toString()}');
    }
    return BigInt.from(v * pow(10, decimals));
  }


  static Future<String?> transactionsToken(String rpcUrl,String formAddress,String toAddress,dynamic amount,String contractAddress,) async {
    final client = Web3Client(rpcUrl,Client());
    try {
      var credentials = EthPrivateKey.fromHex(formAddress);
      var recipientAddress = EthereumAddress.fromHex(toAddress);

      final contractABI = '[{"constant":false,"inputs":[{"name":"_to","type":"address"},{"name":"_value","type":"uint256"}],"name":"transfer","outputs":[{"name":"","type":"bool"}],"payable":false,"stateMutability":"nonpayable","type":"function"}]';

      final contract = DeployedContract(ContractAbi.fromJson(contractABI, 'Token'), EthereumAddress.fromHex(contractAddress));

      final transferMethod = contract.function('transfer');
      final transferData = transferMethod.encodeCall([recipientAddress, amount]);

      String result = await client.sendTransaction(
        credentials,
        Transaction(
          data: transferData,
          gasPrice: EtherAmount.inWei(BigInt.one),
          maxGas: 10000000000,
          value: EtherAmount.fromUnitAndValue(EtherUnit.ether, amount),
        ),
      );
      return result;
    } catch (e) {
      return null;
    }
  }

  static Future<int> getNetworkStatus(Network network) async {
    final client = Web3Client(network.rpcUrl!,Client());
    int status = 0;
    try {
      var startTime = DateTime.now().millisecondsSinceEpoch;
      String version = await client.getClientVersion();
      print("ClientVersion $version");
      var endTime = DateTime.now().millisecondsSinceEpoch;
      var latency = endTime - startTime;
      status = latency < 1000 ? 2 : 1;
    } catch (e) {

    }
    switch(status){
      case 0:
        network.networkColor = ColorStyle.hintTextColor.value;
        network.usable = false;
        break;
      case 1:
        network.networkColor = ColorStyle.orange.value;
        network.usable = true;
        break;
      case 2:
        network.networkColor = ColorStyle.green.value;
        network.usable = true;
        break;
    }
    return status;
  }

}
