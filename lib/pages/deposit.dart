import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';


import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';

import '../app.dart';
import '../common/func.dart';
import '../common/global.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../i10n/localization_intl.dart';
import '../widgets/appbar.dart';


class DepositScreen extends StatefulWidget {

  DepositScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _DepositScreenState();

}

class _DepositScreenState extends State<DepositScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  var coinEl;
  var networkEl;

  @override
  void initState() {
    super.initState();
    coinEl = widget.arguments!["coinEl"];
    networkEl = coinEl["chains"][0];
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
          titleWidget: Container(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CachedNetworkImage(
                  width: 24,
                  height: 24,
                  imageUrl: coinEl["logo"].toString(),
                  placeholder: (context, url) => Image.asset("images/none.png"),
                  errorWidget: (context, url, error) => Image.asset("images/none.png"),
                ),
                SizedBox(width: 5,),
                Text(widget.arguments!["coinEl"]["symbol"],style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16),)
              ],
            ),
          ),
          showLeading: true,
          actions: [
            TextButton(onPressed: (){
              Navigator.of(context).pushNamed("deposit_record",arguments: {"coinEl":coinEl});
            }, child: Image.asset("images/record.png",width: 24,height: 24,))
          ]
        ).init(context),
        backgroundColor: ColorStyle.cardBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SafeArea(child: SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.only(left: 15,right: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 16,),
                    Align(
                      child: Text("网络",style: TextStyle(color: ColorStyle.titleColor),),
                    ),
                    SizedBox(height: 6,),
                    Align(
                      child: GestureDetector(
                        child: Container(
                          color: Colors.transparent,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("${networkEl["symbolType"]} (${networkEl["chainName"]})"),
                              SizedBox(width: 4,),
                              Image.asset("images/arrow-down.png",width: 16,height: 16,)
                            ],
                          ),
                        ),
                        onTap: () async {
                          var result = await Navigator.of(context).pushNamed("deposit_select_network",arguments: {"networks":coinEl["chains"]});
                          if(result != null){
                            print(result.toString());
                            setState(() {
                              networkEl = result;
                            });
                          }
                        },
                      )
                    ),
                    SizedBox(height: 30,),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.5,
                      height: MediaQuery.of(context).size.width * 0.5,
                      padding: EdgeInsets.all(0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(width: 2,color: Color(0x0A000000))
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Image.asset("images/img_qrcode_frame.png"),
                          Align(
                            alignment: Alignment.center,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: QrImageView(
                                errorCorrectionLevel: QrErrorCorrectLevel.H,
                                data: networkEl["chargeAddress"],
                                version: QrVersions.auto,
                                size: MediaQuery.of(context).size.width * 0.5,
                                backgroundColor: ColorStyle.white,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(100)
                              ),
                              child: CachedNetworkImage(
                                width: 24,
                                height: 24,
                                imageUrl: coinEl["logo"].toString(),
                                placeholder: (context, url) => Image.asset("images/none.png"),
                                errorWidget: (context, url, error) => Image.asset("images/none.png"),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24,),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ColorStyle.cardBackground,
                          borderRadius: BorderRadius.circular(8)
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("地址",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                              Text(networkEl["chargeAddress"],style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold),softWrap: true,)
                            ],
                          ),),
                          SizedBox(width: 50,),
                          SubButton(null,
                              height: 20,
                              borderRadius: BorderRadius.circular(50),
                              padding: EdgeInsets.fromLTRB(6, 0, 6, 0),
                              borderColor: ColorStyle.themeColor,
                              backColor: ColorStyle.themeColor,
                              child: Row(
                                children: [
                                  Text("复制",style: TextStyle(color: Colors.white,fontSize: 12),),
                                ],
                              ),
                              onTap: (){
                                Clipboard.setData(ClipboardData(text:networkEl["chargeAddress"]));
                                showSuccessTop(context, LanguageLocalizations.of(context).copy_success,networkEl["chargeAddress"]);
                              }
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24,),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("最小充币额",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                        Text("${networkEl["chargeAmountMin"]} ${networkEl["symbolType"]}",style: TextStyle(fontSize: 12,color: ColorStyle.themeColor))
                      ],
                    )

                  ],
                ),
              )
          ),)
        )
    );

  }



}
