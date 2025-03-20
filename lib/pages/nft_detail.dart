import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';
import '../models/coin.dart';
import '../models/network.dart';
import '../models/transfer_record.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class NftDetailScreen extends StatefulWidget {


  NftDetailScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;


  @override
  State createState() => new _NftDetailScreenState();

}

class _NftDetailScreenState extends State<NftDetailScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  Coin? coin;
  TransferRecord? transferRecord;

  @override
  void initState() {
    coin = widget.arguments?["coin"];
    transferRecord = widget.arguments?["transferRecord"];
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
          title: LanguageLocalizations.of(context).transfer_account,
        ).init(context),
        backgroundColor: ColorStyle.white,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(height: 20,),

                Container(
                  width: double.infinity,
                  color: ColorStyle.white,
                  child: Column(
                    children: [
                      if(coin?.img != null && coin!.img!.isNotEmpty) ClipRRect(
                        child: CachedNetworkImage(
                          width: 50,
                          height: 50,
                          imageUrl: "${coin!.img}",
                          placeholder: (context, url) => Icon(Icons.image),
                          errorWidget: (context, url, error) => Icon(Icons.image),
                        ),
                      ),
                      if(coin == null || coin?.img == null || coin!.img!.isEmpty)  Container(
                          child: Text("${transferRecord?.coin?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 20,color: ColorStyle.white,fontWeight: FontWeight.bold),),
                          width: 50,
                          height: 50,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: coin != null && coin!.color != null ? Color(coin!.color!) : ColorStyle.themeColor,
                              borderRadius: BorderRadius.circular(30)
                          )
                      ),
                      Container(height: 10,),
                      Text("${transferRecord?.type == "in" ? "+" : "-"} ${transferRecord?.amount}",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 24),),
                      if(coin != null)Text("~\$${(coin?.usdtPrice ?? 0.0) * transferRecord!.amount!}",style: TextStyle(color: ColorStyle.subTextColor,fontSize: 14,),),

                      Container(height: 20,),

                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: getStatusColor(transferRecord!.status!),
                              borderRadius:BorderRadius.circular(30),
                            ),
                            child: Icon(getIcon(transferRecord!.status!),color: ColorStyle.white,size: 16,),
                          ),
                          Container(width: 5,),
                          Text(getStatusText(transferRecord!.status!),style: (TextStyle(color:getStatusColor(transferRecord!.status!),fontWeight: FontWeight.bold)),),


                        ],
                      ),
                      Container(height: 20,),

                      Container(height: 1,color: ColorStyle.lineColor,),

                      Container(height: 5,),

                      Container(
                        padding: EdgeInsets.all(15),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(LanguageLocalizations.of(context).time,style: TextStyle(color: ColorStyle.subTextColor),)),
                                Text(timestampToYMDHMS(DateTime.parse(transferRecord!.time!).millisecondsSinceEpoch)),
                              ],
                            ),
                            Container(height: 10,),
                            Row(
                              children: [
                                Expanded(child: Text(LanguageLocalizations.of(context).transfer_in_address,style: TextStyle(color: ColorStyle.subTextColor),)),
                                Text("${TextUtils.simplifyAddress(transferRecord?.type == "in" ? transferRecord!.fromAddress : transferRecord!.toAddress)}"),
                                Container(width: 10,),
                                GestureDetector(
                                  child: Image.asset("images/icon_copy.png"),
                                  onTap: (){
                                    Clipboard.setData(ClipboardData(text:transferRecord?.type == "in" ? transferRecord!.fromAddress! : transferRecord!.toAddress!));
                                    showSuccess(context, LanguageLocalizations.of(context).copy_success);
                                  },
                                )
                              ],
                            ),
                            Container(height: 10,),
                            Row(
                              children: [
                                Expanded(child: Text(LanguageLocalizations.of(context).transfer_out_address,style: TextStyle(color: ColorStyle.subTextColor),)),
                                Text("${TextUtils.simplifyAddress(transferRecord?.type == "in" ? transferRecord!.toAddress : transferRecord!.fromAddress)}"),
                                Container(width: 10,),
                                GestureDetector(
                                  child: Image.asset("images/icon_copy.png"),
                                  onTap: (){
                                    Clipboard.setData(ClipboardData(text:transferRecord?.type == "in" ? transferRecord!.toAddress! : transferRecord!.fromAddress!));
                                    showSuccess(context, LanguageLocalizations.of(context).copy_success);
                                  },
                                )
                              ],
                            ),
                            Container(height: 10,),
                            Row(
                              children: [
                                Expanded(child: Text(LanguageLocalizations.of(context).transaction_id,style: TextStyle(color: ColorStyle.subTextColor),)),
                                Text("${transferRecord?.hash?.substring(0,10)}...${transferRecord?.hash?.substring(transferRecord!.hash!.length - 10,transferRecord!.hash?.length)}"),
                                Container(width: 10,),
                                GestureDetector(
                                  child: Image.asset("images/icon_copy.png"),
                                  onTap: (){
                                    Clipboard.setData(ClipboardData(text:transferRecord!.fromAddress!));
                                    showSuccess(context, LanguageLocalizations.of(context).copy_success);
                                  },
                                )
                              ],
                            ),
                            Container(height: 10,),

                            Row(
                              children: [
                                Expanded(child: Text(LanguageLocalizations.of(context).network,style: TextStyle(color: ColorStyle.subTextColor),)),
                                Text("${transferRecord?.chainName}"),
                                Container(width: 10,),
                                GestureDetector(
                                  child: CachedNetworkImage(
                                    width: 30,
                                    height: 30,
                                    imageUrl: "${transferRecord?.chainImg}",
                                    placeholder: (context, url) => Icon(Icons.image),
                                    errorWidget: (context, url, error) => Icon(Icons.image),
                                  ),
                                  onTap: (){
                                    Clipboard.setData(ClipboardData(text:transferRecord!.fromAddress!));
                                    showSuccess(context, LanguageLocalizations.of(context).copy_success);
                                  },
                                )
                              ],
                            ),



                          ],
                        ),
                      ),


                      Container(height: 5,),
                      Container(height: 1,color: ColorStyle.lineColor,),
                      Container(height: 5,),
                      TabItem(title: LanguageLocalizations.of(context).blockchain_browser, onTap: (){
                        if(!TextUtils.isEmpty(transferRecord?.explorerUrl)){
                          Navigator.of(context).pushNamed("webview", arguments: {
                            'title': "",
                            'url': transferRecord?.explorerUrl
                          });
                        }
                      }),
                    ],
                  ),
                ),

              ],
            ),
          ),
        )
    );

  }

  Color getStatusColor(int status){
    var colors = [ColorStyle.hintTextColor,ColorStyle.green,ColorStyle.red,ColorStyle.red];
    return colors[status];
  }

  IconData getIcon(int status){
    var colors = [Icons.cached,Icons.done,Icons.clear,Icons.clear,];
    return colors[status];
  }

  String getStatusText(int status){
    var texts = [
      LanguageLocalizations.of(context).in_transaction,
      LanguageLocalizations.of(context).finish,
      LanguageLocalizations.of(context).failed,
    ];
    return texts[status];
  }

}
