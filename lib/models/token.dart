import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

TokenList _$ListFromJson(Map<String, dynamic> json) {
  return TokenList((json['list'] as List)
      .map((e) => e == null ? null : Token.fromJson(e as Map<String, dynamic>))
      .toList());
}
TokenList _$ListFromJsonList(List<dynamic> json) {
  return TokenList((json)
      .map((e) => e == null ? null : Token.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(TokenList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class TokenList extends Object {
  @JsonKey(name: 'list')
  List<Token?>? list;

  TokenList(this.list,);

  factory TokenList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  factory TokenList.fromJsonList(List<dynamic> srcJson) => _$ListFromJsonList(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Token _$FromJson(Map<String, dynamic> json) {
  return Token()
    ..icon = json["icon"] as String?
    ..symbol = json["symbol"] as String?
    ..address = json["address"] as String?
    ..decimal = json["decimal"] as int?
    ..usable = json["usable"] as bool?
    ..color = json["color"] as int?
    ..networkColor = json["networkColor"] as int?
    ..symbol = json["symbol"] as String?;
}

Map<String, dynamic> _$ToJson(Token instance) => <String, dynamic>{
  'symbol': instance.symbol,
  'address': instance.address,
  'icon': instance.icon,
  'decimal': instance.decimal,
  'usable': instance.usable,
  'color': instance.color,
  'networkColor': instance.networkColor,
};

@JsonSerializable()
class Token extends Object {

  Token({this.symbol,this.address,this.icon,this.decimal});

  String? symbol;
  String? address;
  String? icon;
  int? decimal;
  bool? usable;
  int? color;
  int? networkColor;

  factory Token.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);
}