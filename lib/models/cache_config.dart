import 'package:json_annotation/json_annotation.dart';

CacheConfig _$CacheConfigFromJson(Map<String, dynamic> json) {
  return CacheConfig()
    ..enable = json['enable'] == null ? true : json['enable'] as bool?
    ..maxAge = json['maxAge'] as num?
    ..maxCount = json['maxCount'] as num?;
}

Map<String, dynamic> _$CacheConfigToJson(CacheConfig instance) =>
  <String, dynamic>{
    'enable': instance.enable,
    'maxAge': instance.maxAge,
    'maxCount': instance.maxCount
  };

@JsonSerializable()
class CacheConfig {
  CacheConfig();

  bool? enable;
  num? maxAge;
  num? maxCount;

  factory CacheConfig.fromJson(Map<String,dynamic> json) => _$CacheConfigFromJson(json);
  Map<String, dynamic> toJson() => _$CacheConfigToJson(this);
}