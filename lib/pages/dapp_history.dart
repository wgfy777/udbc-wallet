import 'dart:async';
import 'dart:convert';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/appbar.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter/widgets.dart';
import 'package:sprintf/sprintf.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../common/api.dart';
import '../common/dapp_service.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/widget.dart';
import '../models/dapp.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/smart_button.dart';
import '../widgets/smart_text_field.dart';


class DAppHistoryScreen extends StatefulWidget {

  DAppHistoryScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;
  @override
  State createState() => _DAppHistoryScreenState();

}

class _DAppHistoryScreenState extends State<DAppHistoryScreen> with RouteAware, WidgetsBindingObserver,AutomaticKeepAliveClientMixin,TickerProviderStateMixin   {

  FocusNode _blankNode = FocusNode();
  List<DApp?>? _DApps = Global.profile.latestDApps;

  TextEditingController _searchTextEditingController = TextEditingController();
  String? searchText;

  @override
  void initState() {
    super.initState();
    if(_DApps != null && _DApps!.length > 0){
      _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
    }
    WidgetsBinding.instance.addObserver(this);
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<UserModel>(
        builder: (BuildContext? context, UserModel? user, Widget? child) {
          return Scaffold(
            backgroundColor: ColorStyle.pageBackgroundColor,
            body: GestureDetector(
              onTap: (){
                FocusScope.of(context!).requestFocus(_blankNode);
              },
              child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: ColorStyle.pageBackgroundColor,
                  child: Column(
                    children: [

                      Container(height: 46,),

                      Container(
                        margin: EdgeInsets.only(left: 0),
                        child: Row(
                          children: [
                            GestureDetector(
                              child: Container(
                                color: Colors.transparent,
                                height: 50,
                                padding: EdgeInsets.only(left: 15,right: 15),
                                child: Image.asset("images/arrow-left.png",width: 30,height: 30,),
                              ),
                              onTap: (){
                                Navigator.of(context!).pop();
                              },
                            ),
                            Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                      border: Border.all(color: Color(0x26000000),width: 0.75),
                                      // color: ColorHolder.text.withAlpha(25),
                                      borderRadius: BorderRadius.circular(50)
                                  ),
                                  padding: EdgeInsets.only(left: 15),
                                  height: 50,
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: SmartTextField(
                                            hintText: LanguageLocalizations.of(context).search_dapp_or_url,
                                            hideLine: true,
                                            controller: _searchTextEditingController,
                                            textInputType: TextInputType.text,
                                            textInputAction: TextInputAction.go,
                                            onSubmitted: (value) async {
                                              if(value != null && value.isNotEmpty){
                                                if(searchText?.startsWith("http") != true){
                                                  searchText = "https://${searchText}";
                                                }
                                                await Navigator.of(context!).pushNamed("dapp_browser",arguments: {"url":searchText});
                                                _DApps = Global.profile.latestDApps;
                                                if(_DApps != null && _DApps!.length > 0){
                                                  _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                                }
                                                setState(() {});
                                              }
                                            },
                                            onChanged: (value){
                                              searchText = value;
                                            },
                                          ),
                                      ),

                                      Container(width: 5,),
                                      GestureDetector(
                                        child: Container(
                                          padding: EdgeInsets.all(10),
                                          color: Colors.transparent,
                                          // child: Image.asset("images/icon_copy.png",color: ColorHolder.text,),
                                          child: Text(LanguageLocalizations.of(context).paste,style: TextStyle(color: ColorHolder.text),)
                                        ),
                                        onTap: () async {
                                          ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
                                          if(data != null && data.text != null){
                                            searchText = data.text.toString();
                                            _searchTextEditingController.text = searchText!;
                                          }
                                        },
                                      ),
                                      Container(width: 5,),
                                      // SmartButton(
                                      //   text: LanguageLocalizations.of(context).paste,
                                      //   backgroundColor:  ColorHolder.text.withAlpha(50),
                                      //   textColor: ColorHolder.text.withAlpha(150),
                                      //   radius: 50,
                                      //   margin: EdgeInsets.all(2),
                                      //   onPressed: () async {
                                      //     ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
                                      //     if(data != null && data.text != null){
                                      //       searchText = data.text.toString();
                                      //       _searchTextEditingController.text = searchText!;
                                      //     }
                                      //   },
                                      // )
                                    ],
                                  ),
                                )
                            ),
                            // SmartButton(
                            //   text: LanguageLocalizations.of(context).cancel,
                            //   onPressed: (){
                            //     Navigator.of(context!).pop();
                            //   },
                            // )
                            GestureDetector(
                              child: Container(
                                color: Colors.transparent,
                                height: 50,
                                // padding: EdgeInsets.only(left: 15,right: 15),
                                child: Image.asset("images/icon_scan.png",color: ColorStyle.black,),
                              ),
                              onTap: () async {
                                var result = await Navigator.of(context!).pushNamed("scan");
                                if(result != null){
                                  setState(() async {

                                    await Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":result});
                                    _DApps = Global.profile.latestDApps;
                                    if(_DApps != null && _DApps!.length > 0){
                                      _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                    }
                                    setState(() {});
                                    // searchText = result.toString();
                                    // _searchTextEditingController.text = searchText!;
                                  });
                                }
                              },
                            )
                          ],
                        ),
                      ),

                      Container(height: 10,),
                      // Container(height: 10,color: ColorStyle.lineColor,),
                      Container(height: 10,),
                      
                      Container(
                        padding: EdgeInsets.only(left: 15,right: 15),
                        child: Row(
                          children: [
                            Expanded(child: Text(LanguageLocalizations.of(context).latest_visited),),
                            GestureDetector(
                              child: Image.asset("images/icon_clear.png"),
                              onTap: (){
                                Global.profile.latestDApps = [];
                                Global.saveProfile();
                                _DApps = [];
                                setState(() {});
                              },
                            )
                          ],
                        ),
                      ),

                      Container(height: 10,),

                      Expanded(
                          child: _DApps != null && _DApps!.length > 0  ?
                          ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: _DApps!.length,
                              itemBuilder: (context,index){
                                DApp? dapp = _DApps![index];
                                return SmartButton(
                                  height: 60,
                                  child: Container(
                                    padding: EdgeInsets.only(top: 8,bottom: 8,left: 15,right: 0),
                                    child: Row(
                                      children: [
                                        CachedNetworkImage(
                                            width: 30,
                                            height: 30,
                                            imageUrl: dapp?.image ?? "",
                                          placeholder: (context, url) => Image.asset("images/icon_dapp_default.png"),
                                          errorWidget: (context, url, error) => Image.asset("images/icon_dapp_default.png"),
                                        ),
                                        // Image.network(dapp?.image ?? "",width: 30,height: 30,),


                                        Container(width: 10,),

                                        Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(dapp?.name ?? "",style: TextStyle(fontWeight: FontWeight.normal,fontSize: 16),maxLines: 1,overflow: TextOverflow.ellipsis,),
                                                Text(dapp?.url ?? "",style: Constant.subText,maxLines: 1,overflow: TextOverflow.ellipsis,),

                                              ],
                                            )
                                        ),

                                        SmartButton(
                                          padding: EdgeInsets.only(left: 15),
                                          child: Icon(Icons.close_rounded,color: Color(0x50171717),),
                                          onPressed: (){
                                            for (int i = 0; i < _DApps!.length; i++) {
                                              if(_DApps![i]!.url == dapp?.url){
                                                setState(() {
                                                  _DApps!.removeAt(i);
                                                });
                                                return;
                                              }
                                            }
                                          },
                                        )

                                      ],
                                    ),
                                  ),
                                  onPressed: () async {
                                    await Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":dapp?.url,"title":dapp?.name,"dapp":dapp});
                                    _DApps = Global.profile.latestDApps;
                                    if(_DApps != null && _DApps!.length > 0){
                                      _DApps?.sort((a, b) => b!.visitedTime!.compareTo(a!.visitedTime!));
                                    }
                                    setState(() {});
                                  },
                                );
                              }) : EmptyDataView(context!)
                      )

                    ],
                  )
              ),
            ),
          );
        }
    );

  }


  void toBrowser(DApp? dapp) async {
    await Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":dapp?.url,"title":dapp?.name,"dapp":dapp});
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

  @override
  bool get wantKeepAlive => true;


}
