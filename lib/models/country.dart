import 'package:json_annotation/json_annotation.dart';

CountryList _$ListFromJson(Map<String, dynamic> json) {
  return CountryList((json['list'] as List)
      .map(
          (e) => e == null ? null : Country.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(CountryList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class CountryList extends Object {
  @JsonKey(name: 'list')
  List<Country?>? list;

  CountryList(this.list,);

  factory CountryList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Country _$FromJson(Map<String, dynamic> json) {
  return Country()
    ..country = json["country"] as String
    ..code = json["code"] as String;
}

Map<String, dynamic> _$ToJson(Country instance) => <String, dynamic>{
  'code': instance.code,
  'country': instance.country
};

@JsonSerializable()
class Country extends Object {
  Country();

  String? country;

  String? code;

  factory Country.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);
}