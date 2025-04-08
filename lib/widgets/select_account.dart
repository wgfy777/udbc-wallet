import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';

import '../common/engagelab_service.dart';
import '../common/func.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../models/network.dart';


class SelectAccountView extends StatefulWidget {

  final ValueChanged<Account?>? onSelect;

  SelectAccountView({
    Key? key,
    this.onSelect,
  }) : super(key: key);

  @override
  State createState() => _SelectAccountViewState();

}

class _SelectAccountViewState extends State<SelectAccountView> {

  List<Account> accounts = [];
  Map<String,List<Account>> accountMap = {};



  @override
  void initState() {
    super.initState();
    getAccountList();
  }

  @override
  void dispose() {
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorStyle.white,
      height: MediaQuery.of(context).size.height,
      child: Column(
        children: [

          Container(
            padding: EdgeInsets.all(15),
            margin: EdgeInsets.only(top: 35),
            child: Stack(
              children: [

                Align(
                  child: Text(LanguageLocalizations.of(context).select_account,),
                  alignment: Alignment.center,
                ),

                Align(
                  child: GestureDetector(
                    child: Icon(Icons.clear,color: ColorHolder.icon,),
                    onTap: (){
                      Navigator.of(context).pop();
                    },
                  ),
                  alignment: Alignment.centerLeft,
                ),

              ],
            ),
          ),

          // Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),

          Expanded(
              child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: accountMap.length,
                  physics: AlwaysScrollableScrollPhysics(),
                  itemBuilder: (context,index){
                    List<String> keys = accountMap.keys.toList();
                    List<Account>? as = accountMap[keys[index]];
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if(index-1 == -1)Container(
                          margin: EdgeInsets.all(15),
                          alignment: Alignment.centerLeft,
                          child: Text(LanguageLocalizations.of(context).evm_network,style: Constant.boldText,),
                        ),
                        if(!TextUtils.isEmpty(keys[index]))Container(
                          margin: EdgeInsets.all(15),
                          alignment: Alignment.centerLeft,
                          child: Text(keys[index],style: Constant.boldText,),
                        ),
                        ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: as?.length,
                          physics: NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemBuilder: (context,index){
                            Account item = as![index];
                            return GestureDetector(
                              child: Container(
                                height: 80,
                                margin: EdgeInsets.only(top: 5,bottom: 5,left: 15,right: 15),
                                decoration: BoxDecoration(
                                  // gradient: LinearGradient(
                                  //   colors:  [ColorStyle.white, ColorStyle.white], // 渐变颜色
                                  //   begin: Alignment.centerLeft, // 渐变起始位置
                                  //   end: Alignment.centerRight, // 渐变结束位置
                                  // ),
                                  border: Border.all(color: Global.profile.currentAccount?.address == item.address ? ColorHolder.tbRed : ColorHolder.line,width: 1),
                                  borderRadius: BorderRadius.circular(10)
                                ),
                                child: Stack(
                                  children: [
                                    if(Global.profile.currentAccount?.address == item.address) Align(
                                      child: ClipRRect(
                                        child: Stack(
                                          children: [
                                            Align(
                                              child: Image.asset("icon_top_right_triangle.png".getAsset(),width: 24),
                                              alignment: Alignment.topRight,
                                            ),
                                            Align(
                                              child: Container(
                                                child: Icon(Icons.done,color: ColorHolder.textWhite,size: 12,),
                                                padding: EdgeInsets.only(right: 1,top: 1),
                                              ),
                                              alignment: Alignment.topRight,
                                            ),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.only(topRight: Radius.circular(8)),
                                      ),
                                      alignment: Alignment.topRight,
                                    ),
                                    Container(
                                      padding: EdgeInsets.only(left: 15,right: 15),
                                      child: Row(
                                        children: [
                                          AccountAvatar(item),
                                          Container(width: 20,),
                                          Expanded(
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text("${item.name}",style: TextStyle(color: ColorHolder.text,fontWeight: FontWeight.normal),maxLines: 1,overflow: TextOverflow.ellipsis,),
                                                  Row(
                                                    children: [
                                                      Text(TextUtils.simplifyAddress2(item.getAddress()),maxLines: 1,style: TextStyle(color: ColorHolder.subText,fontSize: 14,),),
                                                      Container(width: 5,),
                                                      GestureDetector(
                                                        child: Image.asset("images/icon_copy.png",color: ColorHolder.subText,),
                                                        onTap: (){
                                                          Clipboard.setData(ClipboardData(text:item.getAddress()!));
                                                          showSuccessTop(context, LanguageLocalizations.of(context).copy_success,item.getAddress());
                                                        },
                                                      )
                                                    ],
                                                  ),

                                                ],
                                              )
                                          ),
                                          Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text("${simplifyTokenAmount((item.getMainCoin()?.getCacheBalance(account: item)).toString()) +" "+ (item.getMainCoin()?.coin ?? "")}",maxLines: 1,style: TextStyle(color:ColorHolder.text,fontSize: 15,),),
                                              Text("\$${((num.parse(item.getMainCoin()?.getCacheBalance(account: item) ?? "0")) * (item.getMainCoin()?.usdtPrice ?? 0)).toStringAsFixed(2)}",style: TextStyle(color: ColorHolder.subText,fontSize: 14),),
                                            ],
                                          )
                                          // if(Global.profile.currentAccount?.getAddress() == item.getAddress())Icon(Icons.done,color: ColorStyle.white,),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              onTap: () async {
                                if(item.isSupportNetwork(Global.profile.currentNetwork)){
                                  Navigator.of(context).pop();
                                  if(widget.onSelect != null){
                                    Global.profile.currentAccount = item;
                                    widget.onSelect!(item);
                                  }
                                  await EngagelabService().initPlatformState();
                                }else{
                                  showError(context, LanguageLocalizations.of(context).current_network_not_support);
                                }

                              },
                            );
                          },
                        )
                      ],
                    );
                  }
              )
          ),



          Container(
            width: double.infinity,
            height: 50,
            margin: EdgeInsets.all(Constant.pagePadding),
            child: MainButton(LanguageLocalizations.of(context).import_or_create,onTap: () async {
              var result = await Navigator.of(context).pushNamed("import_create_account");
              if (result != null && result == true) {
                Future.delayed(Duration(milliseconds: 2000),(){
                  getAccountList();
                });
              }
            },borderRadius: BorderRadius.circular(50)),
          ),



        ],
      ),
    );

  }

  void getAccountList() async {
    accounts.clear();
    List<Object?>? list = await DBManager.getConfig(DBManager.KEY_ACCOUNT);
    list?.forEach((element) async {
      if(element is String){
        Account account = Account.fromJson(jsonDecode(element));
        if(!TextUtils.isEmpty(account.getAddress())){
          accounts.add(account);
        }
      }
    });


    accounts = accounts;


    accountMap[""] = [];
    accounts.forEach((element) {
      if(element.type == "1"){
        if(accountMap[LanguageLocalizations.of(context).observer_wallet] == null){
          accountMap[LanguageLocalizations.of(context).observer_wallet] = [];
        }
        accountMap[LanguageLocalizations.of(context).observer_wallet]?.add(element);
      }else{
        accountMap[""]?.add(element);
      }
    });
    setState(() {
      accountMap = accountMap;
    });

  }


  // void getCanvasImage(String address) async {
  //   var builder = ParagraphBuilder(ParagraphStyle(fontStyle: FontStyle.normal));
  //   builder.addText(address);
  //   Paragraph paragraph = builder.build();
  //   paragraph.layout(const ParagraphConstraints(width: 100));
  //
  //   final recorder = PictureRecorder();
  //   var newCanvas = Canvas(recorder);
  //
  //   newCanvas.drawParagraph(paragraph, Offset.zero);
  //
  //   final picture = recorder.endRecording();
  //   var res = await picture.toImage(40, 40);
  //   ByteData? data = await res.toByteData(format: ImageByteFormat.png);
  //
  //   if (data != null) {
  //     var widget = Image.memory(Uint8List.view(data.buffer));
  //     headers[address] = widget;
  //     setState(() {
  //       headers = headers;
  //     });
  //   }
  //
  // }


}
