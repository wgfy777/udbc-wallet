import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';


import 'package:cached_network_image/cached_network_image.dart';
import 'package:ezwalletflutter/common/func.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../app.dart';
import '../common/api.dart';
import '../common/global.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../i10n/localization_intl.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class DepositSelectNetworkScreen extends StatefulWidget {
  DepositSelectNetworkScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _DepositSelectNetworkScreenState();

}

class _DepositSelectNetworkScreenState extends State<DepositSelectNetworkScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List networks = [];
  bool coinsLoading = false;

  @override
  void initState() {
    super.initState();
    networks.addAll(widget.arguments!["networks"]);
    print(networks.toList());
    WidgetsBinding.instance.addPostFrameCallback((_) {

    });
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
//    FocusScope.of(context).requestFocus(FocusNode());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {

  }

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: "选择网络",
          showLeading: true,
        ).init(context),
        backgroundColor: ColorStyle.white,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SafeArea(child: SingleChildScrollView(
              child: Container(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 2,),
                    Column(
                      children: networks.map((el){
                        return InkWell(
                          child: Container(
                            padding: EdgeInsets.only(left: 15,right: 15),
                            height: 60,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CachedNetworkImage(
                                  width: 24,
                                  height: 24,
                                  imageUrl: el["chainLogo"].toString(),
                                  placeholder: (context, url) => Image.asset("images/none.png"),
                                  errorWidget: (context, url, error) => Image.asset("images/none.png"),
                                ),
                                SizedBox(width: 8,),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(el["symbolType"],style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold),),
                                    Text("最小充币额：${el["chargeAmountMin"].toString()} ${el["symbolType"]}",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                    Text("预计约 ${el["chainMinutes"].toString()} 分钟内到账",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),)
                                  ],
                                )
                              ],
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).pop(el);
                          },
                        );
                      }).toList()
                    ),
                    if(coinsLoading) Align(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 1,
                          valueColor: AlwaysStoppedAnimation<Color>(ColorStyle.themeColor),
                        ),
                      ),
                    ),
                  ],
                ),
              )
          ),)
        )
    );

  }



}
