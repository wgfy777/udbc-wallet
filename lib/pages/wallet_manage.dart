import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../models/account.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';

class WalletManageScreen extends StatefulWidget {
  @override
  State createState() => new _WalletManageScreenState();
}

class _WalletManageScreenState extends State<WalletManageScreen>
    with WidgetsBindingObserver {
  FocusNode _blankNode = FocusNode();

  List<Account> accounts = [];
  Map<String, List<Account>> accountMap = {};

  @override
  void initState() {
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
            title: LanguageLocalizations.of(context).wallet_manage,
            actions: []).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              children: [
                Expanded(
                    child: RefreshListView(
                        itemCount: accountMap.length,
                        onInit: (widget) async {
                          getAccountList();
                        },
                        onRefresh: (widget) async {
                          getAccountList();
                        },
                        itemBuilder: (context, index) {
                          List<String> keys = accountMap.keys.toList();
                          List<Account>? as = accountMap[keys[index]];
                          print(keys[index]);
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (index - 1 == -1)
                                Container(
                                  margin: EdgeInsets.all(15),
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    LanguageLocalizations.of(context)
                                        .evm_network,
                                    style: Constant.boldText,
                                  ),
                                ),
                              if (!TextUtils.isEmpty(keys[index]))
                                Container(
                                  margin: EdgeInsets.all(15),
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    keys[index],
                                    style: Constant.boldText,
                                  ),
                                ),
                              ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: as?.length,
                                physics: NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  Account item = as![index];
                                  return GestureDetector(
                                    child: Stack(
                                      children: [
                                        Container(
                                            height: 80,
                                            margin: EdgeInsets.only(
                                                top: 5,
                                                bottom: 5,
                                                left: 15,
                                                right: 15),
                                            decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    ColorStyle.white,
                                                    ColorStyle.white
                                                  ],
                                                  // 渐变颜色
                                                  begin: Alignment.centerLeft,
                                                  // 渐变起始位置
                                                  end: Alignment
                                                      .centerRight, // 渐变结束位置
                                                ),
                                                // border: Border.all(color: Global.profile.currentAccount?.address == item.address ? ColorHolder.tbRed : ColorHolder.line,width: 1),
                                                border: Border.all(
                                                    color: ColorHolder.line,
                                                    width: 1),
                                                borderRadius:
                                                    BorderRadius.circular(10)),
                                            child: Stack(
                                              children: [
                                                // if (Global.profile.currentAccount?.address == item.address)
                                                //   Align(
                                                //     child: ClipRRect(
                                                //       child: Stack(
                                                //         children: [
                                                //           Align(
                                                //             child: Image.asset("icon_top_right_triangle.png".getAsset(), width: 24,),
                                                //             alignment: Alignment.topRight,
                                                //           ),
                                                //           Align(
                                                //             child: Container(
                                                //               child: Icon(
                                                //                 Icons.done,
                                                //                 color: ColorHolder.textWhite,
                                                //                 size: 12,
                                                //               ),
                                                //               padding: EdgeInsets
                                                //                   .only(
                                                //                       right: 1,
                                                //                       top: 1),
                                                //             ),
                                                //             alignment: Alignment
                                                //                 .topRight,
                                                //           ),
                                                //         ],
                                                //       ),
                                                //       borderRadius:
                                                //           BorderRadius.only(
                                                //               topRight: Radius
                                                //                   .circular(8)),
                                                //     ),
                                                //     alignment:
                                                //         Alignment.topRight,
                                                //   ),
                                                Container(
                                                  padding: EdgeInsets.only(
                                                      left: 15, right: 15),
                                                  child: Row(
                                                    children: [
                                                      AccountAvatar(item),
                                                      Container(
                                                        width: 20,
                                                      ),
                                                      Expanded(
                                                          child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            "${item.name}",
                                                            style: TextStyle(
                                                                color:
                                                                    ColorHolder
                                                                        .text,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                          Row(
                                                            children: [
                                                              Text(
                                                                TextUtils
                                                                    .simplifyAddress2(
                                                                        item.getAddress()),
                                                                maxLines: 1,
                                                                style:
                                                                    TextStyle(
                                                                  color: ColorHolder
                                                                      .subText,
                                                                  fontSize: 14,
                                                                ),
                                                              ),
                                                              Container(
                                                                width: 5,
                                                              ),
                                                              GestureDetector(
                                                                child:
                                                                    Image.asset(
                                                                  "images/icon_copy.png",
                                                                  color: ColorHolder
                                                                      .subText,
                                                                ),
                                                                onTap: () {
                                                                  Clipboard.setData(
                                                                      ClipboardData(
                                                                          text:
                                                                              item.getAddress()!));
                                                                  showSuccessTop(
                                                                      context,
                                                                      LanguageLocalizations.of(
                                                                              context)
                                                                          .copy_success,
                                                                      item.getAddress());
                                                                },
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      )),
                                                      Container(
                                                        width: 20,
                                                      ),
                                                      Column(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        crossAxisAlignment: CrossAxisAlignment.end,
                                                        children: [
                                                          Text("${simplifyTokenAmount((item.getMainCoin()?.getCacheBalance(account: item)).toString()) +" "+ (item.getMainCoin()?.coin ?? "")}",maxLines: 1,style: TextStyle(color:ColorHolder.text,fontSize: 15,),),
                                                          Text("\$${((num.parse(item.getMainCoin()?.getCacheBalance(account: item) ?? "0")) * (item.getMainCoin()?.usdtPrice ?? 0)).toStringAsFixed(2)}",style: TextStyle(color: ColorHolder.subText,fontSize: 14),),
                                                        ],
                                                      ),
                                                      SizedBox(width: 15,),
                                                      GestureDetector(
                                                        child: Image.asset(
                                                          "images/icon_arrow_right.png",color: Color(0x73000000),
                                                        ),
                                                      ),
                                                      // if(Global.profile.currentAccount?.getAddress() == item.getAddress())Icon(Icons.done,color: ColorStyle.white,),
                                                    ],
                                                  ),
                                                )
                                              ],
                                            )),
                                      ],
                                    ),
                                    onTap: () async {

                                      await Navigator.of(
                                          context)
                                          .pushNamed(
                                          "wallet_manage_detail",
                                          arguments: {
                                            "account": item
                                          });
                                      getAccountList();
                                    },
                                  );
                                },
                              )
                            ],
                          );
                        })),

                Container(
                  width: double.infinity,
                  height: 50,
                  margin: EdgeInsets.all(Constant.pagePadding),
                  child: MainButton(LanguageLocalizations.of(context).add_wallet,onTap: () async {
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
          ),
        ));
  }

  void getAccountList() async {
    try{
      accounts.clear();
      accountMap = {};
      List<Object?>? list = await DBManager.getConfig(DBManager.KEY_ACCOUNT);
      list?.forEach((element) async {
        if (element is String) {
          // print("getAccountList $element");
          Account account = Account.fromJson(jsonDecode(element));
          if (!TextUtils.isEmpty(account.getAddress())) {
            accounts.add(account);
          }
        }
      });

      accounts = accounts;

      accountMap[""] = [];
      accounts.forEach((element) {
        if (element.type == "1") {
          if (accountMap[LanguageLocalizations.of(context).observer_wallet] == null) {
            accountMap[LanguageLocalizations.of(context).observer_wallet] = [];
          }
          accountMap[LanguageLocalizations.of(context).observer_wallet]?.add(element);
        } else {
          accountMap[""]?.add(element);
        }
      });
      setState(() {
        accountMap = accountMap;
      });
    }catch(e){
      print("222");
    }
  }
}
