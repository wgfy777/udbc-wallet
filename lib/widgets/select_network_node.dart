import 'dart:math';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:provider/provider.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../models/network.dart';
import '../states/profile_change_notifier.dart';


class SelectNetworkNodeView extends StatefulWidget {

  final ValueChanged<Network?>? onSelect;
  final bool? onlySelect;
  final String? title;
  final List<Network?>? networks;

  final ValueChanged<dynamic>? onSelectNode;
  final List<dynamic>? nodes;

  SelectNetworkNodeView({
    Key? key,
    this.onSelect,
    this.onlySelect = false,
    this.title,
    this.networks, this.onSelectNode, this.nodes,
  }) : super(key: key);

  @override
  State createState() => _EnterNumberViewState();

}

class _EnterNumberViewState extends State<SelectNetworkNodeView> {

  List<Network?>? networks = Global.profile.networkList;
  List<dynamic>? nodes = [];

  bool showNetworkStatus = false;
  var lastTestTime = 0;

  int selectType = 0;

  @override
  void initState() {
    nodes = widget.nodes;
    if(widget.networks != null){
      networks = widget.networks;
    }

    if(networks == null || networks!.isEmpty){
      getHotNetworks();
    }

    super.initState();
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
                  child: Text(widget.title ?? LanguageLocalizations.of(context).select_network,),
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

          Container(
            height: 50,
            decoration: BoxDecoration(
                border: Border(
                    bottom: BorderSide(width: 1,color: Color(0x17000000))
                )
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border(
                              bottom: BorderSide(width: 2,color: selectType == 0 ? ColorStyle.tbRed : Colors.transparent)
                          )
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(LanguageLocalizations.of(context).mainnet,style: TextStyle(color: selectType == 0 ? ColorStyle.tbRed : Color(0xA6000000),fontSize: 18),),
                        ],
                      ),
                    ),
                    onTap: (){
                      setState(() {
                        selectType = 0;
                      });
                    },
                  )
                ),
                Expanded(
                  child: GestureDetector(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border(
                              bottom: BorderSide(width: 2,color: selectType == 1 ? ColorStyle.tbRed : Colors.transparent)
                          )
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(LanguageLocalizations.of(context).node,style: TextStyle(color: selectType == 1 ? ColorStyle.tbRed : Color(0xA6000000),fontSize: 18),),
                        ],
                      ),
                    ),
                    onTap: (){
                      setState(() {
                        selectType = 1;
                      });
                    },
                  )
                ),
              ],
            ),
          ),
          if(selectType == 0) Container(
            margin: EdgeInsets.all(15),
            alignment: Alignment.centerLeft,
            child: Text(LanguageLocalizations.of(context).evm_network,style: Constant.boldText,),
          ),
          if(selectType == 0) Expanded(
              child: ListView.builder(
                itemCount: networks?.length,
                itemBuilder: (context,index){
                  Network? item = networks![index];
                  return GestureDetector(
                    child: Container(
                      height: 60,
                      padding: EdgeInsets.only(left: 15,right: 15),
                      decoration: BoxDecoration(
                        // gradient: LinearGradient(
                        //   colors: widget.onlySelect == true ? [ColorStyle.cardBackgroundColor, ColorStyle.cardBackgroundColor] : Global.profile.currentNetwork?.rpcUrl == item?.rpcUrl ? [ColorStyle.networkChoose, ColorStyle.networkChoose] : [ColorStyle.cardBackgroundColor, ColorStyle.cardBackgroundColor], // 渐变颜色
                        //   begin: Alignment.centerLeft, // 渐变起始位置
                        //   end: Alignment.centerRight, // 渐变结束位置
                        // ),
                      ),
                      child: Row(
                        children: [
                          NetworkIcon(item),
                          Container(width: 15,),
                          Text("${item?.name}",style: TextStyle(color: widget.onlySelect == true ? ColorHolder.text : Global.profile.currentNetwork?.rpcUrl == item?.rpcUrl ? ColorHolder.text : ColorHolder.text),),
                          Expanded(child: Container()),
                          if (showNetworkStatus) Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                                color: (item != null && item.networkColor != null) ? Color(item.networkColor!) : ColorStyle.hintTextColor,
                                borderRadius: BorderRadius.circular(10)
                            ),
                          ),
                          Container(width: 10,),
                          if(Global.profile.currentNetwork?.rpcUrl == item?.rpcUrl) Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: ColorStyle.buttonBackgroundColors,
                                begin: Alignment.centerLeft, // 渐变起始位置
                                end: Alignment.centerRight, // 渐变结束位置
                              ),
                              // color: Colors.black,
                              borderRadius: BorderRadius.circular(100)
                            ),
                            child: Icon(Icons.done,color: ColorStyle.cardBackgroundColor,size: 12,),
                          ),
                        ],
                      ),
                    ),
                    onTap: (){
                      if(Global.profile.currentAccount == null || Global.profile.currentAccount?.isSupportNetwork(item) == true){
                        Navigator.of(context).pop();
                        if(widget.onSelect != null){
                          // Global.profile.currentNetwork = item;
                          widget.onSelect!(item);
                        }
                      }else{
                        showError(context, LanguageLocalizations.of(context).current_account_not_support);
                      }
                    },
                  );
                },
              )
          ),
          if(selectType == 1) Expanded(
              child: ListView.builder(
                itemCount: nodes?.length,
                itemBuilder: (context,index){
                  dynamic item = nodes?[index];
                  return GestureDetector(
                    child: Container(
                      margin: EdgeInsets.only(left: 15,right: 15,top: 15),
                      height: 70,
                      padding: EdgeInsets.only(left: 15,right: 0),
                      decoration: BoxDecoration(
                        // gradient: LinearGradient(
                        //   colors: Global.profile.currentNetwork?.currentNode["id"] == item["id"]  ?  ColorStyle.buttonBackgroundColors : [ColorStyle.cardBackgroundColor, ColorStyle.cardBackgroundColor], // 渐变颜色
                        //   begin: Alignment.centerLeft, // 渐变起始位置
                        //   end: Alignment.centerRight, // 渐变结束位置
                        // ),
                        border: Border.all(color: Global.profile.currentNetwork?.currentNode["id"] == item["id"] ? ColorHolder.tbRed : ColorHolder.line,width: 1),
                        borderRadius: BorderRadius.circular(10)
                      ),
                      child: Stack(
                        children: [
                          if(Global.profile.currentNetwork?.currentNode["id"] == item["id"]) Align(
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
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Text("${item["name"]}" + " ",style: TextStyle(color: ColorStyle.black),),
                                  // if(Global.profile.currentNetwork?.currentNode["id"] == item["id"])Icon(Icons.done,color: ColorStyle.white,),
                                  Expanded(child: Container()),
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                        color: getNodeSpeedColor(item["status"] - 1),
                                        borderRadius: BorderRadius.circular(10)
                                    ),
                                  ),
                                  SizedBox(width: 5,),
                                  Text("${item["delayTime"]}",style: TextStyle(fontSize: 16,color: ColorStyle.black),),
                                  Text(" ms ",style: TextStyle(color: ColorStyle.black)),
                                  SizedBox(width: 15,),
                                ],
                              ),
                              Container(height: 5,),
                              Row(
                                children: [
                                  Expanded(child: Text("${item["rpcUrl"]}",style: Constant.subText,overflow: TextOverflow.ellipsis,maxLines: 1,),),
                                  Container(width: 10,),
                                  Text("${LanguageLocalizations.of(context).block_height + " "+ (item["height"] ?? 0).toString()}",style: Constant.subText,),
                                  SizedBox(width: 15,),
                                ],
                              ),

                            ],
                          ),
                        ],
                      )
                    ),
                    onTap: (){
                      Navigator.of(context).pop();
                      if(widget.onSelectNode != null){
                        widget.onSelectNode!(item);
                      }
                    },
                  );
                },
              )
          ),


          // if(widget.onlySelect != true)GestureDetector(
          //   child: Container(
          //     alignment: Alignment.centerLeft,
          //     padding: EdgeInsets.only(left: 15,right: 15,top: 15),
          //     child: Text(LanguageLocalizations.of(context).show_test_network,style: TextStyle(color: ColorStyle.white),),
          //   ),
          //   onTap: (){
          //     checkNetworkStatus();
          //   },
          // ),


          // if(widget.onlySelect != true) Container(
          //   width: double.infinity,
          //   height: 50,
          //   margin: EdgeInsets.all(Constant.pagePadding),
          //   child: MainButton(LanguageLocalizations.of(context).add_network,onTap: () async {
          //     await Navigator.of(context).pushNamed("add_network");
          //     setState(() {
          //       networks = Global.profile.networkList;
          //     });
          //     if(widget.onSelect != null){
          //       widget.onSelect!(Global.profile.currentNetwork);
          //     }
          //   },borderRadius: BorderRadius.circular(50)),
          // ),


        ],
      ),
    );

  }

  void checkNetworkStatus () async {
    if(DateTime.now().millisecondsSinceEpoch - lastTestTime < 3000){
      showError(context, LanguageLocalizations.of(context).do_not_click_frequently);
      return;
    }
    setState(() {
      showNetworkStatus = true;
    });
    lastTestTime = DateTime.now().millisecondsSinceEpoch;
    networks?.forEach((element) async{
      await Web3Wallet.getNetworkStatus(element!);
      if(mounted){
        setState(() {
          networks = networks;
        });
      }
    });
  }

  Future<void> getHotNetworks() async {
    try{
      var result = await Api(context).chainHotList();
      if(result != null){
        if(Global.profile.currentNetwork == null){
          Global.profile.currentNetwork = result[0];
        }
        Global.profile.networkList = [];
        Global.profile.networkList?.addAll(result);
        Provider.of<UserModel>(context, listen: false).network = Global.profile.currentNetwork;
        setState(() {
          networks = Global.profile.networkList;
        });
      }
    }catch(e){
      // showError(context, e.toString());
    }
  }

}
