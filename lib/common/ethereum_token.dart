

import 'package:FlutterProject/models/network.dart';

import '../models/token.dart';

class EthereumToken{

  late List<Token> list = createList();

  List<Token> createList(){
    List<Token> tokenList = [];

    tokenList.add(Token(
      symbol: "USDT",
      address: "0xFd086bC7CD5C481DCC9C85ebE478A1C0b69FCbb9",
      icon: "images/icon_arbitrum.png",
      decimal: 18,
    ));

    return tokenList;
  }

}