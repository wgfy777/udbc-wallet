

import 'dart:convert';
import 'dart:typed_data';

import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';

import '../text.dart';

class Envelope{


  static Future<String?> query(String? rpcUrl, String? privateKey, dynamic data ) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(privateKey) || data == null){
      return null;
    }
    final client = Web3Client(rpcUrl!,Client());
    try {
      final credentials = EthPrivateKey.fromHex(privateKey!);
      final contract = DeployedContract(
        ContractAbi.fromJson(jsonEncode(tokenAbi), 'Token'),
        EthereumAddress.fromHex(data["ct"]),
      );
      final balance = await client.call(
        contract: contract,
        function: contract.function('allowance'),
        params: [credentials.address,EthereumAddress.fromHex(data["redpacketContract"])],
      );
      return balance[0].toString();
    } catch (error) {
      print(error.toString());
      return error.toString();
    }

  }

  static Future<String?> approve(String? rpcUrl, String? privateKey, dynamic data) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(privateKey) || data == null){
      return null;
    }
    final client = Web3Client(rpcUrl!,Client());
    try {
      final credentials = EthPrivateKey.fromHex(privateKey!);
      final networkId = await client.getNetworkId();

      final contract = DeployedContract(
        ContractAbi.fromJson(jsonEncode(tokenAbi),"Token"),
        EthereumAddress.fromHex(data["ct"]),
      );

      final transferMethod = contract.function('approve');
      // final transferData = transferMethod.encodeCall([receiver, amount]);

      final params = [EthereumAddress.fromHex(data["redpacketContract"]), BigInt.tryParse("0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF")]; // 设置授权额度

      final transaction = Transaction.callContract(
        contract: contract,
        function: transferMethod,
        parameters: params,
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

  static Future<String?> send(String? rpcUrl, String? privateKey, dynamic data) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(privateKey) || data == null){
      return null;
    }
    final client = Web3Client(rpcUrl!,Client());
    try {
      final credentials = EthPrivateKey.fromHex(privateKey!);
      final networkId = await client.getNetworkId();
      final contract = DeployedContract(
        ContractAbi.fromJson(jsonEncode(redpacketAbi),"RedPacket"),
        EthereumAddress.fromHex(data["redpacketContract"]),
      );

      final transferMethod = contract.function('createRedPacket');
      // final transferData = transferMethod.encodeCall([receiver, amount]);

      final params = [EthereumAddress.fromHex(data['ct']),BigInt.parse(data['amount'].toString()),BigInt.parse(data['count'].toString()),BigInt.parse(data['chatId'].toString()),BigInt.parse(data['redpacketNum'].toString()),BigInt.parse(data['type'].toString())];
      final transaction = Transaction.callContract(
        contract: contract,
        function: transferMethod,
        parameters: params,
      );


      var txHash = await client.sendTransaction(
        credentials,
        transaction,
        chainId: networkId,
      );
      print('transferhash====' + txHash);
      await client.dispose();
      return txHash;
    } catch (error) {
      print(error.toString());
      return error.toString();
    }

  }

  static Future<String?> receive(String? rpcUrl, String? privateKey, dynamic data) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(privateKey) || data == null){
      return null;
    }
    final client = Web3Client(rpcUrl!,Client());
    try {
      final credentials = EthPrivateKey.fromHex(privateKey!);
      final networkId = await client.getNetworkId();

      final contract = DeployedContract(
        ContractAbi.fromJson(jsonEncode(redpacketAbi),"RedPacket"),
        EthereumAddress.fromHex(data["redpacketContract"]),
      );

      final transferMethod = contract.function('claimRedPacket');

      var sign = Uint8List.fromList(TextUtils.hexToBytes(data["sign"]));
      final params = [BigInt.parse(data["redpacketNum"].toString()), BigInt.parse(data["idx"].toString()),BigInt.parse(data["amount"].toString()),sign];
      final transaction = Transaction.callContract(
        contract: contract,
        function: transferMethod,
        parameters: params,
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


  static Future<String?> refund(String? rpcUrl, String? privateKey, dynamic data) async {
    if(TextUtils.isEmpty(rpcUrl) || TextUtils.isEmpty(privateKey) || data == null){
      return null;
    }
    final client = Web3Client(rpcUrl!,Client());
    try {
      final credentials = EthPrivateKey.fromHex(privateKey!);
      final networkId = await client.getNetworkId();

      final contract = DeployedContract(
        ContractAbi.fromJson(jsonEncode(redpacketAbi),"RedPacket"),
        EthereumAddress.fromHex(data["redpacketContract"]),
      );

      final transferMethod = contract.function('backRedPacket');

      // var sign = Uint8List.fromList(TextUtils.hexToBytes(data["sign"]));
      final params = [BigInt.parse(data["redpacketNum"].toString())];
      final transaction = Transaction.callContract(
        contract: contract,
        function: transferMethod,
        parameters: params,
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


  static var tokenAbi=[
    {
      "inputs": [],
      "payable": false,
      "stateMutability": "nonpayable",
      "type": "constructor"
    },
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": true,
          "internalType": "address",
          "name": "owner",
          "type": "address"
        },
        {
          "indexed": true,
          "internalType": "address",
          "name": "spender",
          "type": "address"
        },
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "value",
          "type": "uint256"
        }
      ],
      "name": "Approval",
      "type": "event"
    },
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": true,
          "internalType": "address",
          "name": "previousOwner",
          "type": "address"
        },
        {
          "indexed": true,
          "internalType": "address",
          "name": "newOwner",
          "type": "address"
        }
      ],
      "name": "OwnershipTransferred",
      "type": "event"
    },
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": true,
          "internalType": "address",
          "name": "from",
          "type": "address"
        },
        {
          "indexed": true,
          "internalType": "address",
          "name": "to",
          "type": "address"
        },
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "value",
          "type": "uint256"
        }
      ],
      "name": "Transfer",
      "type": "event"
    },
    {
      "constant": true,
      "inputs": [
        {
          "internalType": "address",
          "name": "owner",
          "type": "address"
        },
        {
          "internalType": "address",
          "name": "spender",
          "type": "address"
        }
      ],
      "name": "allowance",
      "outputs": [
        {
          "internalType": "uint256",
          "name": "",
          "type": "uint256"
        }
      ],
      "payable": false,
      "stateMutability": "view",
      "type": "function"
    },
    {
      "constant": false,
      "inputs": [
        {
          "internalType": "address",
          "name": "spender",
          "type": "address"
        },
        {
          "internalType": "uint256",
          "name": "amount",
          "type": "uint256"
        }
      ],
      "name": "approve",
      "outputs": [
        {
          "internalType": "bool",
          "name": "",
          "type": "bool"
        }
      ],
      "payable": false,
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "constant": true,
      "inputs": [
        {
          "internalType": "address",
          "name": "account",
          "type": "address"
        }
      ],
      "name": "balanceOf",
      "outputs": [
        {
          "internalType": "uint256",
          "name": "",
          "type": "uint256"
        }
      ],
      "payable": false,
      "stateMutability": "view",
      "type": "function"
    },
    {
      "constant": true,
      "inputs": [],
      "name": "decimals",
      "outputs": [
        {
          "internalType": "uint8",
          "name": "",
          "type": "uint8"
        }
      ],
      "payable": false,
      "stateMutability": "view",
      "type": "function"
    },
    {
      "constant": false,
      "inputs": [
        {
          "internalType": "address",
          "name": "spender",
          "type": "address"
        },
        {
          "internalType": "uint256",
          "name": "subtractedValue",
          "type": "uint256"
        }
      ],
      "name": "decreaseAllowance",
      "outputs": [
        {
          "internalType": "bool",
          "name": "",
          "type": "bool"
        }
      ],
      "payable": false,
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "constant": true,
      "inputs": [],
      "name": "getOwner",
      "outputs": [
        {
          "internalType": "address",
          "name": "",
          "type": "address"
        }
      ],
      "payable": false,
      "stateMutability": "view",
      "type": "function"
    },
    {
      "constant": false,
      "inputs": [
        {
          "internalType": "address",
          "name": "spender",
          "type": "address"
        },
        {
          "internalType": "uint256",
          "name": "addedValue",
          "type": "uint256"
        }
      ],
      "name": "increaseAllowance",
      "outputs": [
        {
          "internalType": "bool",
          "name": "",
          "type": "bool"
        }
      ],
      "payable": false,
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "constant": true,
      "inputs": [],
      "name": "name",
      "outputs": [
        {
          "internalType": "string",
          "name": "",
          "type": "string"
        }
      ],
      "payable": false,
      "stateMutability": "view",
      "type": "function"
    },
    {
      "constant": true,
      "inputs": [],
      "name": "owner",
      "outputs": [
        {
          "internalType": "address",
          "name": "",
          "type": "address"
        }
      ],
      "payable": false,
      "stateMutability": "view",
      "type": "function"
    },
    {
      "constant": false,
      "inputs": [],
      "name": "renounceOwnership",
      "outputs": [],
      "payable": false,
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "constant": true,
      "inputs": [],
      "name": "symbol",
      "outputs": [
        {
          "internalType": "string",
          "name": "",
          "type": "string"
        }
      ],
      "payable": false,
      "stateMutability": "view",
      "type": "function"
    },
    {
      "constant": true,
      "inputs": [],
      "name": "totalSupply",
      "outputs": [
        {
          "internalType": "uint256",
          "name": "",
          "type": "uint256"
        }
      ],
      "payable": false,
      "stateMutability": "view",
      "type": "function"
    },
    {
      "constant": false,
      "inputs": [
        {
          "internalType": "address",
          "name": "recipient",
          "type": "address"
        },
        {
          "internalType": "uint256",
          "name": "amount",
          "type": "uint256"
        }
      ],
      "name": "transfer",
      "outputs": [
        {
          "internalType": "bool",
          "name": "",
          "type": "bool"
        }
      ],
      "payable": true,
      "stateMutability": "payable",
      "type": "function"
    },
    {
      "constant": false,
      "inputs": [
        {
          "internalType": "address",
          "name": "sender",
          "type": "address"
        },
        {
          "internalType": "address",
          "name": "recipient",
          "type": "address"
        },
        {
          "internalType": "uint256",
          "name": "amount",
          "type": "uint256"
        }
      ],
      "name": "transferFrom",
      "outputs": [
        {
          "internalType": "bool",
          "name": "",
          "type": "bool"
        }
      ],
      "payable": false,
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "constant": false,
      "inputs": [
        {
          "internalType": "address",
          "name": "newOwner",
          "type": "address"
        }
      ],
      "name": "transferOwnership",
      "outputs": [],
      "payable": false,
      "stateMutability": "nonpayable",
      "type": "function"
    }
  ];

  static var redpacketAbi = [
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": true,
          "internalType": "uint256",
          "name": "id",
          "type": "uint256"
        }
      ],
      "name": "BackRedPacket",
      "type": "event"
    },
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": true,
          "internalType": "address",
          "name": "from",
          "type": "address"
        },
        {
          "indexed": true,
          "internalType": "uint256",
          "name": "amount",
          "type": "uint256"
        },
        {
          "indexed": true,
          "internalType": "uint256",
          "name": "id",
          "type": "uint256"
        },
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "idx",
          "type": "uint256"
        },
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "time",
          "type": "uint256"
        }
      ],
      "name": "ClaimRedPacket",
      "type": "event"
    },
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": true,
          "internalType": "address",
          "name": "from",
          "type": "address"
        },
        {
          "indexed": true,
          "internalType": "uint256",
          "name": "amount",
          "type": "uint256"
        },
        {
          "indexed": true,
          "internalType": "uint256",
          "name": "id",
          "type": "uint256"
        },
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "count",
          "type": "uint256"
        },
        {
          "indexed": false,
          "internalType": "address",
          "name": "ct",
          "type": "address"
        },
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "_type",
          "type": "uint256"
        },
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "chatId",
          "type": "uint256"
        },
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "time",
          "type": "uint256"
        }
      ],
      "name": "CreateRedPacket",
      "type": "event"
    },
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": true,
          "internalType": "address",
          "name": "previousOwner",
          "type": "address"
        },
        {
          "indexed": true,
          "internalType": "address",
          "name": "newOwner",
          "type": "address"
        }
      ],
      "name": "OwnershipTransferred",
      "type": "event"
    },
    {
      "inputs": [],
      "name": "_signer",
      "outputs": [
        {
          "internalType": "address",
          "name": "",
          "type": "address"
        }
      ],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "uint256",
          "name": "redpacketNum",
          "type": "uint256"
        }
      ],
      "name": "backRedPacket",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "uint256",
          "name": "redpacketNum",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "idx",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "amount",
          "type": "uint256"
        },
        {
          "internalType": "bytes",
          "name": "signature",
          "type": "bytes"
        }
      ],
      "name": "claimRedPacket",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "address",
          "name": "ct",
          "type": "address"
        },
        {
          "internalType": "uint256",
          "name": "amount",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "count",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "chatId",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "redpacketNum",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "_type",
          "type": "uint256"
        }
      ],
      "name": "createRedPacket",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [],
      "name": "locking",
      "outputs": [
        {
          "internalType": "bool",
          "name": "",
          "type": "bool"
        }
      ],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [],
      "name": "owner",
      "outputs": [
        {
          "internalType": "address",
          "name": "",
          "type": "address"
        }
      ],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "uint256",
          "name": "",
          "type": "uint256"
        },
        {
          "internalType": "address",
          "name": "",
          "type": "address"
        }
      ],
      "name": "redPacketAddressMapping",
      "outputs": [
        {
          "internalType": "bool",
          "name": "",
          "type": "bool"
        }
      ],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "uint256",
          "name": "",
          "type": "uint256"
        }
      ],
      "name": "redPacketAmountIdMapping",
      "outputs": [
        {
          "internalType": "bool",
          "name": "",
          "type": "bool"
        }
      ],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "uint256",
          "name": "",
          "type": "uint256"
        }
      ],
      "name": "redPacketIdInfoMapping",
      "outputs": [
        {
          "internalType": "uint256",
          "name": "id",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "chatId",
          "type": "uint256"
        },
        {
          "internalType": "address",
          "name": "ct",
          "type": "address"
        },
        {
          "internalType": "uint256",
          "name": "totalAmount",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "count",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "_type",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "remainAmount",
          "type": "uint256"
        },
        {
          "internalType": "uint256",
          "name": "remainCount",
          "type": "uint256"
        },
        {
          "internalType": "address",
          "name": "createAddress",
          "type": "address"
        }
      ],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "uint256",
          "name": "",
          "type": "uint256"
        }
      ],
      "name": "redPacketIdMapping",
      "outputs": [
        {
          "internalType": "bool",
          "name": "",
          "type": "bool"
        }
      ],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [],
      "name": "renounceOwnership",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "bool",
          "name": "flag",
          "type": "bool"
        }
      ],
      "name": "setLocking",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "address",
          "name": "addr",
          "type": "address"
        }
      ],
      "name": "setSigner",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "address",
          "name": "newOwner",
          "type": "address"
        }
      ],
      "name": "transferOwnership",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    }
  ];

}