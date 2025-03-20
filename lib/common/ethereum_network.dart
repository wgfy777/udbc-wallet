

import 'package:FlutterProject/models/network.dart';

class EthereumNetwork{

  late List<Network> list = createList();

  List<Network> createList(){
    List<Network> networkList = [];

    networkList.add(Network(
      name: "Ethereum Main Network",
      rpcUrl: "https://rpc.ankr.com/eth",
      scanUrl: "https://cn.etherscan.com/tx/",
      chainNum: 1,
      symbol: "ETH",
      explorerUrl: "https://etherscan.io",
      img: "images/icon_ethereum.png",
    ));

    networkList.add(Network(
      name: "Arbitrum One",
      rpcUrl: "https://arbitrum.public-rpc.com",
      scanUrl: "https://arbiscan.io/tx/",
      chainNum: 42161,
      symbol: "AETH",
      explorerUrl: "https://arbiscan.io",
      img: "images/icon_arbitrum.png",
    ));

    networkList.add(Network(
      name: "BNB Chain",
      rpcUrl: "https://bsc-dataseed.binance.org",
      scanUrl: "https://bscscan.com/tx/",
      chainNum: 56,
      symbol: "BNB",
      explorerUrl: "https://bscscan.com",
      img: "images/icon_bnb.png",
    ));

    return networkList;
  }

}