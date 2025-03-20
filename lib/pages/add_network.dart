import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/bottom_sheet.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class AddNetworkScreen extends StatefulWidget {

  @override
  State createState() => new _AddNetworkScreenState();

}

class _AddNetworkScreenState extends State<AddNetworkScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  int currentPage = 0;

  List<Network?>? networks = [];
  List<int?> userNetworks = [];

  String? networkName;
  String? rpcUrl;
  String? chainId;
  String? symbol;
  String? browserUrl;
  String? scanUrl;

  @override
  void initState() {
    super.initState();
    Global.profile.networkList?.forEach((element) {
      userNetworks.add(element?.chainNum);
    });

    Future.delayed(Duration(milliseconds: 100),(){
      getHotNetworks();
    });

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
          title: LanguageLocalizations.of(context).add_network,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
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

                Row(
                  children: [
                    Expanded(
                        child: GestureDetector(
                          child: Container(
                            color: ColorStyle.pageBackgroundColor,
                            child: Column(
                              children: [
                                Text(LanguageLocalizations.of(context).hot_network,style: TextStyle(color: currentPage == 0 ? ColorHolder.text : ColorStyle.subTextColor)),
                                Container(height: 10,),
                                Container(width: 30,height: 2,color: currentPage == 0 ? ColorHolder.text : ColorStyle.pageBackgroundColor,)
                              ],
                            ),
                          ),
                          onTap: (){
                            setState(() {
                              currentPage = 0;
                            });
                          },
                        )
                    ),

                    Expanded(
                        child: GestureDetector(
                          child: Container(
                            color: ColorStyle.pageBackgroundColor,
                            child: Column(
                              children: [
                                Text(LanguageLocalizations.of(context).manually_add_network,style: TextStyle(color: currentPage == 1 ? ColorHolder.text : ColorStyle.subTextColor),),
                                Container(height: 10,),
                                Container(width: 30,height: 2,color: currentPage == 1 ? ColorHolder.text : ColorStyle.pageBackgroundColor,)
                              ],
                            ),
                          ),
                          onTap: (){
                            setState(() {
                              currentPage = 1;
                            });
                          },
                        )
                    ),
                  ],
                ),

                Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),

                if(currentPage == 0 ) hotNetwork(),

                if(currentPage == 1 ) manuallyAddNetwork(),

              ],
            ),
          ),
        )
    );

  }


  Widget hotNetwork(){
    return Expanded(
        child: ListView.builder(
          itemBuilder: (context,index){
            Network? item = networks![index];
            return Container(
              color: ColorStyle.pageBackgroundColor,
              height: 60,
              padding: EdgeInsets.only(left: 15,right: 15),
              child: Row(
                children: [
                  if(item!.img != null && item.img!.isNotEmpty) ClipRRect(
                    child: CachedNetworkImage(
                      width: 34,
                      height: 34,
                      imageUrl: "${item.img}",
                      placeholder: (context, url) => Icon(Icons.image),
                      errorWidget: (context, url, error) => Icon(Icons.image),
                    ),
                  ),

                  if(item.img == null || item.img!.isEmpty) Container(
                      child: Text("${item.name?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold),),
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: item.color != null ? Color(item.color!) : ColorStyle.themeColor,
                          borderRadius: BorderRadius.circular(30)
                      )
                  ),

                  Container(width: 20,),
                  Text("${item?.name}",style: TextStyle(),),
                  Expanded(child: Container()),
                  if(userNetworks.contains(item?.chainNum)) GestureDetector(
                    child: Image.asset("images/icon_remove_network.png",color: ColorHolder.icon),
                    onTap: (){
                      showAddOrDeleteNetwork(false, item!);
                    },
                  ),
                  if(!userNetworks.contains(item?.chainNum)) GestureDetector(
                    child: Image.asset("images/icon_add_network.png",color: ColorHolder.icon,),
                    onTap: (){
                      showAddOrDeleteNetwork(true, item!);
                    },
                  ),
                ],
              ),
            );
          },
          itemCount: networks?.length,
        )
    );
  }

  Widget manuallyAddNetwork(){
    return Expanded(
        child: Container(
          padding: EdgeInsets.all(Constant.pagePadding),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SmartTextField(
                  title: LanguageLocalizations.of(context).network_name,
                  hintText: LanguageLocalizations.of(context).please_enter_network_name,
                  onChanged: (value){
                    networkName = value;
                  },
                ),
                Container(height: 20,),
                SmartTextField(
                  title: LanguageLocalizations.of(context).new_rpc_url,
                  hintText: LanguageLocalizations.of(context).please_enter_new_rpc_url,
                  onChanged: (value){
                    rpcUrl = value;
                  },
                ),
                Container(height: 20,),
                SmartTextField(
                  title: LanguageLocalizations.of(context).chain_id,
                  hintText: LanguageLocalizations.of(context).please_enter_chain_id,
                  onChanged: (value){
                    chainId = value;
                  },
                ),
                Container(height: 20,),
                SmartTextField(
                  title: LanguageLocalizations.of(context).currency_symbol,
                  hintText: LanguageLocalizations.of(context).please_enter_currency_symbol,
                  onChanged: (value){
                    symbol = value;
                  },
                ),
                Container(height: 20,),
                SmartTextField(
                  title: LanguageLocalizations.of(context).blockchain_browser_url,
                  hintText: LanguageLocalizations.of(context).enter_blockchain_browser_url,
                  onChanged: (value){
                    browserUrl = value;
                  },
                ),

                Container(height: 60,),


                Container(
                  width: double.infinity,
                  height: 50,
                  child: MainButton(LanguageLocalizations.of(context).add_network,onTap: () async {
                    if(networkName == null || networkName!.isEmpty){
                      showError(context, LanguageLocalizations.of(context).please_enter_network_name);
                      return;
                    }
                    if(rpcUrl == null || rpcUrl!.isEmpty){
                      showError(context, LanguageLocalizations.of(context).please_enter_new_rpc_url);
                      return;
                    }
                    if(chainId == null || chainId!.isEmpty){
                      showError(context, LanguageLocalizations.of(context).please_enter_chain_id);
                      return;
                    }
                    if(symbol == null || symbol!.isEmpty){
                      showError(context, LanguageLocalizations.of(context).please_enter_currency_symbol);
                      return;
                    }

                    createNetworkInfo();
                  },borderRadius: BorderRadius.circular(50)),
                ),

                Container(height: 40,),

              ],
            ),
          ),
        )
    );
  }

  void getHotNetworks() async {
    try{
      showLoading(context);
      var result = await Api(context).chainHotList();
      if(result != null){
        networks?.addAll(result);
      }
      setState(() {});
      Navigator.of(context).pop();
    }catch(e){
      // showError(context, e.toString());
      Navigator.of(context).pop();
    }
  }

  void createNetworkInfo() async {
    try{

      Network network = Network();
      network.name = networkName;
      network.rpcUrl = rpcUrl;
      network.chainNum = int.parse(chainId!);
      network.symbol = symbol;
      network.explorerUrl = browserUrl;

      Color color = Color.fromARGB(
        255,
        Random.secure().nextInt(200),
        Random.secure().nextInt(200),
        Random.secure().nextInt(200),
      );

      network.color = color.value;

      showAddOrDeleteNetwork(true, network);
    }catch(e){
      // showError(context, e.toString());
    }
  }

  void uploadNetworkInfo(Network network) async {
    try{
      var result = await Api(context).chainAdd(networkName, rpcUrl, chainId, symbol, browserUrl);
      Global.profile.networkList?.add(network);
      Global.saveProfile();
      showSuccess(context, LanguageLocalizations.of(context).add_success);
      Navigator.of(context).pop();
    }catch(e){
      // showError(context, e.toString());
    }
  }


  void showAddOrDeleteNetwork(bool add,Network network){
    showModalBottomSheet(
        backgroundColor: ColorStyle.transparent,
        isScrollControlled: true,
        builder: (BuildContext context) {
          //构建弹框中的内容
          return ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.cardBackgroundColor,
              padding: EdgeInsets.all(Constant.pagePadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: ColorStyle.themeDarkColor,
                      borderRadius: BorderRadius.circular(30)
                    ),
                    padding: EdgeInsets.fromLTRB(5, 5, 5, 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if(network.img != null && network.img!.isNotEmpty) ClipRRect(
                          child: CachedNetworkImage(
                            width: 40,
                            height: 40,
                            imageUrl: "${network.img}",
                            placeholder: (context, url) => Icon(Icons.image),
                            errorWidget: (context, url, error) => Icon(Icons.image),
                          ),
                        ),

                        if(network.img == null || network.img!.isEmpty) Container(
                            child: Text("${network.name?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 14,color: ColorStyle.white,fontWeight: FontWeight.bold),),
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                color: network!.color != null ? Color(network.color!) : ColorStyle.themeColor,
                                borderRadius: BorderRadius.circular(30)
                            )
                        ),

                        Container(width: 10,),

                        Text(network.name!,style: TextStyle(color: ColorStyle.white),),

                      ],
                    ),
                  ),

                  Container(height: 20,),
                  if(add)Text(LanguageLocalizations.of(context).add_this_network,style: TextStyle(fontWeight: FontWeight.bold,color: ColorStyle.white),),
                  if(!add)Text(LanguageLocalizations.of(context).delete_this_network,style: TextStyle(fontWeight: FontWeight.bold,color: ColorStyle.red)),
                  Container(height: 20,),

                  Container(height: 20,),
                  if(add)Text(LanguageLocalizations.of(context).use_this_network,textAlign: TextAlign.center,style: TextStyle(color: ColorStyle.white),),
                  if(!add)Text(LanguageLocalizations.of(context).after_delete_this_network,textAlign: TextAlign.center,style: TextStyle(color: ColorStyle.white)),
                  Container(height: 20,),


                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: ColorStyle.lineColor,width: 1)
                    ),
                    padding: EdgeInsets.all(Constant.pagePadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(LanguageLocalizations.of(context).show_name,style: TextStyle(color: ColorStyle.subTextColor),),
                        Text(network.name!,style: TextStyle(fontWeight: FontWeight.bold,color: ColorStyle.white),),
                        Container(height: 10,),
                        Text(LanguageLocalizations.of(context).chain_id,style: TextStyle(color: ColorStyle.subTextColor),),
                        Text(network.chainNum!.toString(),style: TextStyle(fontWeight: FontWeight.bold,color: ColorStyle.white),),
                        Container(height: 10,),
                        Text(LanguageLocalizations.of(context).network_url,style: TextStyle(color: ColorStyle.subTextColor),),
                        Text(network.rpcUrl!,style: TextStyle(fontWeight: FontWeight.bold,color: ColorStyle.white),),
                      ],
                    ),
                  ),


                  Row(
                    children: [

                      Expanded(
                          child: Container(
                              width: double.infinity,
                              height: Constant.buttonHeight,
                              margin: EdgeInsets.only(top: 50,bottom: 20),
                              alignment: Alignment.center,
                              child: SubButton(LanguageLocalizations.of(context).cancel, onTap: (){
                                Navigator.of(context).pop();
                              },borderRadius: BorderRadius.circular(50)),
                          )
                      ),
                      Container(width: 20,),
                      Expanded(
                          child: Container(
                              width: double.infinity,
                              height: Constant.buttonHeight,
                              margin: EdgeInsets.only(top: 50,bottom: 20),
                              alignment: Alignment.center,
                              child: MainButton( add ? LanguageLocalizations.of(context).approve : LanguageLocalizations.of(context).delete,onTap: () async {
                                Navigator.of(context).pop();
                                showIdentityVerification(context,hintText: LanguageLocalizations.of(context).enter_password,onResult: (value){
                                  if(value == true){
                                    if(add){
                                      if(network.id == null){
                                        uploadNetworkInfo(network);
                                      }else{
                                        Global.profile.networkList?.add(network);
                                        Global.saveProfile();
                                        userNetworks.add(network.chainNum);
                                        setState(() {
                                          userNetworks = userNetworks;
                                        });
                                      }

                                    }else{

                                      var list = Global.profile.networkList;
                                      if(list != null){
                                        for(var element in list){
                                          if(element?.chainNum == network.chainNum){
                                            Global.profile.coinMap?[network.chainNum.toString()] = [];
                                            Global.profile.networkList?.remove(element);
                                            userNetworks.remove(element?.chainNum);
                                            setState(() {
                                              userNetworks = userNetworks;
                                            });
                                            if(Global.profile.currentNetwork?.chainNum == network.chainNum){
                                              Global.profile.currentNetwork = Global.profile.networkList?[0];
                                            }
                                            Global.saveProfile();
                                            return;
                                          }
                                        }
                                      }
                                    }
                                  }
                                });
                              },borderRadius: BorderRadius.circular(50))
                          )
                      ),
                    ],
                  ),



                ],
              ),
            ),
          );
        }, context: context);
  }


}
