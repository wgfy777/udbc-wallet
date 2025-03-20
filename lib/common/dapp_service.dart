import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:FlutterProject/common/extension.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:convert/convert.dart';
import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:decimal/decimal.dart';
import 'package:eth_sig_util/eth_sig_util.dart';
import 'package:eth_sig_util/model/typed_data.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sprintf/sprintf.dart';
import 'package:web3dart/crypto.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/coin.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/sign_transaction.dart';
import 'api.dart';
import 'func.dart';

class DappService{

  static BuildContext? _context;
  static WebViewController? _webViewController;
  static String? dappId;
  static var address = Global.profile.currentAccount?.address;
  static var chainNum = Global.profile.currentNetwork?.chainNum;

  static init(BuildContext? context,WebViewController? webViewController){
    _context = context;
    _webViewController = webViewController;
  }

  static operator(dynamic message) async {
    address = Global.profile.currentAccount?.address;
    chainNum = Global.profile.currentNetwork?.chainNum;
    logPrint("operator $message");
    switch(message["name"]){
      case "requestAccounts":
        _requestAccounts(message);
        break;
      case "signTransaction":
        _signTransaction(message);
        break;
      case "signPersonalMessage":
      case "signMessage":
        _signPersonalMessage(message);
        break;
      case "signTypedMessage":
        _signTypedMessage(message);
        break;
      case "watchAsset":
        _watchAsset(message);
        break;
      case "switchEthereumChain":
        _switchEthereumChain(message);
        break;
      case "ecRecover":
        break;
    }
  }

  static void _requestAccounts(dynamic message) async {
    var network = message["network"];
    var id = message["id"];
    var setAddress = "window.$network.setAddress(\"$address\");";
    var callback = "window.$network.sendResponse($id, [\"$address\"])";
    _webViewController?.runJavaScript(setAddress);
    _webViewController?.runJavaScript(callback);
  }

  static void _signTransaction(dynamic message) async {
    var object = message["object"];
    var network = message["network"];
    BigInt id = BigInt.from(message["id"]);


    bool isToken = false;
    bool isTransfer = false;
    String? tokenToAddress;
    String? tokenMethodId;
    String? amount;
    String? maxGasPrice;

    if(object["data"] != null){
      isToken = true;
      tokenMethodId = object["data"].substring(0, 10);
      isToken = true;
      isTransfer = tokenMethodId == "0xa9059cbb";
      switch(tokenMethodId){
        case "0xa9059cbb":
        case "0x095ea7b3":
        // tokenToAddress = "0x"+object["data"].substring(74 - 40,74);
          tokenToAddress = object["to"];
          break;
        default:
          isToken = false;
          isTransfer = true;
          tokenToAddress = object["to"];
          break;
      }
    }else{
      isToken = false;
      isTransfer = true;
    }

    showInfoConfirm(_context, LanguageLocalizations.of(_context).apply_info_sign,
        cancel: LanguageLocalizations.of(_context).denial,hideButton: true,backgroundColor: ColorStyle.white,customWidget: SignTransactionView(message: message,callback:(value) async {
          if(value == true){
            showIdentityVerification(_context,onResult: (value) async {
              if(value == true){
                dynamic result;
                if(object["data"] != null){
                  // result = await Web3Wallet.sendTransaction(Global.profile.currentNetwork, Global.profile.currentAccount,  object["to"], num.parse(object["gas"] ?? "30000").toInt(), object["value"]);
                  result = await Web3Wallet.callContract(Global.profile.currentNetwork?.rpcUrl, Global.profile.currentAccount?.getDecodePrivateKey(), tokenToAddress,object["data"],value: object["value"] );
                }else{
                  if(!TextUtils.isEmpty(object["value"])){
                    amount = (BigInt.parse(object["value"]) / BigInt.from(pow(10, 18))).toStringAsFixed(6);
                    amount = Decimal.parse(amount!).toString();
                  }
                  maxGasPrice = (BigInt.from(num.parse(object["gas"]!)) * BigInt.from(num.parse(object["maxPriorityFeePerGas"]!)) / BigInt.from(pow(10, 18))).toStringAsFixed(6);
                  result = await Web3Wallet.sendTransaction(Global.profile.currentNetwork, Global.profile.currentAccount,  object["to"], num.parse(object["gas"] ?? "30000").toInt(), amount?.toString());
                }
                if(result["status"] == 0){
                  sendResult(network, result["tx"], id);
                }else{
                  if(result["msg"]?.contains("32000") == true){
                    showError(_context, LanguageLocalizations.of(_context).insufficient_gas_fee);
                  }else{
                    showError(_context, LanguageLocalizations.of(_context).transfer_failed);
                  }
                  sendError(network, null, id);
                }
              }else{
                sendError(network, null, id);
              }

            });
          }else{
            sendError(network, null, id);
          }
        },));
  }

  static void _signPersonalMessage(dynamic message) async {
    var object = message["object"];
    var network = message["network"];
    BigInt id = BigInt.from(message["id"]);
    List<int> bytes = TextUtils.hexStringToByteArray(object["data"]);
    // var data = String.fromCharCodes(bytes);
    late String data;
    try{
      data = utf8.decode(bytes);
    }catch(e){
      data = object["data"];
    }
    var address = object["address"];
    showInfoConfirm(_context, LanguageLocalizations.of(_context).apply_info_sign,callback:(value){
      if(value == true){
        showIdentityVerification(_context,onResult: (value){
          if(value == true){
            var privateKey = Web3Wallet.stringToPrivateKey(Global.profile.currentAccount!.getDecodePrivateKey()!);
            if(value == true){
              var result = privateKey.signPersonalMessageToUint8List(Uint8List.fromList(bytes));
              var hex = "0x"+result.toHex();
              sendResult(network, hex, id);
            }else{
              sendError(network, null, id);
            }
          }else{
            sendError(network, null, id);
          }
        });
      }else{
        sendError(network, null, id);
      }
    },cancel: LanguageLocalizations.of(_context).denial,backgroundColor: ColorStyle.white,customWidget: Column(
      children: [
        Container(
          margin: EdgeInsets.all(15),
          padding: EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: ColorStyle.editBackgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Image.asset("images/icon_logo.png",width: 60,),
              Container(height: 10,),
              Text(LanguageLocalizations.of(_context).apply_info_sign),
              Container(height: 20,),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: ColorStyle.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(LanguageLocalizations.of(_context).message),
                    Container(height: 5,),
                    Text(data),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [
              Text(LanguageLocalizations.of(_context).sign_wallet,style: TextStyle(color: ColorStyle.subLightTextColor),),
              Container(width: 15,),
              Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(address),
                      Text(Global.profile.currentNetwork?.currentNode["name"],style: TextStyle(color: ColorStyle.subLightTextColor,fontSize: 14),),
                    ],
                  ),
              ),
            ],
          ),
        )
      ],
    ));
  }



  static void _watchAsset(dynamic message) async {
    var object = message["object"];
    var network = message["network"];
    BigInt id = BigInt.from(message["id"]);
    var contract = object["contract"];
    Coin coin = Coin();
    coin.coin = object["symbol"];
    coin.contractAddress = object["contract"];
    coin.decimalNum = object["decimals"];
    coin.img = object["image"];
    showInfoConfirm(_context, LanguageLocalizations.of(_context).apply_info_sign,callback:(value) async {

      if(value == true){
        try{
          await Api().coinAddV1(coin.contractAddress, coin.coin, coin.decimalNum?.toString(), Global.profile.currentNetwork!.chainNum);
          sendResult(network, null, id);
        }catch(e){
          sendError(network, null, id);
        }
      }else{
        sendError(network, null, id);
      }

    },backgroundColor: ColorStyle.white,customWidget: Column(
      children: [
        Container(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                  child:Text(sprintf(LanguageLocalizations.of(_context).unable_verify_token,[Global.profile.currentNetwork?.name]),style: TextStyle(color: ColorStyle.orange),)
              )
            ],
          ),
          padding: EdgeInsets.all(15),
          margin: EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: ColorStyle.orange.withAlpha(50),
            borderRadius: BorderRadius.circular(5)
          ),
        ),
        Container(
          margin: EdgeInsets.all(15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CoinIcon(coin),
              Container(width: 10,),
              Text(coin.coin!,style: Constant.titleText,)
            ],
          ),
        ),



        Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [
              Text(LanguageLocalizations.of(_context).contract_address,style: TextStyle(color: ColorStyle.subLightTextColor),),
              Container(width: 15,),
              Expanded(
                child:RichText(
                  text: TextSpan(
                      text: contract,
                      style: TextStyle(color: ColorStyle.mainTextColor),
                      children: [
                        WidgetSpan(
                          child: GestureDetector(
                            child: Container(
                              margin: EdgeInsets.only(left: 5),
                              child: Image.asset('images/icon_copy.png',),
                            ),
                            onTap: (){
                              Clipboard.setData(ClipboardData(text:contract));
                              showSuccess(_context, LanguageLocalizations.of(_context).copy_success);
                            },
                          ),
                        ),
                      ]
                  ),
                ),
              ),
            ],
          ),
        )
      ],
    ));
  }


  static bool _switchEthereumChainActivate = false;
  static void _switchEthereumChain(dynamic message) async {
    if(_switchEthereumChainActivate)return;
    _switchEthereumChainActivate = true;
    var object = message["object"];
    var network = message["network"];
    BigInt id = BigInt.from(message["id"]);
    num chainId = num.parse(object['chainId']);
    if(chainId.toInt() == Global.profile.currentNetwork?.chainNum){
      initDappConfig();
      sendResult(network, chainId.toInt(), id);
      emitChainChanged(network,  chainId.toInt());
      _switchEthereumChainActivate = false;
      return;
    }
    Network? switchNetwork;
    Global.profile.networkList?.forEach((element) {
      if(element?.chainNum == chainId){
        switchNetwork = element;
      }
    });
    showInfoConfirm(_context, LanguageLocalizations.of(_context).apply_info_sign,callback:(value) async {
      if(value == true){
        if(switchNetwork != null){
          Provider.of<UserModel>(_context!, listen: false).network = switchNetwork;
          await getNodeList();
          initDappConfig();
          sendResult(network, chainId.toInt(), id);
          emitChainChanged(network,  chainId);
        }else{
          sendError(network, null, id);
        }
      }else{
        sendError(network, null, id);
      }
      _switchEthereumChainActivate = false;

    },backgroundColor: ColorStyle.white,customWidget: Column(
      children: [
        Container(
          margin: EdgeInsets.all(15),
          padding: EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: ColorStyle.editBackgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Image.asset("images/icon_logo.png",width: 60,),
              Container(height: 10,),
              Text(LanguageLocalizations.of(_context).switch_network),
              Container(height: 10,),
            ],
          ),
        ),

        if(switchNetwork != null)Container(
          margin: EdgeInsets.all(15),
          child:Text(sprintf(LanguageLocalizations.of(_context).sure_switch_network,[switchNetwork!.name]),style: TextStyle(),),
        ),
        if(switchNetwork == null)Container(
          margin: EdgeInsets.all(15),
          child:Text(LanguageLocalizations.of(_context).network_not_detected,style: TextStyle(),),
        ),
      ],
    ));
  }


  static void _signTypedMessage(dynamic message) async {
    var object = message["object"];
    var network = message["network"];
    var version = object["version"];
    var address = object["address"];
    BigInt id = BigInt.from(message["id"]);
    var raw = object["raw"];
    var rawObj = jsonDecode(raw);
    rawObj["domain"]["version"] = version;
    raw = jsonEncode(rawObj);
    showInfoConfirm(_context, LanguageLocalizations.of(_context).apply_info_sign,callback:(value) async {
      if(value == true){
        showIdentityVerification(_context,onResult: (value){
          if(value == true){
            switch(version){
              case "V4" :
                var hex = _signTypedDataV4(raw);
                sendResult(network, hex, id);
                break;
              case "V1" :
                var hex = _signTypedDataV1(raw);
                sendResult(network, hex, id);
                break;
              default :
                break;
            }
          }else{
            sendError(network, null, id);
          }
        });
      }else{
        sendError(network, null, id);
      }

    },backgroundColor: ColorStyle.white,customWidget: Column(
      children: [

        Container(
          margin: EdgeInsets.all(15),
          padding: EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: ColorStyle.editBackgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Image.asset("images/icon_logo.png",width: 60,),
              Container(height: 10,),
              Text(LanguageLocalizations.of(_context).request_sign),
              Container(height: 10,),
            ],
          ),
        ),

        Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [
              Expanded(
                child:Text(LanguageLocalizations.of(_context).wallet_address,style: TextStyle(color: ColorStyle.subLightTextColor),),
              ),

              Container(width: 15,),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(address,style: TextStyle(fontSize: 14),),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.all(15),
          child: Row(
            children: [
              Expanded(
                child:Text(LanguageLocalizations.of(_context).sign_content,style: TextStyle(color: ColorStyle.subLightTextColor),),
              ),
              Container(width: 15,),
              Expanded(
                flex: 4,
                child: Container(
                  height: 100,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ColorStyle.editBackgroundColor,
                    borderRadius: BorderRadius.circular(10)
                  ),
                  child: SingleChildScrollView(
                    child: Text(raw,style: TextStyle(fontSize: 14),),
                  ),
                ),
              ),
            ],
          ),
        ),

      ],
    ));
  }


  static String _signTypedDataV1(String raw){
    var rawJson = jsonDecode(raw);
    String signature = EthSigUtil.signTypedData(privateKey: Global.profile.currentAccount!.getDecodePrivateKey(), jsonData: jsonEncode(rawJson), version: TypedDataVersion.V1);
    return signature;
  }

  static String? _signTypedDataV4(String raw){
    logPrint(raw);
    try{
      var _eip712DomainType = [
        {
          "name": "name",
          "type": "string",
        },
        {
          "name": "version",
          "type": "string",
        },
        {
          "name": "chainId",
          "type": "uint256",
        },
        {
          "name": "verifyingContract",
          "type": "address",
        },
      ];
      var rawJson = jsonDecode(raw);
      // rawJson["types"]['EIP712Domain'] = _eip712DomainType;
      String signature = EthSigUtil.signTypedData(privateKey: Global.profile.currentAccount!.getDecodePrivateKey(), jsonData: jsonEncode(rawJson), version: TypedDataVersion.V4);
      return signature;
    }catch(e){
      print(e);
      return null;
    }

  }

  static void reload(){
    _webViewController?.reload();
  }

  static sendResult(String network, dynamic message, BigInt id) async {
    var script = "window.$network.sendResponse($id, \"$message\")";
    print("sendResult $script");
    await _webViewController?.runJavaScript(script);
  }

  static sendError(String network, dynamic message, BigInt id) async {
    var script = "window.$network.sendError($id, \"$message\")";
    print("sendError $script");
    await _webViewController?.runJavaScript(script);
  }


  static emitChainChanged(String network, num? id) async {
    var script = "window.$network.emitChainChanged($id)";
    await _webViewController?.runJavaScript(script);
  }

  static emitAccountChanged(String network, String? address) async {
    var setAddress = "window.ethereum.setAddress(\"$address\");";
    await _webViewController?.runJavaScript(setAddress);
    var script = "window.ethereum.emitAccountChanged(\"$address\")";
    await _webViewController?.runJavaScript(script);
  }

  static emitConnect(String network, num? id) async {
    var script = "window.$network.emitConnect($id)";
    await _webViewController?.runJavaScript(script);
  }


  static initDappConfig(){
    var chainId = Global.profile.currentNetwork?.chainNum;
    var rpcUrl = Global.profile.currentNetwork?.rpcUrl;
    var address = Global.profile.currentAccount?.address;
    var setConfig = """
          (function() {
            var config = {                
                ethereum: {
                    chainId: $chainId,
                    rpcUrl: "$rpcUrl",
                    address: "$address",
                    isMetaMask: true,
                    isTrust: false,
                }
            };
            window.ethereum.setConfig(config);
        })();
        """;
    _webViewController?.runJavaScript(setConfig);

  }


  static Future<void> getNodeList() async {
    try{
      var result = await Api().chainNodeList(Global.profile.currentNetwork?.chainNum);
      try{
        if(Global.profile.currentNetwork?.currentNode == null){
          Global.profile.currentNetwork?.currentNode = result[0];
          Global.profile.currentNetwork?.rpcUrl = result[0]["rpcUrl"];
          Provider.of<UserModel>(_context!, listen: false).network = Global.profile.currentNetwork;
        }
      }catch(e){
        print(e);
      }
    }catch(e){
      print(e);
    }
  }


}