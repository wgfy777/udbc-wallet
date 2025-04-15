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


class SelectNetworkView extends StatefulWidget {

  final ValueChanged<Network?>? onSelect;
  final bool? onlySelect;
  final String? title;
  final List<Network?>? networks;

  SelectNetworkView({
    Key? key,
    this.onSelect,
    this.onlySelect = false,
    this.title,
    this.networks,
  }) : super(key: key);

  @override
  State createState() => _EnterNumberViewState();

}

class _EnterNumberViewState extends State<SelectNetworkView> {

  List<Network?>? networks = Global.profile.networkList;

  bool showNetworkStatus = false;
  var lastTestTime = 0;

  @override
  void initState() {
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
          Container(height: 35),

          Container(
            padding: EdgeInsets.all(15),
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
            margin: EdgeInsets.all(15),
            alignment: Alignment.centerLeft,
            child: Text(
              LanguageLocalizations.of(context)
                  .evm_network,
              style: Constant.boldText,
            ),
          ),
          Expanded(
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
                        //   colors: widget.onlySelect == true ? [ColorStyle.cardBackgroundColor, ColorStyle.cardBackgroundColor] : Global.profile.currentNetwork?.rpcUrl == item?.rpcUrl ? ColorStyle.buttonBackgroundColors : [ColorStyle.cardBackgroundColor, ColorStyle.cardBackgroundColor], // 渐变颜色
                        //   begin: Alignment.centerLeft, // 渐变起始位置
                        //   end: Alignment.centerRight, // 渐变结束位置
                        // ),
                      ),
                      child: Row(
                        children: [
                          NetworkIcon(item),
                          Container(width: 15,),
                          Text("${item?.name}",style: TextStyle(color: widget.onlySelect == true ? ColorHolder.text : Global.profile.currentNetwork?.rpcUrl == item?.rpcUrl ? ColorHolder.textWhite : ColorHolder.text),),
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
                          Icon(Icons.done,color: ColorStyle.cardBackgroundColor,),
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
