import 'package:json_annotation/json_annotation.dart';

AppUser _$UserFromJson(Map<String, dynamic> json) {
  return AppUser()
  ..uid = json['uid'] as String
  ..country = json['country'] as String
  ..isBindGoogle = json['isBindGoogle'] as num
  ..identification = json['identification'] as String
  ..avatarUrl = json['avatarUrl'] as String
  ..isBind = json['isBind'] as num
  ..nickname = json['nickname'] as String
  ..phonenumber = json['phonenumber'] as String
  ..userId = json['userId'] as num
  ..userAuthStatus = json['userAuthStatus'] as num
  ..isSetTradePwd = json['isSetTradePwd'] as num
  ..email = json['email'] as String
  ..invitationUrl = json['invitationUrl'] as String
  ..invitationCode = json['invitationCode'] as String;
}

Map<String, dynamic> _$UserToJson(AppUser instance) => <String, dynamic>{
  'uid': instance.uid,
  'country': instance.country,
  'isBindGoogle': instance.isBindGoogle,
  'identification': instance.identification,
  'avatarUrl': instance.avatarUrl,
  'isBind': instance.isBind,
  'nickname': instance.nickname,
  'phonenumber': instance.phonenumber,
  'userId': instance.userId,
  'userAuthStatus': instance.userAuthStatus,
  'isSetTradePwd': instance.isSetTradePwd,
  'email': instance.email,
  'invitationCode': instance.invitationCode,
  'invitationUrl': instance.invitationUrl,
};

@JsonSerializable()
class AppUser {

  AppUser();

  String? uid;
  String? country;
  num? isBindGoogle;
  String? identification;
  String? avatarUrl;
  num? isBind;
  String? nickname;
  String? phonenumber;
  num? userId;
  num? userAuthStatus;
  num? isSetTradePwd;
  String? email;
  String? invitationCode;
  String? invitationUrl;

  factory AppUser.fromJson(Map<String,dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  /*
    "uid": "52460983",//用户UID
    "country": "86",//手机区域号
    "isBindGoogle": 1,//是否绑定Google验证器0否1是
    "identification": "1247e3918e2c4c628f2d2a5410408cdd",//用户唯一身份标识
    "avatarUrl": "/app/profile/upload/2023/04/27/微信图片_20230321100121_20230427154339A001.jpg",//头像
    "isBind": 0,//是否绑定上级0否1是
    "nickname": "Hello Wordl",//昵称
    "phonenumber": "13504022139",//手机号码
    "userId": 1,//用户ID
    "userAuthStatus": 3,//当前实名认证进度0未开始1已提交实名信息2已上传相关证件3已完成人脸识别
    "isSetTradePwd": 1,//是否设置支付密码0否1是
    "email": "493699769@qq.com",//邮箱
    "invitationCode": "MDVUAXBG"//推荐码
   */

}