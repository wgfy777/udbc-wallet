import 'package:json_annotation/json_annotation.dart';

NoticeList _$ListFromJson(Map<String, dynamic> json) {
  return NoticeList((json['list'] as List)
      .map((e) => e == null ? null : Notice.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(NoticeList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class NoticeList extends Object {
  @JsonKey(name: 'list')
  List<Notice?>? list;

  NoticeList(this.list,);

  factory NoticeList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Notice _$FromJson(Map<String, dynamic> json) {
  return Notice()
    ..id = json["noticeId"] as num
    ..title = json["title"] as String
    ..content = json["content"] as String
    ..time = json["createTime"] as num;
}

Map<String, dynamic> _$ToJson(Notice instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'content': instance.content,
  'time': instance.time
};

@JsonSerializable()
class Notice extends Object {
  Notice();

  num? id;

  String? title;

  String? content;

  num? time;

  factory Notice.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);
}