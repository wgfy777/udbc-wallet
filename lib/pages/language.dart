import 'dart:async';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/appbar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter/widgets.dart';

import '../common/style/common_style.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/select_tab_item.dart';
import '../widgets/tab_item.dart';


class LanguageScreen extends StatefulWidget {
  @override
  State createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State with RouteAware, WidgetsBindingObserver  {

  String? currentLocal;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocaleModel>(
        builder: (BuildContext? context, LocaleModel? locale, Widget? child) {
      currentLocal = locale?.locale;
      return new Scaffold(
        appBar: Appbar().init(context!),
        backgroundColor: ColorStyle.white,
        body: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                child: Text(LanguageLocalizations.of(context)!.change_language,style: Constant.titleText,),
                margin: EdgeInsets.only(top: Constant.titleMarginTop,left: Constant.pagePadding),
              ),
              Container(
                color: ColorStyle.black.withAlpha(10),
                margin: EdgeInsets.only(top: 40),
                child: Column(
                  children: [

                    Container(
                      child: itemView( "简体中文","zh-CN"),
                      margin: EdgeInsets.only(top: 0,bottom: 1),
                    ),

                    Container(
                      child: itemView( "繁体中文","zh-HK"),
                      margin: EdgeInsets.only(top: 0,bottom: 1),
                    ),

                    Container(
                      child: itemView( "English","en-US"),
                      margin: EdgeInsets.only(top: 0,bottom: 1),
                    ),

                    Container(
                      child: itemView( "Español","es-ES"),
                      margin: EdgeInsets.only(top: 0,bottom: 1),
                    ),

                    Container(
                      child: itemView( "Français","fr-FR"),
                      margin: EdgeInsets.only(top: 0,bottom: 1),
                    ),

                    Container(
                      child: itemView( "Bahasa Melayu","ms-MY"),
                      margin: EdgeInsets.only(top: 0,bottom: 1),
                    ),

                    Container(
                      child: itemView( "Nederlands","nl-NL"),
                      margin: EdgeInsets.only(top: 0,bottom: 1),
                    ),

                    Container(
                      child: itemView( "Português","pt-PT"),
                      margin: EdgeInsets.only(top: 0,bottom: 1),
                    ),

                    Container(
                      child: itemView( "ภาษาไทย","th-TH"),
                      margin: EdgeInsets.only(top: 0,bottom: 1),
                    ),

                  ],
                ),
              )
            ],
          ),

        ),
      );
    });
  }


  Widget itemView(String title,String value){
    return GestureDetector(
      child: Container(
        height: 48,
        color: ColorStyle.white,
        padding: EdgeInsets.only(left: Constant.pagePadding,right: Constant.pagePadding),
        child: Row(
          children: [
            CachedNetworkImage(
              width: 40,
              height: 30,
              fit: BoxFit.fitHeight,
              imageUrl: "https://flagpedia.net/data/flags/normal/${value.split("-")[1].toLowerCase()}.png",
              // placeholder: (context, url) => Image.asset("images/default_head.png"),
              errorWidget: (context, url, error) => Icon(Icons.error),
            ),
            Container(width: 10,),
            Text(title),
            Expanded(
                child: Container(),
            ),
            if(currentLocal == value) Icon(Icons.done,size: 20,color: ColorStyle.black.withAlpha(150),)
          ],
        ),
      ),
      onTap: (){
        setState(() {
          currentLocal = value;
        });
        Provider.of<LocaleModel>(context,
            listen: false)
            .locale = currentLocal;
      },
    );
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    routeObserver.unsubscribe(this);
    super.dispose();
  }


}
