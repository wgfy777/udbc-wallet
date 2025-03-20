import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class SystemNewsDetailScreen extends StatefulWidget {

  SystemNewsDetailScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SystemNewsDetailScreenState();

}

class _SystemNewsDetailScreenState extends State<SystemNewsDetailScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  dynamic _newsDetail;


  @override
  void initState() {
    Future.delayed(Duration(milliseconds: 100),(){
      getNoticeDetail();
    });
    super.initState();
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).news,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_newsDetail?["title"] ?? "",style: Constant.titleText,),
                  Container(height: 5,),
                  if(_newsDetail != null) Text(timestampToYMDHMS(_newsDetail?["createTime"] ?? 0),style: Constant.subText,),
                  Container(height: 15,),
                  if(!TextUtils.isEmpty(_newsDetail?["imgUrl"])) ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: GestureDetector(
                      onTap: (){
                        Navigator.of(context).pushNamed("photo_view",arguments: {"url":[_newsDetail?["imgUrl"]]});
                      },
                      child: CachedNetworkImage(
                        fit: BoxFit.cover,
                        width: double.infinity,
                        imageUrl: _newsDetail?["imgUrl"],
                        placeholder: (context, url) => Container(color: ColorStyle.themeDarkColor,),
                        errorWidget: (context, url, error) => Container(color: ColorStyle.themeDarkColor,),
                      ),
                    ),
                  ),
                  Container(height: 15,),
                  SelectableText(_newsDetail?["content"] ?? ""),
                ],
              ),
            ),
          ),
        )
    );

  }


  void getNoticeDetail() async {
    try{
      showLoading(context);
      var result = await Api().getNewsDetail(Global.profile.currentAccount!.getAddress(),widget.arguments?["id"]);
      setState(() {
        _newsDetail = result;
      });
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }


}
