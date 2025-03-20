

import 'package:bdk_flutter/bdk_flutter.dart';

import 'bdk_library.dart';

class BitcoinBdk{

  int balance = 0;
  late Wallet aliceWallet;
  Blockchain? blockchain;
  BdkLibrary lib = BdkLibrary();



  Future<Balance> getBalance(Wallet aliceWallet) async {
    final res = await aliceWallet.getBalance();
    return res;
  }


}