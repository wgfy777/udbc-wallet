import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:FlutterProject/common/api_exception.dart';
import 'package:FlutterProject/common/file_utils.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/models/coin.dart';
import 'package:FlutterProject/models/notice.dart';
import 'package:FlutterProject/models/transfer_record.dart';
import 'package:FlutterProject/states/profile_change_notifier.dart';
import 'package:device_info_plus/device_info_plus.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http_parser/http_parser.dart';
import 'package:provider/provider.dart';
import 'package:FlutterProject/common/net/interceptors/log_interceptor.dart';
import 'package:crypto/crypto.dart';
import 'package:convert/convert.dart';
import 'package:http/http.dart' as http;


import '../models/country.dart';
import '../models/moment.dart';
import '../models/network.dart';
import '../models/nft.dart';
import '../models/user.dart';

class Api {
  // 在网络请求过程中可能会需要使用当前的context信息，比如在请求失败时
  // 打开一个新路由，而打开新路由需要context信息。
//  String _baseUrl =  'https://app.goodlucktrading.net/cdb-app-api/v2';
  Api([this.context]) {
    init();
    _options = Options(extra: {"context": context});
  }


  BuildContext? context;
  Options? _options;
  static Dio dio = new Dio(BaseOptions(
    baseUrl: Global.isRelease ? Global.baseURL + "/app/api" : Global.baseURL + "/app/api",
    // baseUrl: 'https://app.goodlucktrading.net/cdb-app-api/v2', //上线服务器
    headers: {
//      HttpHeaders.acceptHeader: "application/vnd.github.squirrel-girl-preview,\""
    },
  ));

  static void init() {
    // 添加缓存插件
    dio.options.connectTimeout = Duration(milliseconds: 60000);
    dio.options.receiveTimeout = Duration(milliseconds: 60000);
    // dio.interceptors.add(Global.netCache);
    // dio.interceptors.add(new LogsInterceptors());
    // 设置用户token（可能为null，代表未登录）
    dio.options.headers['token'] = Global.profile.token;
    dio.options.headers['lang'] = Global.profile.locale;
    dio.options.headers['appType'] = Platform.isIOS ? "ios" : "android";
    dio.options.headers['appToken'] = Global.pushToken;
    dio.options.headers['app_version'] = Global.packageInfo?.version;

    // 在调试模式下需要抓包调试，所以我们使用代理，并禁用HTTPS证书校验
//    if (!Global.isRelease) {
//      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
//          (client) {
//        client.findProxy = (uri) {
//          return "PROXY 10.95.241.180:8888";
//        };
//        //代理工具会提供一个抓包的自签名证书，会通不过证书校验，所以我们禁用证书校验
//        client.badCertificateCallback =
//            (X509Certificate cert, String host, int port) => true;
//      };
//    }
  }

  String _createAuth(){
    var appkey = Global.profile.token ?? Global.defaultToken;
    var timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    var once = "";
    for(int i =0;i<6;i++){
      once = once + Random().nextInt(10).toString();
    }
    var signature = MD5(appkey+timestamp.toString()+once.toString()+Global.appSecret).substring(16);
    return 'AUTH appkey="${appkey}",timestamp="${timestamp}",once="${once}",signature="${signature}"';
  }

  Future<Map<String, dynamic>?> get(
      String path, Map<String, dynamic> map) async {
    var response = await dio.get(path,
        queryParameters: map,
        options: Options(headers: {}, extra: {'refresh': true}));
    return processResponse(response,path);
  }

  /*
    表单形式
   */
  Future<Map<String, dynamic>?> post(
      String path, Map<String, dynamic> map,
      [bool json = false]) async {
    // print("==>lang:${Global.profile.locale}");
    print("==>path:${path}");
    var response = await dio.post(path,
        data: map,
        options: json
            ? Options(contentType: "application/json", headers: {
                "Content-Type": "application/json",})
            : Options(
                contentType: "application/x-www-form-urlencoded",
                headers: {"Content-Type": "application/x-www-form-urlencoded",}));
    return processResponse(response,path);
  }

  Future<Map<String, dynamic>?> processResponse(Response response,String path) async {
    if (response.statusCode == 200) {
      var data = response.data;
      int code = data["code"];
      String msg = data["msg"] ?? "";
      switch(code){
        case 0:
        case 200:
          return data;
        case 500:
          throw Exception("Internal server error");
        case 401:
          Global.netCache.cache.clear();
          Global.profile.token = null;
          // showError(context, msg);
          if (context != null) {
            // Provider.of<UserModel>(context!, listen: false).user = null;
            Navigator.of(context!).pushNamedAndRemoveUntil("login", (Route route) =>false);
          }
          return null;
        default:
          if(context != null){
            showError(context, msg);
          }
          print('==========================================================' + path);
          throw ApiException('$msg($code)');
      }
    }
    throw Exception("Internal server error");
  }

  // 发送短信 type:1注册；2验证码登录；3找回登录密码；4找回支付密码；5绑定手机号；6更换绑定手机号
  Future<dynamic> sendSMSCode(String country, String phoneNumber, String type) async {
    var data = await post("/common/sendSMSCode", {'country': country, 'phoneNumber': phoneNumber, 'type': type},true);
    return data?["data"];
  }

  // 发送email type:1注册；2验证码登录；3找回登录密码；4找回支付密码；5绑定；6更换绑定手机号；7绑定google验证器
  Future<dynamic> sendEmailCode(String email, String type) async {
    var data = await post("/common/sendEmailCode", {'email': email,  'type': type},true);
    return data?["data"];
  }


  Future<dynamic> addAddress(String? address,String? nickName,String? avatar) async {
    var data = await post("/user/add/address", {"address":address,"userAddress":address,"nickName":nickName,"avatar":avatar},true);
    return data?["data"];
  }

  Future<dynamic> chainAdd(String? name,String? rpcUrl,String? chainNum,String? coin,String? explorerUrl) async {
    var data = await post("/chain/add", {'name': name,'rpcUrl': rpcUrl,'chainNum': chainNum,'coin': coin,'explorerUrl': explorerUrl},true);
    return data?["data"];
  }

  Future<dynamic> coinAdd(String? address,String? coin,String? decimal,int? chainNum) async {
    var data = await post("/coin/add", {'address': address,'coin': coin,'decimal': decimal,'chainNum': chainNum},true);
    return data?["data"];
  }

  Future<dynamic> coinAddV1(String? address,String? coin,String? decimal,int? chainNum) async {
    var data = await post("/coin/add/v1", {'contractAddress': address,'coin': coin,'decimal': decimal,'chainNum': chainNum},true);
    return data?["data"];
  }

  Future<dynamic> coinInfo(String? address,int? chainNum) async {
    var data = await post("/coin/info", {'address': address,'chainNum': chainNum},true);
    return data?["data"];
  }


  Future<dynamic> coinInfoV1(String? address,int? chainNum) async {
    var data = await post("/coin/info/v1", {'contractAddress': address,'chainNum': chainNum},true);
    return data?["data"];
  }

  Future<List<Network?>?> chainHotList() async {
    var data = await post("/chain/hot/list", {},true);
    return NetworkList.fromJsonList(data?["data"]).list;
  }

  Future<List<Coin?>?> coinHotList(int? chainNum) async {
    var data = await post("/coin/hot/list", {"chainNum":chainNum},true);
    return CoinList.fromJsonList(data?["data"]).list;
  }


  Future<List<Nft?>?> coinHotNftList(int? chainNum) async {
    var data = await post("/coin/hot/nft/list", {"chainNum":chainNum},true);
    return NftList.fromJsonList(data?["data"]).list;
  }

  Future<dynamic> coinNftAdd(int? chainNum,String? contractAddress) async {
    var data = await post("/coin/nft/add", {"chainNum":chainNum,"contractAddress":contractAddress},true);
    return data?["data"];
  }

  Future<Coin?> coinMain(int? chainNum) async {
    var data = await post("/coin/main", {"chainNum":chainNum},true);
    return Coin.fromJson(data?["data"]);
  }

  Future<List<TransferRecord?>?> transactionList({int? chainNum,String? contractAddress,String? address,String? type}) async {
    var data = await post("/transaction/list", {"chainNum":chainNum,"contractAddress":contractAddress,"address":address,"type":type},true);
    return TransferRecordList.fromJsonList(data?["data"]).list;
  }


  Future<List<TransferRecord?>?> transactionListV1({int? chainNum,String? contractAddress,String? address,String? type,int? pageNum}) async {
    var data = await post("/transaction/list/v1", {"chainNum":chainNum,"contractAddress":contractAddress,"address":address,"type":type,"pageNum":pageNum},true);
    return TransferRecordList.fromJson(data?["data"]).list;
  }

  Future<List<TransferRecord?>?> transactionListV2({int? chainNum,String? contractAddress,String? address,String? type,int? pageNum}) async {
    var data = await post("/transaction/list/v2", {"chainNum":chainNum,"contractAddress":contractAddress,"address":address,"type":type,"pageNum":pageNum},true);
    return TransferRecordList.fromJson(data?["data"]).list;
  }

  Future<dynamic> userUpdate(String? address,String? nickName,String? avatar) async {
    if (Global.profile.currentAccount?.type == "1") {
      return {};
    }
    var data = await post("/user/update", {"address":address,"userAddress":address,"nickName":nickName,"avatar":avatar},true);
    return data?["data"];
  }


  Future<dynamic> chatLogin(String? address,String? password,String? nickName) async {
    var data = await post("/chat/login", {"address":address,"password":password,"nickName":nickName},true);
    return data?["data"];
  }

  Future<dynamic> chatUserInfo(String? address) async {
    var data = await post("/chat/user/info", {"address":address,"userAddress":address},true);
    return data?["data"];
  }

  Future<dynamic> chatCategoryGroup(String? address) async {
    var data = await post("/chat/category/group", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> coinMyList(String? address,int? chainNum) async {
    var data = await post("/coin/my/list", {"address":address,"chainNum":chainNum},true);
    return data?["data"];
  }


  Future<dynamic> chatSearch(String? address,String? name) async {
    var data = await post("/chat/search", {"address":address,"name":name},true);
    return data?["data"];
  }

  Future<dynamic> chatJoin(String? address, {int? chatType,String? toAddress,int? chatId}) async {
    var data = await post("/chat/join", {"address":address,"chatType":chatType,"toAddress":toAddress,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> chatUnreadList(String? address, {int? chatId}) async {
    var data = await post("/chat/notread/list", {"address":address,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> chatUnreadListV1(String? address, {int? chatId}) async {
    var data = await post("/chat/notread/list/v1", {"address":address,"chatId":chatId},true);
    return data?["data"];
  }


  Future<dynamic> chatUpdateRead(String? address,int? chatId, {String? msgIds}) async {
    var data = await post("/chat/update/read", {"address":address,"chatId":chatId,"msgIds":msgIds},true);
    return data?["data"];
  }

  Future<dynamic> chatFriendBook(String? address) async {
    var data = await post("/chat/friend/book", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> chatSessionList(String? address) async {
    var data = await post("/chat/statis/list", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> chatSessionListV1(String? address) async {
    var data = await post("/chat/statis/list/v1", {"address":address},true);
    return data?["data"];
  }


  Future<dynamic> chatSessionListAll(String? address) async {
    var data = await post("/chat/statis/list/all", {"address":address},true);
    return data?["data"];
  }
  Future<dynamic> chatSessionListAllV2(String? address) async {
    var data = await post("/chat/statis/list/all/v2", {"address":address},true);
    return data?["data"];
  }
  Future<dynamic> chatMsgListV2(String? address, {int? chatId, String? msg_uuid, int? pageSize}) async {
    var data = await post("/chat/msg/list/v2", {"address":address,"chatId":chatId,"msg_uuid":msg_uuid ?? "","pageSize":pageSize ?? ""},true);
    return data?["data"];
  }


  Future<dynamic> chatGroupCreate(String? address,List<String?>? addressList,{String? name,String? des,String? backImg,}) async {
    var data = await post("/chat/group/create", {"address":address,"addressList":addressList,"name":name,"des":des,"backImg":backImg},true);
    return data?["data"];
  }

  Future<dynamic> chatSessionDel(String? address,int? chatId,) async {
    var data = await post("/chat/session/del", {"address":address,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> chatAgoraToken(String? address,int? chatId,) async {
    var data = await post("/chat/agora/token", {"address":address,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> chatGroupInfo(String? address,int? chatId,) async {
    var data = await post("/chat/group/info", {"address":address,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> chatGroupUpdate(String? address,int? chatId,{String? name,String? des,String? backImg,String? avatar,int? crearDays,int? addFriend,}) async {
    var data = await post("/chat/group/update", {"address":address,"chatId":chatId,"name":name,"des":des,"backImg":backImg,"avatar":avatar,"crearDays":crearDays,"addFriend":addFriend},true);
    return data?["data"];
  }

  Future<dynamic> groupVerifyOpen(String? address,int? chatId,int? verify) async {
    var data = await post("/group/verify/open", {"address":address,"chatId":chatId,"verify":verify},true);
    return data?["data"];
  }

  Future<dynamic> groupApply(String? address,int? chatId) async {
    var data = await post("/group/apply", {"address":address,"chatId":chatId},true);
    return data?["data"];
  }


  Future<dynamic> groupApplyList(String? address) async {
    var data = await post("/group/apply/list", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> groupApplyCount(String? address) async {
    var data = await post("/group/apply/count", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> groupVerify(String? address,String? applyId,String? status) async {
    var data = await post("/group/verify", {"address":address,"applyId":applyId,"status":status},true);
    return data?["data"];
  }

  Future<dynamic> groupAdminAdd(String? address,String? userAddress,int? chatId) async {
    var data = await post("/group/admin/add", {"address":address,"userAddress":userAddress,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> groupAdminDel(String? address,String? userAddress,int? chatId) async {
    var data = await post("/group/admin/del", {"address":address,"userAddress":userAddress,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> groupUserMute(String? address,String? userAddress,int? chatId,String? muteFlag) async {
    var data = await post("/group/user/mute", {"address":address,"userAddress":userAddress,"chatId":chatId,"muteFlag":muteFlag},true);
    return data?["data"];
  }


  Future<dynamic> getGroupUserMute(String? address,String? userAddress,int? chatId) async {
    var data = await post("/group/user/mute", {"address":address,"userAddress":userAddress,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> chatGroupUserList(String? address,int? chatId,) async {
    var data = await post("/chat/group/user/list", {"address":address,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> chatGroupUserAdd(String? address,int? chatId,List<String?>? addressList,) async {
    var data = await post("/chat/group/user/add", {"address":address,"chatId":chatId,"addressList":addressList},true);
    return data?["data"];
  }

  Future<dynamic> chatGroupUserDel(String? address,int? chatId,List<String?>? addressList,) async {
    var data = await post("/chat/group/user/del", {"address":address,"chatId":chatId,"addressList":addressList},true);
    return data?["data"];
  }

  Future<dynamic> chatGroupExit(String? address,int? chatId,) async {
    var data = await post("/chat/group/exit", {"address":address,"chatId":chatId,},true);
    return data?["data"];
  }

  Future<dynamic> chatUserRemark(String? address,int? chatId,String? toAddress,String? remark,) async {
    var data = await post("/chat/user/remark", {"address":address,"chatId":chatId,"toAddress":toAddress,"remark":remark,},true);
    return data?["data"];
  }

  Future<dynamic> chatClear(String? address,int? chatId,) async {
    var data = await post("/chat/clear", {"address":address,"chatId":chatId,},true);
    return data?["data"];
  }


  Future<dynamic> chatConfig(String? address,int? chatId,{int? clearDays,int? topFlag,int? msgFreeFlag}) async {
    var data = await post("/chat/config", {"address":address,"chatId":chatId,"clearDays":clearDays,"topFlag":topFlag,"msgFreeFlag":msgFreeFlag,},true);
    return data?["data"];
  }


  Future<dynamic> getChatConfig(String? address,int? chatId) async {
    var data = await post("/chat/config/query", {"address":address,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> envelopeCreate(String? address,String? contractAddress,int? chatId,String? amount,String? count,int? chainNum,int? type,String? remark) async {
    var data = await post("/redpacket/create/data", {"address":address,"ct":contractAddress,"chatId":chatId,"amount":amount,"count":count,"chainNum":chainNum,"type":type,"remark":remark,},true);
    return data?["data"];
  }

  Future<dynamic> envelopeClaimSign(String? address,String? redpacketNum) async {
    var data = await post("/redpacket/claim/sign", {"address":address,"redpacketNum":redpacketNum,},true);
    return data?["data"];
  }

  Future<dynamic> envelopeDetail(String? address,String? redpacketNum) async {
    var data = await post("/redpacket/detail", {"address":address,"redpacketNum":redpacketNum,},true);
    return data?["data"];
  }

  Future<dynamic> envelopeReceive(String? address) async {
    var data = await post("/redpacket/receive", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> envelopeSend(String? address) async {
    var data = await post("/redpacket/send", {"address":address},true);
    return data?["data"];
  }


  Future<dynamic> envelopeExpiredCount(String? address) async {
    var data = await post("/redpacket/expired/count", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> envelopeBackList(String? address) async {
    var data = await post("/redpacket/back/list", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> envelopeBackDetail(String? address,String? redpacketNum) async {
    var data = await post("/redpacket/back/detail", {"address":address,"redpacketNum":redpacketNum},true);
    return data?["data"];
  }

  Future<dynamic> appVersion(String? appType) async {
    var data = await post("/app/version", {"appType":appType,},true);
    return data?["data"];
  }

  Future<dynamic> getNoticeInfo(String? address) async {
    var data = await post("/notice/info", {"address":address,},true);
    return data?["data"];
  }

  Future<dynamic> chainNodeList(int? chainNum) async {
    var data = await post("/chain/node/list", {"chainNum":chainNum,},true);
    return data?["data"];
  }

  Future<dynamic> dappInfo(String? address) async {
    var data = await post("/dapp/info", {"address":address,},true);
    return data?["data"];
  }

  Future<dynamic> dappInfoV1(String? address,int? chainNum) async {
    var data = await post("/dapp/info/v1", {"address":address,"chainNum":chainNum,},true);
    return data?["data"];
  }


  Future<dynamic> bannerList(String? address,String? position) async {
    var data = await post("/banner/list", {"address":address,"position":position,},true);
    return data?["data"];
  }

  Future<dynamic> transactionUpdateRecord(int? chainNum,String? fromAddress,String? toAddress,String? hash,String? amount,{String? contractAddress}) async {
    var data = await post("/transaction/update/record", {"chainNum":chainNum,"fromAddress":fromAddress,"toAddress":toAddress,"hash":hash,"amount":amount,"contractAddress":contractAddress,},true);
    return data?["data"];
  }

  Future<dynamic> groupNoticeList(String? address,int? chatId) async {
    var data = await post("/group/notice/list", {"address":address,"chatId":chatId},true);
    return data?["data"];
  }

  Future<dynamic> getNewsList(String? address,int? pageNum,int? pageSize) async {
    var data = await post("/v1/news/list", {"address":address,"pageNum":pageNum,"pageSize":pageSize},true);
    return data?["data"];
  }

  Future<dynamic> getNewsDetail(String? address,int? newsId) async {
    var data = await post("/v1/news/detail", {"address":address,"newsId":newsId},true);
    return data?["data"];
  }


  Future<dynamic> getNoticeList(String? address,int? pageNum,int? pageSize) async {
    var data = await post("/v1/notice/list", {"address":address,"pageNum":pageNum,"pageSize":pageSize},true);
    return data?["data"];
  }

  Future<dynamic> getNoticeDetail(String? address,int? noticeId) async {
    var data = await post("/v1/notice/detail", {"address":address,"noticeId":noticeId},true);
    return data?["data"];
  }

  Future<dynamic> getBalance(String? address,int? chainNum) async {
    var data = await post("/transaction/main/balance", {"address":address,"chainNum":chainNum},true);
    return data?["data"];
  }

  Future<dynamic> getFee(String? address,int? chainNum) async {
    var data = await post("/transaction/fee", {"address":address,"chainNum":chainNum},true);
    return data?["data"];
  }

  Future<dynamic> getUTXO(String? address,int? chainNum) async {
    var data = await post("/transaction/utxo", {"address":address,"chainNum":chainNum},true);
    return data?["data"];
  }

  Future<dynamic> groupNoticeDel(String? address,int? id) async {
    var data = await post("/group/notice/del", {"address":address,"id":id},true);
    return data?["data"];
  }

  Future<dynamic> userAddToken(String? address,String? token) async {
    var data = await post("/user/add/token", {"userAddress":address,"address":address,"token":token,"appType":Platform.isIOS ? "ios" : "android"},true);
    return data?["data"];
  }

  Future<dynamic> friendCircleAdd({String? address,String? content,String? areType,List<String?>? members,List<String?>? imageList}) async {
    var data = await post("/friend/circle/add", {"address":address,"content":content,"areType":areType,"members":members,"imageList":imageList},true);
    return data?["data"];
  }

  Future<MomentList?> friendCircleMyList({String? address,int? pageNum,String? pageSize = "20"}) async {
    var data = await post("/friend/circle/my/list", {"address":address,"pageNum":pageNum,"pageSize":pageSize},true);
    return MomentList.fromJson(data?["data"]);
  }

  Future<MomentList?> friendCircleOfUser({String? address,String? userAddress,int? pageNum,String? pageSize = "20"}) async {
    var data = await post("/friend/circle/user/list", {"address":address,"userAddress":userAddress,"pageNum":pageNum,"pageSize":pageSize},true);
    return MomentList.fromJson(data?["data"]);
  }

  Future<dynamic> friendCircleDel({String? address,int? id}) async {
    var data = await post("/friend/circle/del", {"address":address,"id":id},true);
    return data?["data"];
  }


  Future<dynamic> friendCircleMsgList({String? address}) async {
    var data = await post("/friend/circle/msg/list", {"address":address},true);
    return data?["data"];
  }


  Future<dynamic> friendCircleMsgCount({String? address}) async {
    var data = await post("/friend/circle/msg/count", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> friendCircleMsgRead({String? address}) async {
    var data = await post("/friend/circle/msg/read", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> friendCircleMsgClear({String? address}) async {
    var data = await post("/friend/circle/msg/clear", {"address":address},true);
    return data?["data"];
  }

  Future<Moment?> friendCircleDetail({String? address,int? circleId}) async {
    var data = await post("/friend/circle/detail", {"address":address,"circleId":circleId},true);
    print(jsonEncode(data?["data"]));
    return Moment.fromJson(data?["data"]);
  }

  Future<dynamic> friendCircleLike({String? address,int? circleId,bool? add}) async {
    var data = await post("/friend/circle/like", {"address":address,"circleId":circleId,"add":add},true);
    return data?["data"];
  }


  Future<dynamic> friendCircleCommentAdd({String? address,int? circleId,String? content,String? toAddress}) async {
    var data = await post("/friend/circle/comment/add", {"address":address,"circleId":circleId,"content":content,"toAddress":toAddress},true);
    return data?["data"];
  }

  Future<dynamic> friendCircleCommentDel({String? address,int? id}) async {
    var data = await post("/friend/circle/comment/del", {"address":address,"id":id},true);
    return data?["data"];
  }


  Future<dynamic> friendCircleAreTypeUpdate({String? address,int? id,int? areType,List<String?>? members}) async {
    var data = await post("/friend/circle/areType/update", {"address":address,"id":id,"areType":areType,"members":members},true);
    return data?["data"];
  }

  Future<dynamic> userDelToken(String? address) async {
    var data = await post("/user/del/token", {"userAddress":address},true);
    return data?["data"];
  }

  Future<dynamic> groupNoticeAdd(String? address,int? chatId,String? title,String? content) async {
    var data = await post("/group/notice/add", {"address":address,"chatId":chatId,"title":title,"content":content},true);
    return data?["data"];
  }

  Future<dynamic> groupMyList(String? address) async {
    var data = await post("/group/my/list", {"address":address},true);
    return data?["data"];
  }

  Future<dynamic> publicTagList(String? address) async {
    var data = await post("/public/tag/list", {"address":address,"pageNum":1,"pageSize":100},true);
    return data?["data"];
  }


  Future<dynamic> communityPublicList(String? address,int? pageNum,int? pageSize,int? tagId) async {
    var data = await post("/community/public/list", {"address":address,"pageNum":pageNum,"pageSize": pageSize,"tagId":tagId},true);
    return data?["data"];
  }
  Future<dynamic> communityCollectList(String? address,int? pageNum,int? pageSize,int? tagId) async {
    var data = await post("/community/collect/list", {"address":address,"pageNum":pageNum,"pageSize": pageSize,"tagId":tagId},true);
    return data?["data"];
  }
  Future<dynamic> communityMyList(String? address,int? pageNum,int? pageSize) async {
    var data = await post("/community/my/list", {"address":address,"pageNum":pageNum,"pageSize": pageSize},true);
    return data?["data"];
  }

  Future<dynamic> communityDel(String? address,int communityId) async {
    var data = await post("/community/del", {"address":address,"communityId" :communityId},true);
    return data?["data"];
  }
  Future<dynamic> communityCollect(String? address,int? communityId,bool? add) async {
    var data = await post("/community/collect", {"address":address,"communityId":communityId,"add":add},true);
    return data?["data"];
  }
  Future<dynamic> communityAdd(String? address,String? name,String? nameen,String? avatar,String? introduction,String? wxGroupId,List? tagList,List? linkList) async {
    var data = await post("/community/add", {"address":address,"name":name,"nameen":nameen,"avatar":avatar,"introduction":introduction,"wxGroupId":wxGroupId,"tagList":tagList,"linkList":linkList,},true);
    return data?["data"];
  }


  // 积分任务相关
  Future<dynamic> ptInfo(String? address) async {
    var data = await post("/pt/info", {"address":address},true);
    return data?["data"];
  }
  Future<dynamic> ptCheckinSubmit(String? address) async {
    var data = await post("/pt/checkin/submit", {"address":address},true);
    return data?["data"];
  }
  Future<dynamic> ptTaskInfo(String? address) async {
    var data = await post("/pt/task/info", {"address":address},true);
    return data?["data"];
  }
  Future<dynamic> ptTaskSubmit(String? address,int? taskCode) async {
    var data = await post("/pt/task/submit", {"address":address,"taskCode":taskCode},true);
    return data?["data"];
  }
  Future<dynamic> ptBindParent(String? address,String? invitationCode) async {
    var data = await post("/pt/bind/parent", {"address":address,"invitationCode":invitationCode},true);
    return data?["data"];
  }
  Future<dynamic> ptAssetLogList(String? address,int? pageNum,int? pageSize) async {
    var data = await post("/pt/asset/log/list", {"address":address,"pageNum":pageNum,"pageSize": pageSize},true);
    return data?["data"];
  }
  Future<dynamic> nftBalanceList(String? address,String? chainNum) async {
    var data = await post("/nft/balance/list", {"address":address,"chainNum":chainNum},true);
    return data?["data"];
  }
  Future<dynamic> nftAssetsList(String? address,String? chainNum,String? contractAddress,String? protocolType) async {
    var data = await post("/nft/list", {"address":address,"chainNum":chainNum,"contractAddress":contractAddress,"protocolType":protocolType},true);
    return data?["data"];
  }
  Future<dynamic> problemAdd(String? address,String? title,String? content,String? images,String? videos) async {
    var data = await post("/problem/add", {"address":address,"title":title,"content":content,"images":images,"videos":videos},true);
    return data?["data"];
  }
  Future<dynamic> problemRecord(String? address) async {
    var data = await post("/problem/record", {"address":address},true);
    return data?["data"];
  }



  // 获取用户信息
  Future<AppUser> getUserInfo() async {
    var data = await post("/user/info", {});
    var user = AppUser.fromJson(data?["data"]);
    Provider.of<UserModel>(context!, listen: false).user = user;
    return user;
  }

  //上传图片
  Future<dynamic> upLoadAvatar(File image) async {
    String imagePath = image.path;
    FormData formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(
        imagePath,
        filename: imagePath.substring(imagePath.lastIndexOf("/") + 1),
      )
    });
    var result = await dio.post("/face/upload",
      data: formData,
      options: Options(
          contentType: "application/x-www-form-urlencoded",
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
            "lang": Global.profile.locale,
            "app_version": Global.packageInfo?.version
          }),
      onSendProgress: (int count, int total) {},
    );
    print("---->" + result.toString());
    var response = await processResponse(result,'face/upload');
    print("----->" + response.toString());
    return response;
  }

  //下载文件
  Future<dynamic> download(String urlPath, String savePath, {DownloadProgressCallBack? downloadProgressCallBack}) async {
    return await dio.download(urlPath, savePath, onReceiveProgress: downloadProgressCallBack);
  }

  //上传文件
  Future<dynamic> upLoadFile3(File file,String? address,{ProgressCallback? progressCallback}) async {
    String fileName = file.path.substring(file.path.lastIndexOf("/")+1);
    List<String> fileNames = fileName.split(".");
    String name = fileNames[0].substring(0,min(fileNames[0].length, 50));
    fileName = name +"."+ (fileNames.length > 1 ? fileNames[1]:"");

    var multipartFile = await MultipartFile.fromFile(
      file.path,
      filename: fileName,
    );

    FormData formData = FormData.fromMap({"file": multipartFile,"address": address});

    var result = await dio.put("/upload",
      data: formData,
      onSendProgress: progressCallback,
    );

    if(result.statusCode != 200){
      throw ApiException('${result.statusMessage}(${result.statusCode})');
    }

    // print("---->" + result.toString());
    Map<String,dynamic> map = {};
    var response = await processResponse(result,'upload');
    map["url"] = response?["url"];
    map["fileId"] = -1;
    return map;
  }

  //上传文件
  Future<dynamic> upLoadFile(File file,String? address,{ProgressCallback? progressCallback}) async {
    String fileName = file.path.substring(file.path.lastIndexOf("/")+1);
    // String name = fileName.substring(0,fileName.lastIndexOf("."));
    // String type = fileName.substring(fileName.lastIndexOf("."));
    // fileName = name + type;
    var data = await post("/aws/sign", {"fileName":fileName,"address":address},true);
    print(data);
    String preUrl = data?['data']["preUrl"];
    String urlImage = data?['data']["urlImage"];
    int fileId = data?['data']["fileId"];

    // int totalBytes = file.lengthSync();



    // var response = await http.put(Uri.parse(preUrl),body: await file.readAsBytes());
    // print("---->" + response.statusCode.toString());

    Dio dio = Dio();

    Uint8List fileBytes = file.readAsBytesSync();

    Options options = Options(
        contentType: MediaType('application', FileUtils.getType(file.path) ?? "").mimeType,
        headers: {
          'Accept': "*/*",
          'Content-Length': fileBytes.length,
          'Connection': 'keep-alive',
          'User-Agent': 'PostmanRuntime/7.32.3',
          'Accept-Encoding': 'gzip, deflate, br'
        }
    );

    var result = await dio.put(preUrl,
      data: file.openRead(),
      options: options,
      onSendProgress: progressCallback,
    );

    if(result.statusCode != 200){
      throw ApiException('${result.statusMessage}(${result.statusCode})');
    }

    // print("---->" + result.toString());
    Map<String,dynamic> map = {};
    map["url"] = urlImage;
    map["fileId"] = fileId;
    return map;
  }

  //上传文件
  Future<dynamic> upLoadFile2(File file,String? address,{ProgressCallback? progressCallback}) async {
    String fileName = file.path.substring(file.path.lastIndexOf("/")+1);
    // String name = fileName.substring(0,fileName.lastIndexOf("."));
    // String type = fileName.substring(fileName.lastIndexOf("."));
    // fileName = name + type;
    var data = await post("/oss/access", {"fileName":fileName,"address":address},true);
    print(data);
    String preUrl = data?['data']["host"];
    String urlImage = data?['data']["fileUrl"];
    var fileId = data?['data']["signature"];

    Dio dio = Dio();
    FormData formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(
        file.path,
        filename: fileName,
        contentType: MediaType('application', FileUtils.getType(file.path) ?? "")
      ),
      "OSSAccessKeyId": data?['data']["OSSAccessKeyId"],
      "policy": data?['data']["policy"],
      "signature": data?['data']["signature"],
      "key": data?['data']["key"],
      "expire": data?['data']["expire"],
      "success_action_status": data?['data']["success_action_status"],
    });
    var result = await dio.post(preUrl,
      data: formData,
      onSendProgress: progressCallback,
    );

    if(result.statusCode != 200){
      throw ApiException('${result.statusMessage}(${result.statusCode})');
    }

    // print("---->" + result.toString());
    Map<String,dynamic> map = {};
    map["url"] = urlImage;
    map["fileId"] = null;
    return map;
  }

  //上传多文件
  Future<dynamic> upLoadFiles(List<File> files) async {

    List uploadList = [];
    for (var file in files) {
      var multipartFile = await MultipartFile.fromFile(
        file.path,
        filename: file.path.substring(file.path.lastIndexOf("/") + 1),
      );
      uploadList.add(multipartFile);
    }

    FormData formData = FormData.fromMap({"files": uploadList});

    var result = await dio.post("/upload/file",
      data: formData,
      options: Options(
          contentType: "application/x-www-form-urlencoded",
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
            "lang": Global.profile.locale,
            "app_version": Global.packageInfo?.version
          }),
      onSendProgress: (int count, int total) {},
    );
    print("---->" + result.toString());
    var response = await processResponse(result,'upload/file');
    print("----->" + response.toString());
    return response;
  }


  //上传证件
  Future<dynamic> upLoadCredentialToAdvance(File frontImage,File backImage,String region,String cardType) async {
    FormData formData = FormData.fromMap({
      "frontFile": await MultipartFile.fromFile(
        frontImage.path,
        filename: frontImage.path.substring(frontImage.path.lastIndexOf("/") + 1),
      ),
      "backImage": await MultipartFile.fromFile(
        backImage.path,
        filename: backImage.path.substring(backImage.path.lastIndexOf("/") + 1),
      ),
      "region": region,
      "cardType": cardType,
    });
    var result = await dio.post("/upload/file",
      data: formData,
      options: Options(
          contentType: "application/x-www-form-urlencoded",
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
            "lang": Global.profile.locale,
            "auth": _createAuth(),
            "app_version": Global.packageInfo?.version
          }),
      onSendProgress: (int count, int total) {},
    );
    print("---->" + result.toString());
    var response = await processResponse(result,'upload/file');
    print("----->" + response.toString());
    return response;
  }

  String _readAndroidBuildData(AndroidDeviceInfo build) {
    return "{" +
        "\"version.securityPatch\": \"${build.version.securityPatch},\"" +
        "\"version.sdkInt\": \"${build.version.sdkInt},\"" +
        "\"version.release\": \"${build.version.release},\"" +
        "\"version.previewSdkInt\": \"${build.version.previewSdkInt},\"" +
        "\"version.incremental\": \"${build.version.incremental},\"" +
        "\"version.codename\": \"${build.version.codename},\"" +
        "\"version.baseOS\": \"${build.version.baseOS},\"" +
        "\"board\": \"${build.board},\"" +
        "\"bootloader\": \"${build.bootloader},\"" +
        "\"brand\": \"${build.brand},\"" +
        "\"device\": \"${build.device},\"" +
        "\"display\": \"${build.display},\"" +
        "\"fingerprint\": \"${build.fingerprint},\"" +
        "\"hardware\": \"${build.hardware},\"" +
        "\"host\": \"${build.host},\"" +
        "\"id\": \"${build.id},\"" +
        "\"manufacturer\": \"${build.manufacturer},\"" +
        "\"model\": \"${build.model},\"" +
        "\"product\": \"${build.product},\"" +
        "\"supported32BitAbis\": \"${build.supported32BitAbis},\"" +
        "\"supported64BitAbis\": \"${build.supported64BitAbis},\"" +
        "\"supportedAbis\": \"${build.supportedAbis},\"" +
        "\"tags\": \"${build.tags},\"" +
        "\"type\": \"${build.type},\"" +
        "\"isPhysicalDevice\": \"${build.isPhysicalDevice},\"" +
        "\"androidId\": \"${build.id},\"" +
        "\"systemFeatures\": \"${build.systemFeatures},\"" +
        "}";
  }

  String _readIosDeviceInfo(IosDeviceInfo data) {
    return "{" +
        "\"name\": \"${data.name},\"" +
        "\"systemName\": \"${data.systemName},\"" +
        "\"systemVersion\": \"${data.systemVersion},\"" +
        "\"model\": \"${data.model},\"" +
        "\"localizedModel\": \"${data.localizedModel},\"" +
        "\"identifierForVendor\": \"${data.identifierForVendor},\"" +
        "\"isPhysicalDevice\": \"${data.isPhysicalDevice},\"" +
        "\"utsname.sysname:\": \"${data.utsname.sysname},\"" +
        "\"utsname.nodename:\": \"${data.utsname.nodename},\"" +
        "\"utsname.release:\": \"${data.utsname.release},\"" +
        "\"utsname.version:\": \"${data.utsname.version},\"" +
        "\"utsname.machine:\": \"${data.utsname.machine},\"" +
        "}";
  }

  String _generateMD5(String data) {
    var content = new Utf8Encoder().convert(data);
    var digest = md5.convert(content);
    // 这里其实就是 digest.toString()
    return hex.encode(digest.bytes);
  }
}

typedef DownloadProgressCallBack = Function(int count, int total);