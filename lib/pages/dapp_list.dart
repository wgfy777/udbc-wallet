import 'dart:async';
import 'dart:convert';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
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


class DAppListScreen extends StatefulWidget {

  DAppListScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;
  @override
  State createState() => _DAppListScreenState();

}

class _DAppListScreenState extends State<DAppListScreen> with RouteAware, WidgetsBindingObserver,AutomaticKeepAliveClientMixin,TickerProviderStateMixin   {

  FocusNode _blankNode = FocusNode();
  List<DApp?>? _DApps;

  @override
  void initState() {
    super.initState();
    _DApps = widget.arguments?["list"];
    WidgetsBinding.instance.addObserver(this);
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<UserModel>(
        builder: (BuildContext? context, UserModel? user, Widget? child) {
          return Scaffold(
            appBar: Appbar(title: LanguageLocalizations.of(context).my_dapps).init(context!),
            backgroundColor: ColorStyle.white,
            body: GestureDetector(
              onTap: (){
                FocusScope.of(context!).requestFocus(_blankNode);
              },
              child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  child: Column(
                    children: [
                      Expanded(
                        child: _DApps != null && _DApps!.length > 0 ? ListView.builder(
                            itemCount: _DApps!.length,
                            padding: EdgeInsets.zero,
                            itemBuilder: (context,index){
                              var item = _DApps![index];
                              return SmartButton(
                                child: Container(
                                  height: 70,
                                  width: double.infinity,
                                  padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                                  decoration: BoxDecoration(
                                      border: Border(bottom: BorderSide(color: ColorStyle.lineColor,width: 1))
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      ClipRRect(
                                        child: CachedNetworkImage(
                                          fit: BoxFit.cover,
                                          width: 40,
                                          height: 40,
                                          imageUrl: item?.image ?? "",
                                          placeholder: (context, url) => Container(color: ColorStyle.gray,),
                                          errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                      ),

                                      Container(width: 10,),

                                      Expanded(
                                          child: Column(
                                            children: [
                                              Text(item?.name ?? "",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16),),
                                              Text(item?.remark ?? item?.url ?? "",style: Constant.subText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                                            ],
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                          )
                                      ),

                                      Container(width: 15,),

                                      // if(item.chainImages != null) Stack(
                                      //   children: (item.chainImages as List).map((e) {
                                      //     return Align(
                                      //       alignment: Alignment.centerRight,
                                      //       child: Container(
                                      //         margin: EdgeInsets.only(left: (item.chainImages as List).indexOf(e) * 15),
                                      //         child: CachedNetworkImage(
                                      //             width: 26,
                                      //             height: 26,
                                      //             imageUrl: e
                                      //         ),
                                      //       ),
                                      //     );
                                      //   }).toList(),
                                      // )


                                    ],
                                  ),
                                ),
                                onPressed: () async {
                                  toBrowser(item);
                                },
                              );
                            }
                        ) : EmptyDataView(context!),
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
    setState(() {
      _DApps = Global.profile.collectDApps;
    });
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
