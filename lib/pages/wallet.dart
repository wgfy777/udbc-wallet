import 'dart:async';
import 'dart:convert';
import 'package:FlutterProject/common/dapp_service.dart';
import 'package:FlutterProject/common/encrypt_utils.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/coin.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:FlutterProject/models/nft.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:popup_menu/popup_menu.dart';
import 'package:provider/provider.dart';
import 'package:flutter/widgets.dart';

import '../common/api.dart';
import '../common/bottom_sheet.dart';
import '../common/db_manager.dart';
import '../common/local_notification.dart';
import '../common/style/common_style.dart';
import '../common/websocket_manager.dart';
import '../models/account.dart';
import '../models/transfer_record.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/push/firebase_push.dart';


class WalletScreen extends StatefulWidget {

  _WalletScreenState walletScreenState = _WalletScreenState();

  @override
  State createState() => walletScreenState;

  void refresh(){
    walletScreenState.getNodeList();
    walletScreenState.getCoins();
  }

}

class _WalletScreenState extends State with RouteAware, WidgetsBindingObserver,AutomaticKeepAliveClientMixin,TickerProviderStateMixin   {

  List<Coin?>? coinList = [];
  List<Nft?>? nftList = [];
  List<dynamic> nodeList = [];
  int tabIndex = 0;
  var tabList = [];
  SwiperController _viewsSwiperController = SwiperController();
  var tokenReverse = false;
  var nftReverse = false;
  var transferPageNum = 1;
  PopupMenu? menu;


  Map<String,List<TransferRecord>> maps = {};

  var views = [];
  List<TransferRecord?>? transferRecords = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // FirebasePush().init();
    if(Global.profile.currentAccount != null){
      if(!TextUtils.isEmpty(Global.profile.currentAccount?.avatar) && Global.profile.currentAccount?.avatar?.startsWith("http") != true){
        // Global.profile.currentAccount?.avatarBytes = base64Decode(Global.profile.currentAccount!.avatar!);
      }
    }
    checkNetwork();
    Future.delayed(Duration(milliseconds: 500),() async {
      if(Global.profile.networkList == null || Global.profile.networkList!.isEmpty){
        await getHotNetworks();
      }
      if(Global.profile.nftMap == null || Global.profile.nftMap!.isEmpty || Global.profile.nftMap?[Global.profile.currentNetwork?.chainNum.toString()] == null){
        // getHotNftList();
      }
      getNodeList();
      getCoins();
      // getNftList();
      uploadWallets();
      transferPageNum = 1;
      getTransactionList();
    });


  }

  @override
  Widget build(BuildContext context) {
    tabList.clear();
    if(tabList.isEmpty){
      tabList.add(LanguageLocalizations.of(context).balance);
      // tabList.add("NFT");
      tabList.add(LanguageLocalizations.of(context).turnover);
    }
    if(views.isEmpty){
      views.add(tokenView());
      // views.add(nftView());
      views.add(turnoverView());
    }
    return Consumer<UserModel>(
        builder: (BuildContext? context, UserModel? user, Widget? child) {
      return Scaffold(
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: Container(
          margin: EdgeInsets.only(top: 35),
          width: double.infinity,
          height: double.infinity,
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.all(Constant.pagePadding),
                child: Column(
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          child: Container(
                            child: Row(
                              children: [
                                Container(
                                  child: AccountAvatar(user?.account),
                                  decoration: BoxDecoration(
                                      color: ColorStyle.white,
                                      borderRadius: BorderRadius.circular(50),
                                      border: Border.all(color: ColorStyle.lineColor,width: 2)
                                  ),
                                ),
                                Container(width: 8,),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Column(
                                          children: [
                                            if(user?.account?.type != "1") Text(subString(user?.account?.name, 10) ?? "",style: TextStyle(fontWeight: FontWeight.normal,fontSize: 14),),
                                            if(user?.account?.type == "1") Text(LanguageLocalizations.of(context).observer_wallet,style: TextStyle(color: ColorHolder.blue),),
                                          ],
                                        ),
                                        Image.asset("icon_arrow_down.png".getAsset())

                                      ],
                                    ),
                                    Row(
                                      children: [
                                        // Text(TextUtils.simplifyAddress2(user?.account?.getAddress()),style: TextStyle(fontSize: 12,color: ColorHolder.subText),),
                                        Text(LanguageLocalizations.of(context).switching_identities,style: TextStyle(fontSize: 12,color: ColorHolder.subText),),
                                      ],
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                          onTap: (){
                            selectAccount();
                          },
                        ),
                        Expanded(child: Container()),

                        // Container(width: 10,),

                        // GestureDetector(
                        //   child: Image.asset("images/icon_me.png",color: ColorStyle.white),
                        //   onTap: (){
                        //     Navigator.of(context!).pushNamed("settings");
                        //   },
                        // ),
                        // 切换链
                        GestureDetector(
                          child: Container(
                            padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: ColorStyle.pageBackgroundColor,
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(color: ColorHolder.line,width: 0.75),
                            ),
                            child: Row(
                              children: [
                                NetworkIcon(user?.network,width: 24,height: 24),
                                // Container(width: 6,),
                                GestureDetector(
                                  child: Row(
                                    children: [
                                      // Text(user?.network?.name ?? "",style: TextStyle(fontSize: 12),),
                                      Image.asset("icon_arrow_down.png".getAsset()),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          onTap: (){
                            selectNetwork();
                          },
                        ),
                        Container(width: 10,),
                        // 节点
                        GestureDetector(
                          child: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: ColorStyle.pageBackgroundColor,
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(color: ColorHolder.line,width: 0.75),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                        color: getNodeSpeedColor(user?.network?.currentNode!= null ? user?.network?.currentNode["status"] - 1 : 3),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(width: 1,color: ColorStyle.white)
                                    ),
                                  ),
                                ),
                                SizedBox(width: 5,),
                                if(Global.profile.currentNetwork != null && Global.profile.currentNetwork!.currentNode != null) Text(Global.profile.currentNetwork!.currentNode['delayTime'].toString() + ' ms',style: TextStyle(fontSize: 12),),
                                if(Global.profile.currentNetwork == null || Global.profile.currentNetwork!.currentNode == null) Text('-- ms',style: TextStyle(fontSize: 12),),
                              ],
                            ),
                          ),
                          onTap: () async {
                            showSelectNode(context,nodeList,onSelect: (value){
                              setState(() {
                                user?.network?.currentNode = value;
                                Global.profile.currentNetwork?.rpcUrl = value["rpcUrl"];
                                Global.profile.currentNetwork?.currentNode = value;
                              });
                              getCoinsBalance();
                              Global.saveProfile();
                            });

                            // await Navigator.of(context!).pushNamed("select_node",arguments: {"network":currentNetwork});
                            // setState(() {
                            //   currentNetwork = Global.profile.currentNetwork;
                            // });
                            // checkNetwork();
                          },
                        ),
                        Container(width: 15,),
                        GestureDetector(
                          child: Image.asset("icon_scan.png".getAsset(),color: ColorHolder.icon,),
                          onTap: (){
                            toScanQRCode(context!);
                          },
                        ),
                        Container(width: 6,),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: ColorStyle.pageBackgroundColor,
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(10),topRight: Radius.circular(10))
                    ),
                    child: Column(
                      children: [


                        Container(
                          margin: EdgeInsets.all(Constant.pagePadding),
                          child: Column(
                            children: [

                              Row(
                                children: [
                                  Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text('EVM: '+ TextUtils.simplifyAddress2(user?.account?.getAddress()),style: TextStyle(color: ColorStyle.subTextColor),),
                                              Container(width: 5,),
                                              GestureDetector(
                                                child: Image.asset("images/icon_copy.png",color: ColorHolder.subText),
                                                onTap: (){
                                                  Clipboard.setData(ClipboardData(text:user?.account?.getAddress() ?? ""));
                                                  showSuccess(context, LanguageLocalizations.of(context).copy_success);
                                                },
                                              )
                                            ],
                                          ),
                                          Container(height: 5,),
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.baseline,
                                            textBaseline: TextBaseline.alphabetic,
                                            children: [
                                              Text("\$",style: TextStyle(fontSize: 30,fontWeight: FontWeight.normal),),
                                              Text((user?.account?.balance ?? "0.00"),style: TextStyle(fontSize: 30,fontWeight: FontWeight.normal),),
                                            ],
                                          )
                                        ],
                                      )
                                  ),
                                  SubButton(null,
                                      height: 34,
                                      borderRadius: BorderRadius.circular(50),
                                      padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                                      borderColor: ColorHolder.line,
                                      child: Row(
                                        children: [
                                          Image.asset("icon_warn_circle.png".getAsset()),
                                          Container(width: 4,),
                                          Text(LanguageLocalizations.of(context).wallet_manage),
                                        ],
                                      ),
                                      onTap: (){
                                        Navigator.of(context!).pushNamed("wallet_manage");
                                      }
                                  )


                                ],
                              ),
                              Container(height: 30),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  topTabItem("images/icon_transfer_out.png", LanguageLocalizations.of(context).send, () async {
                                    // Navigator.of(context!).pushNamed("transfer_account");
                                    await Navigator.of(context!).pushNamed("transfer_account_operation");
                                    getCoinsBalance();
                                  }),
                                  topTabItem("images/icon_transfer_in.png", LanguageLocalizations.of(context).receive, () {
                                    Navigator.of(context!).pushNamed("collection_address");
                                  },color: ColorStyle.themeColor),
                                  topTabItem("images/icon_token_quick.png", LanguageLocalizations.of(context).cross_chain, () async {
                                    await Navigator.of(context!).pushNamed("dapp_browser",arguments: {"url":'https://dealer.orbiter.finance/'});
                                  }),
                                  topTabItem("images/icon_token_safe.png", LanguageLocalizations.of(context).auth_check, () async {
                                    await Navigator.of(context!).pushNamed("dapp_browser",arguments: {"url":'https://revoke.cash/'});
                                  }),
                                  topTabItem("images/icon_dapp_more.png", LanguageLocalizations.of(context).more, () async {
                                    await Navigator.of(context!).pushNamed("dapp_browser",arguments: {"url":'https://dappso.com/'});
                                  }),

                                ],
                              ),
                              Container(height: 15),

                            ],
                          ),
                        ),

                        Container(height: 1,color: ColorStyle.lineColor,),

                        Container(height:5,),
                        // if(user?.account?.showBackupMnemonic == true && user?.account?.backedUp != true) Container(
                        //   padding: EdgeInsets.all(15),
                        //   child: Row(
                        //     crossAxisAlignment: CrossAxisAlignment.start,
                        //     children: [
                        //       Expanded(
                        //           child: Column(
                        //             crossAxisAlignment: CrossAxisAlignment.start,
                        //             children: [
                        //               Text(LanguageLocalizations.of(context).important_note,style: Constant.subText,),
                        //               Container(height: 6,),
                        //               Text(LanguageLocalizations.of(context).backup_mnemonic_to_safe,style: TextStyle(fontWeight: FontWeight.w500),),
                        //               Container(height: 20,),
                        //               GestureDetector(
                        //                 child: Row(
                        //                   children: [
                        //                     Text(LanguageLocalizations.of(context).immediately_backup,style: TextStyle(fontWeight: FontWeight.w600),),
                        //                     Image.asset("images/icon_arrow_right2.png")
                        //                   ],
                        //                 ),
                        //                 onTap: (){
                        //                   Navigator.of(context!).pushNamed("wallet_manage_detail",arguments: {"account":Global.profile.currentAccount});
                        //                 },
                        //               )
                        //             ],
                        //           )
                        //       ),
                        //       Container(width: 15,),
                        //       Row(
                        //         crossAxisAlignment: CrossAxisAlignment.start,
                        //         children: [
                        //           Align(
                        //             child: Image.asset("images/image_safe.png"),
                        //             alignment: Alignment.center,
                        //           ),
                        //           Align(
                        //             alignment: Alignment.topRight,
                        //             child: GestureDetector(
                        //               child:Image.asset("images/icon_close.png",color: ColorHolder.icon,),
                        //               onTap: (){
                        //                 user?.account?.showBackupMnemonic = false;
                        //                 Provider.of<UserModel>(context!, listen: false).account = user?.account;
                        //               },
                        //             ),
                        //           ),
                        //
                        //         ],
                        //       )
                        //
                        //
                        //     ],
                        //   ),
                        // ),

                        // if(user?.account?.showBackupMnemonic == true && user?.account?.backedUp != true)  Container(height: 1,color: ColorStyle.lineColor,),

                        Container(height: 15,),

                        Row(
                          children: [
                            // Container(
                            //   child: Column(
                            //     mainAxisSize: MainAxisSize.min,
                            //     children: [
                            //       ShaderMask(
                            //         child: Text(LanguageLocalizations.of(context).balance,style: TextStyle(fontSize: 18,fontWeight: FontWeight.w300,fontFamily: Global.fontFamily),),
                            //         shaderCallback: (Rect bounds) {
                            //           return LinearGradient(
                            //             colors: ColorStyle.buttonBackgroundColors,
                            //             begin: Alignment.centerLeft,
                            //             end: Alignment.centerRight,
                            //           ).createShader(bounds);
                            //         },
                            //         blendMode: BlendMode.srcIn,
                            //       ),
                            //
                            //     ],
                            //   ),
                            //   margin: EdgeInsets.only(left: 15,right: 15),
                            // ),
                            Row(
                              children: tabList.map((e) {
                                // return Expanded(
                                return GestureDetector(
                                  child: Container(
                                    padding: EdgeInsets.only(left: 10,top: 8,right: 10,bottom: 0),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: ColorStyle.white,
                                      // color: Colors.red,
                                    ),
                                    child: Column(
                                      // mainAxisSize: MainAxisSize.min,
                                      // crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(e,style: TextStyle(fontSize: 16,fontWeight: tabList.indexOf(e) == tabIndex ? FontWeight.bold : FontWeight.normal,color: tabList.indexOf(e) == tabIndex ? ColorStyle.black : ColorStyle.subTextColor,),textAlign: TextAlign.left,softWrap: false),
                                        Container(height: 10,),
                                        Container(width: 24,height: 2,color: tabList.indexOf(e) == tabIndex ? ColorStyle.black : ColorStyle.white,)
                                      ],
                                    ),
                                  ),
                                  onTap: (){
                                    setState(() {
                                      tabIndex = tabList.indexOf(e);
                                      _viewsSwiperController.move(tabIndex);
                                    });
                                  },
                                );
                                // );
                              }).toList(),
                            ),

                            Expanded(child: Container()),

                            GestureDetector(
                              child: Container(
                                width: 30,
                                height: 30,
                                margin: EdgeInsets.only(left: 15,right: 15),
                                alignment: Alignment.center,
                                child: Image.asset("images/icon_add.png",color: ColorHolder.icon,),
                              ),
                              onTap: () async {
                                await Navigator.of(context!).pushNamed("add_token");
                                await getCoins();
                              },
                            )

                          ],
                        ),

                        Expanded(
                            child: Swiper(
                              controller: _viewsSwiperController,
                              itemCount: views.length,
                              onIndexChanged: (index){
                                setState(() {
                                  tabIndex = index;
                                });
                              },
                              autoplay: false,
                              loop: false,
                              itemBuilder: (BuildContext context,int index){
                                return views[index];
                              },
                            )
                        )
                      ],
                    ),
                  )
              )

            ],
          ),
        ),
      );
    });
  }


  Widget tokenView(){
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        Expanded(
            child: RefreshListView(
              itemCount: coinList?.length,
              onInit: (widget) async {
                widget.setItemData(coinList);
              },
              onRefresh: (widget) async {
                await getCoins();
              },
              onLoadMore: (widget) async {

              },
              itemBuilder: (context,index){
                Coin? coin = coinList?[index];
                coin?.key = GlobalKey();
                if(coin == null) return Container();
                return SmartButton(
                  onPressed: (){
                    Navigator.of(context).pushNamed("transfer_account_list",arguments: {"coin":coin});
                  },
                  onLongPress: (){
                    showCoinMenu(coin);
                  },
                  height: 76,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(15),
                    key: coin.key,
                    child: Row(
                      children: [
                        CoinIcon(coin),
                        Container(width: 10,),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${coin?.coin}",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w400),),
                            coin!.usdtPrice != null ? Text("\$${ (double.parse(coin!.usdtPrice.toString()) > 0 ? double.parse(coin!.usdtPrice.toString()).toStringAsFixed(2) : coin?.usdtPrice) ?? 0}",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),) :
                            Text("\$0.00",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                          ],
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                        ),
                        Expanded(child: Container()),
                        Column(
                          children: [
                            Text("${simplifyTokenAmount(coin?.balance)?? 0}",style: TextStyle(fontSize: 18),),
                            Text("\$${coin?.getUSDTTotal()}",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor)),
                          ],
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
        )
      ],
    );

  }


  Widget nftView(){
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        Container(
          margin: EdgeInsets.all(Constant.pagePadding),
          child: Row(
            children: [
              // Text(LanguageLocalizations.of(context).balance,style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
              GestureDetector(
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  color: ColorStyle.white,
                  child:RotatedBox(
                    quarterTurns: nftReverse ? -2 : 0,
                    child: Image.asset("images/icon_sort.png",),
                  ),
                ),
                onTap: () async {
                  setState(() {
                    nftReverse = !nftReverse;
                    if(nftReverse){
                      nftList?.sort((a, b) => a!.sort!.compareTo(b!.sort!));
                    }else{
                      nftList?.sort((a, b) => b!.sort!.compareTo(a!.sort!));
                    }
                    views[1] = nftView();
                  });
                },
              ),
              Expanded(child: Container()),
              GestureDetector(
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  color: ColorStyle.white,
                  child: Image.asset("images/icon_add.png",),
                ),
                onTap: () async {
                  await Navigator.of(context).pushNamed("add_nft");
                  await getNftList();
                },
              )
            ],
          ),
        ),
        Expanded(
            child: RefreshListView(
              itemCount: nftList?.length,
              onInit: (widget) async {
                widget.setItemData(nftList);
              },
              onRefresh: (widget) async {
                await getNftList();
              },
              onLoadMore: (widget) async {

              },
              itemBuilder: (context,index){
                Nft? item = nftList?[index];
                if(item == null) return Container();
                return GestureDetector(
                  onTap: (){
                    // Navigator.of(context).pushNamed("nft_detail",arguments: {"coin":coin});
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(15),
                    color: ColorStyle.white,
                    child: Row(
                      children: [
                        NftIcon(item),
                        Container(width: 10,),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${item?.coin}",style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),),
                          ],
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                        ),
                        Expanded(child: Container()),
                        Column(
                          children: [
                            Text("${item?.cnyPrice ?? 0}",style: TextStyle(fontSize: 18),),
                          ],
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
        )
      ],
    );

  }


  Widget turnoverView(){
    return RefreshListView(
      itemCount: maps?.length,
      onInit: (widget) async {
        widget.setItemData(transferRecords);
      },
      onRefresh: (widget) async {
        transferPageNum = 1;
        await getTransactionList();
      },
      onLoadMore: (widget) async {
        transferPageNum++;
        await getTransactionList();
      },
      // itemBuilder: (context,index){
      //   TransferRecord? item = transferRecords?[index];
      //   if(item == null) return Container();
      //   return GestureDetector(
      //     onTap: (){
      //       Navigator.of(context).pushNamed("transfer_account_detail",arguments: {"coin":item.coinObj,"transferRecord":item});
      //     },
      //     child: Container(
      //       width: double.infinity,
      //       padding: EdgeInsets.only(left: 15,right: 15,bottom: 15),
      //       margin: EdgeInsets.only(bottom: 0,top: 20),
      //       decoration: BoxDecoration(
      //         color: ColorStyle.white,
      //         border: Border(bottom: BorderSide(width: 1,color: ColorStyle.lineColor))
      //       ),
      //       child: Row(
      //         children: [
      //           if(item.img != null) CoinIcon(item.coinObj,imgUrl: item.img.toString()),
      //           if(item.img == null) Container(
      //               child: Text("${item.coin?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 20,color: ColorStyle.white,fontWeight: FontWeight.bold),),
      //               width: 40,
      //               height: 40,
      //               alignment: Alignment.center,
      //               decoration: BoxDecoration(
      //                   color: ColorStyle.themeColor,
      //                   borderRadius: BorderRadius.circular(30)
      //               )
      //           ),
      //           Container(width: 10,),
      //           Expanded(
      //               child: Column(
      //                 children: [
      //                   Row(
      //                     children: [
      //                       Expanded(child: Text("${item?.type == "in" ? LanguageLocalizations.of(context).transfer_in : LanguageLocalizations.of(context).transfer_out} ${item?.coin}" ,style: TextStyle(fontWeight: FontWeight.normal,fontSize: 16),)),
      //                       Text("${item?.type == "in" ? "+" : "-"} ${simplifyTokenAmount(item?.amount.toString())}",style: TextStyle(fontWeight: FontWeight.normal,fontSize: 16),),
      //                     ],
      //                   ),
      //                   Row(
      //                     children: [
      //                       Icon(getIcon(item!.status!),color: getStatusColor(item!.status!),size: 14,),
      //                       Container(width: 5,),
      //                       Text(" ${"${item?.type == "in" ? "${TextUtils.simplifyAddress2(item?.fromAddress)}" : "${TextUtils.simplifyAddress2(item?.toAddress)}"} "}",style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
      //                       Expanded(child: Container()),
      //                       Text("${timestampToMMddHHmm(DateTime.parse(item.time!).millisecondsSinceEpoch)}",style: TextStyle(color: ColorStyle.subTextColor,fontSize: 14,),),
      //                     ],
      //                   )
      //                 ],
      //               )
      //           )
      //         ],
      //       ),
      //     ),
      //   );
      // },
        itemBuilder: (context,index){
          if(maps.length == 0){
            return Container();
          }
          String key = maps.keys.elementAt(index);
          List<TransferRecord>? list = maps[key];
          return Container(
            padding: EdgeInsets.all(15),
            child: Column(
              children: [
                Container(
                  child: Text(key,style: TextStyle(fontSize: 16,letterSpacing: 1.1),),
                  alignment: Alignment.centerLeft,
                  margin: EdgeInsets.only(bottom: 10,top: 10),
                ),
                ListView.builder(
                    itemCount: list?.length ?? 0,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemBuilder: (context,index){
                      var item = list?[index];
                      return GestureDetector(
                        onTap: (){
                          Navigator.of(context).pushNamed("transfer_account_detail",arguments: {"coin":item.coinObj,"transferRecord":item});
                        },
                        child: Container(
                          width: double.infinity,
                          color: ColorStyle.pageBackgroundColor,
                          margin: EdgeInsets.only(bottom: 10,top: 10),
                          child: Row(

                            children: [
                              Stack(
                                children: [
                                  Container(
                                    child: Image.asset(item?.type == "in" ?  "images/icon_transfer_in.png" : "images/icon_transfer_out.png",color: ColorHolder.icon,),
                                    padding: EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                        border: Border.all(color: ColorHolder.line,width: Constant.lineHeight),
                                        borderRadius: BorderRadius.circular(50)
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: CoinIcon(item?.coinObj,width: 14,height: 14,coinName: item!.coin.toString()),
                                  ),
                                ],
                              ),
                              Container(width: 10,),
                              Expanded(
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                              child: Row(
                                                children: [
                                                  // Text("${item?.type == "in" ?  LanguageLocalizations.of(context).transfer_in : LanguageLocalizations.of(context).transfer_out} " ,style: TextStyle(fontWeight: FontWeight.normal,fontSize: 16,color: item?.type == "in" ? ColorStyle.upBlue : Colors.red),),
                                                  Text("${TextUtils.simplifyAddress(item?.fromAddress,decimal: 8)}",style: TextStyle(fontSize: 14,color: ColorStyle.black.withOpacity(0.7)),),
                                                  GestureDetector(
                                                    child: Container(
                                                      color: Colors.transparent,
                                                      padding: EdgeInsets.symmetric(vertical: 2,horizontal: 3),
                                                      child: Image.asset('images/icon_copy3.png',color: ColorStyle.black,),
                                                    ),
                                                    onTap: (){
                                                      Clipboard.setData(ClipboardData(text:item!.fromAddress!));
                                                      showSuccessTop(context, LanguageLocalizations.of(context).copy_success,item!.fromAddress!);
                                                    },
                                                  ),
                                                ],
                                              )
                                          ),
                                          Text("${item?.type == "in" ? "+" : "-"} ${simplifyTokenAmount(item!.amount.toString()) ?? 0} ${item?.coin}",style: TextStyle(fontWeight: FontWeight.normal,color: item.type == "in" ? ColorStyle.upBlue : Colors.red,fontSize: 16),),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Icon(getIcon(item!.status!),color: getStatusColor(item!.status!),size: 14,),
                                          Container(width: 5,),
                                          Text("${item?.type == "in" ? LanguageLocalizations.of(context).receive : LanguageLocalizations.of(context).send } · ${timestampToHM(DateTime.parse(item!.time!).millisecondsSinceEpoch)}",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                          // Expanded(child: Container()),
                                          // Text("\$${((coin?.usdtPrice ?? 0.0) * item.amount!).toStringAsFixed(2)}",style: TextStyle(color: ColorStyle.subTextColor,fontSize: 14,),),
                                        ],
                                      )
                                    ],
                                  )
                              )
                            ],
                          ),
                        ),
                      );
                    }
                )
              ],
            ),
          );
        }
    );
  }


  Widget topTabItem(String image,String title,GestureTapCallback onTap,{Color? color}){
    return GestureDetector(
        child: Container(
          color: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                    border: Border.all(width: 1,color: ColorStyle.lineColor),
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(50)
                ),
                child: Image.asset(image,color: ColorHolder.icon,),
              ),
              Container(height: 6,),
              Text(title,style: TextStyle(fontSize: 12),),
            ],
          ),
        ),
        onTap: onTap
    );
  }


  void selectNetwork(){
    showSelectNetwork(context, onSelect: (value) async {
      Provider.of<UserModel>(context, listen: false).network = value;
      Global.saveProfile();
      await getNodeList();
      DappService.reload();
      getTransactionList();
      await getCoins();
    });
  }

  void selectAccount(){
    showSelectAccount( context, onSelect: (value) async {
      // print("selectAccount:"+ value!.getAddress()!);
      await DBManager.saveAccount(value);
      Provider.of<UserModel>(context, listen: false).account = value;
      WebSocketManager.login(context);
      DappService.reload();
      transferPageNum = 1;
      getTransactionList();
      await getCoins();
    });
  }


  void checkNetwork() async {
    if(Global.profile.currentNetwork == null)return;
    int status = await Web3Wallet.getNetworkStatus(Global.profile.currentNetwork !);
    Provider.of<UserModel>(context, listen: false).network = Global.profile.currentNetwork;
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
        checkNetwork();
      }
    }catch(e){
      // showError(context, e.toString());
    }
  }


  Future<void> getMainCoin() async {
    try{
      if(Global.profile.coinMap != null){
        var list = Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()];
        list?.forEach((element) {
          element?.getCacheBalance();
        });
        setState(() {
          coinList = list;
          views[0] = tokenView();
          views = views;
        });
      }
      // print("拿到余额000000000000000000拿到余额000000000000000000拿到余额000000000000000000拿到余额000000000000000000拿到余额000000000000000000拿到余额000000000000000000");
      // print(coinList![0]!.balance!.toString());

      // 先判断是否有主币，否则再调用接口

      var coin = await Api(context).coinMain(Global.profile.currentNetwork?.chainNum);
      if(coin != null){
        coin.coinType = 1;
        List<Coin?>? list = Global.profile.getCoins();
        if(list == null){
          list = [];
        }
        bool haveMain = false;
        list.forEach((element) {
          if(element?.coinType == 1){
            haveMain = true;
            coin.balance = element?.balance;
            list![list.indexOf(element)] = coin;
          }
        });
        if(haveMain == false){
          list.add(coin);
        }
        if(Global.profile.coinMap  == null){
          Global.profile.coinMap = {};
        }
        Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()] = list;
        // await getHotCoins();
        Global.saveProfile();
        setState(() {
          coinList = list;
          views[0] = tokenView();
          views = views;
        });
      }
    }catch(e){
      // showError(context, e.toString());
    }
  }

  Future<void> getCoins() async {
    if(Global.profile.coinMap != null){
      var list = Global.profile.coinMap?[Global.profile.currentNetwork?.chainNum.toString()];
      if(list != null){
        // List<Coin?> newList = [];
        // list.forEach((element1) {
        //   bool have = false;
        //   newList.forEach((element2) {
        //     if(element1?.chainNum == element2?.chainNum){
        //       have = true;
        //     }
        //   });
        //   if(!have){
        //     newList.add(element1);
        //   }
        // });
        // Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()] = newList;
        // Global.saveProfile();
        setState(() {
          coinList = list;
          views[0] = tokenView();
          views = views;
        });
      }
    }
    checkNetwork();
    await getMainCoin();
    await getCoinsBalance();
  }



  Future<void> getCoinsBalance() async {
    var tempBalance = 0.0;
    var tempCount = 0;
    tokenReverse = false;
    try{
      coinList?.sort((a, b) {
        if(a?.coinType == 1){
          return -1;
        }
        return (b!.getUsdtPrice()*double.parse(b.balance.toString())).compareTo(a!.getUsdtPrice()*double.parse(a.balance.toString()));
      });
    }catch(e){
      print(e);
    }
    if(coinList == null || coinList?.length == 0){
      Global.profile.currentAccount?.balance = Decimal.parse(tempBalance.toString()).toString();
      if (mounted) {
        setState(() {
          views[0] = tokenView();
          views = views;
        });
      }
    }else{
      for (Coin? element in coinList!) {
        var balance = await element?.getBalance(Global.profile.currentNetwork, Global.profile.currentAccount);
        element?.setCacheBalance();
        tempCount++;
        var usdtTotal = double.parse(element!.getUSDTTotal());
        tempBalance = (tempBalance + usdtTotal);
        if(tempCount == coinList!.length){
          Global.profile.currentAccount?.balance = Decimal.parse(tempBalance.toString()).toStringAsFixed(2);
          Provider.of<UserModel>(context, listen: false).account = Global.profile.currentAccount;
          setState(() {
            views[0] = tokenView();
            views = views;
          });

        }
      }
      getAllAccountBalance();
    }

  }

  void getAllAccountBalance() async {
    List<Object?>? list = await DBManager.getConfig(DBManager.KEY_ACCOUNT);
    list?.forEach((element) async {
      if(element is String){
        // print("getAccountList $element");
        Account account = Account.fromJson(jsonDecode(element));
        await account.getCoinBalance();
        DBManager.saveAccount(account);
      }
    });
  }


  Future<void> getNftList() async {
    if(Global.profile.nftMap != null){
      var list = Global.profile.nftMap?[Global.profile.currentNetwork?.chainNum.toString()];
      if(list != null){
        setState(() {
          nftList = list;
          if(nftList != null){
            if(nftReverse){
              nftList?.sort((a, b) => a!.sort!.compareTo(b!.sort!));
            }else{
              nftList?.sort((a, b) => b!.sort!.compareTo(a!.sort!));
            }
          }
          views[1] = nftView();
          views = views;
        });
      }
    }
  }

  Future<void> getHotNftList() async {
    try{
      var result = await Api(context).coinHotNftList(Global.profile.currentNetwork?.chainNum);
      if(Global.profile.nftMap == null){
        Global.profile.nftMap = {};
      }
      Global.profile.nftMap?[Global.profile.currentNetwork!.chainNum!.toString()] = result;
      setState(() {
        nftList = result;
        if(nftReverse){
          nftList?.sort((a, b) => a!.sort!.compareTo(b!.sort!));
        }else{
          nftList?.sort((a, b) => b!.sort!.compareTo(a!.sort!));
        }
      });
    }catch(e){
      // showError(context, e.toString());
    }
  }


  Future<void> getHotCoins() async {
    List<Coin?>? list = Global.profile.getCoins();
    bool have = false;
    list?.forEach((element) {
      if(element?.coin == "USDT"){
        have = true;
      }
    });
    coinList?.forEach((element) {
      if(element?.coin == "USDT"){
        have = true;
      }
    });
    if(!have){
      try{
        var result = await Api(context).coinHotList(Global.profile.currentNetwork?.chainNum);
        if(result != null){
          result.forEach((element) {
            if(element?.coin == "USDT"){
              if(list != null){
                list?.add(element);
              }else{
                list = [];
                list?.add(element);
              }
            }

          });
        }
        Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()] = list;
        Global.saveProfile();
        setState(() {
          coinList = list;
          views[0] = tokenView();
          views = views;
        });
      }catch(e){
      }
    }

  }


  Future<void> getTransactionList() async {
    try{
      var result = await Api(context).transactionListV2(chainNum: Global.profile.currentNetwork?.chainNum,address: Global.profile.currentAccount?.address,contractAddress: "0x",type: null,pageNum: transferPageNum);
      result?.forEach((element) {
        coinList?.forEach((coin) {
          if(coin?.coin == element?.coin){
            element?.coinObj = coin;
          }
        });
      });
      setState(() {
        // if(transferPageNum == 1){
        //   transferRecords = result;
        // }else{
        //   transferRecords?.addAll(result!);
        //   transferRecords = transferRecords;
        // }
        // views[1] = turnoverView();

        if(transferPageNum == 1){
          maps.clear();
          views[1] = turnoverView();
        }
      });
      result?.forEach((element) {
        if(element != null){
          var time = timestampToMD(DateTime.parse(element.time!).millisecondsSinceEpoch);
          var list = maps[time];
          if(list == null){
            list = [];
          }
          list.add(element);
          setState(() {
            maps[time] = list!;
            views[1] = turnoverView();
          });
        }
      });
    }catch(e){
      // showError(context, e.toString());
    }
  }


  Future<void> getNodeList() async {
    try{
      var result = await Api().chainNodeList(Global.profile.currentNetwork?.chainNum);
      setState(() {
        try{
          if(Global.profile.currentNetwork?.currentNode == null){
            Global.profile.currentNetwork?.rpcUrl = result[0]["rpcUrl"];
            Global.profile.currentNetwork?.currentNode = result[0];
            Provider.of<UserModel>(context, listen: false).network = Global.profile.currentNetwork;
          }else{
            (result as List).forEach((element) {
              if(Global.profile.currentNetwork?.currentNode["id"] == element["id"]){
                Global.profile.currentNetwork?.rpcUrl = element["rpcUrl"];
                Global.profile.currentNetwork?.currentNode = element;
                Provider.of<UserModel>(context, listen: false).network = Global.profile.currentNetwork;
              }
            });
          }
        }catch(e){
          print(e);
        }
        nodeList = result;
      });
    }catch(e){
      print(e);
    }
  }



  String getGreetings(){
    var words = [LanguageLocalizations.of(context).good_morning,LanguageLocalizations.of(context).good_noon,LanguageLocalizations.of(context).good_afternoon,LanguageLocalizations.of(context).good_evening];
    var hour = DateTime.now().hour;
    if(hour < 5){
      return words[3];
    }
    if(hour < 11){
      return words[0];
    }
    if(hour < 13){
      return words[1];
    }
    if(hour < 19){
      return words[2];
    }
    return words[3];
  }


  IconData getIcon(int status){
    var colors = [Icons.cached,Icons.done,Icons.clear,Icons.clear,];
    return colors[status];
  }

  Color getStatusColor(int status){
    var colors = [ColorStyle.hintTextColor,ColorStyle.green,ColorStyle.red,ColorStyle.red];
    return colors[status];
  }


  void showCoinMenu(Coin? coin){
    menu = PopupMenu(
        config: MenuConfig(
          itemHeight: 50,
          type: MenuType.grid,
          backgroundColor: ColorHolder.card,
          lineColor: ColorStyle.lineColor,
        ),
        items: [
          MenuItem(title: LanguageLocalizations.of(context).delete,textStyle: TextStyle(color: ColorStyle.black,fontSize: 14)),
        ],
        onClickMenu: (item) async {
          if(item.menuTitle == LanguageLocalizations.of(context).delete){
            List<Coin?>? list = Global.profile.getCoins();
            if(list != null){
              Coin? c;
              for(var element in list){
                if(element?.contractAddress == coin?.contractAddress){
                  c = element;
                }
              }
              list.remove(c);
              setState(() {
                coinList = list;
                views[0] = tokenView();
                views = views;
              });
            }
            Global.saveProfile();
          }

        },
        onDismiss: (){

        },
        context: context);

    menu?.show(widgetKey: coin?.key);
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


