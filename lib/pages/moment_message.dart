import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/moments_service.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/contact.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';

import 'package:image_picker/image_picker.dart';
import 'package:popup_menu/popup_menu.dart';
import 'package:provider/provider.dart';
import 'package:rich_text_view/rich_text_view.dart';
import 'package:uuid/uuid.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

import '../common/bottom_sheet.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/moment.dart';
import '../models/session.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/smart_text_field.dart';


class MomentMessageScreen extends StatefulWidget {

  MomentMessageScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _MomentMessageScreenState();

}

class _MomentMessageScreenState extends State<MomentMessageScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List messages = [];
  var returnValue = false;
  PopupMenu? menu;
  Contact? _contact;
  int pageNum = 1;

  @override
  void initState() {
    super.initState();
    _contact = widget.arguments?["contact "];
    clearMomentsMsgCount();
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
          title: LanguageLocalizations.of(context).message,
          actions: [
            GestureDetector(
              child: Container(
                child: Text(LanguageLocalizations.of(context).clean,),
                padding: EdgeInsets.only(left: 15,right: 15),
                alignment: Alignment.center,
              ),
              onTap: () async {
                showConfirmDialog(context, LanguageLocalizations.of(context).sure_clean_message,callback: () async {
                  try{
                    showLoading(context);
                    await Api(context).friendCircleMsgClear(address: Global.profile.currentAccount?.address,);
                    await getMessages();
                    Navigator.of(context).pop();
                  }catch(e){
                    Navigator.of(context).pop();
                    print(e);
                  }
                });
              },
            )
          ]
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: RefreshListView(
            itemCount: messages.length,
            onInit: (widget) async {
              await getMessages();
              widget.setItemData(messages);
            },
            onRefresh: (widget) async {
              pageNum = 1;
              await getMessages();
            },
            onLoadMore: (widget) async {
              pageNum++;
              await getMessages();
            },
            itemBuilder: (context,index){
              var item = messages[index];
              Contact contact = Contact();
              contact.address = item["address"];
              contact.avatar = item["avatar"];
              contact.nickname = item["nickName"];
              var imageList = item["imageList"] as List;
              return GestureDetector(
                onTap: () async {
                  try{
                    showLoading(context);
                    var moment = await Api(context).friendCircleDetail(address: Global.profile.currentAccount?.address,
                      circleId: item["circleId"],
                    );
                    Navigator.of(context).pop();
                    var result = await Navigator.of(context).pushNamed("moment_detail",arguments: {"moment":moment});
                    if(result == true){
                      getMessages();
                    }
                  }catch(e){
                    Navigator.of(context).pop();
                    print(e);
                  }
                },
                child: Container(
                  padding: EdgeInsets.only(left: 15,right: 15,top: 5),
                  height: 70,
                  margin: EdgeInsets.only(bottom: 10),
                  color: ColorStyle.cardBackgroundColor,
                  child: Row(
                    children: [
                      Container(
                        height: 70,
                        child: ContactAvatar(contact,width: 40,height: 40),
                        alignment: Alignment.topCenter,
                      ),
                      Container(width: 15,),
                      Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                                border: Border(bottom: BorderSide(color: ColorStyle.lineColor,width: 1))
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        GestureDetector(
                                          child: Text(item["address"] == Global.profile.currentAccount?.address ? LanguageLocalizations.of(context).me :item["nickName"],style: TextStyle(fontSize: 16,color: ColorStyle.white,fontWeight: FontWeight.bold),),
                                          onTap: (){
                                            Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                          },
                                        ),
                                        if(item["msgType"] == 1) Image.asset("images/icon_moment_heart.png",color: ColorStyle.white,),
                                        if(item["msgType"] == 2 && TextUtils.isEmpty(item["toAddress"]) == true) Text(item["content"] ,maxLines: 1,overflow: TextOverflow.ellipsis,),
                                        if(item["msgType"] == 2 && TextUtils.isEmpty(item["toAddress"]) == false) Row(
                                          children: [
                                            GestureDetector(
                                              child: Container(
                                                child: Text(LanguageLocalizations.of(context).reply,),
                                              ),
                                            ),
                                            GestureDetector(
                                              child: Container(
                                                child: Text(item["toAddress"] == Global.profile.currentAccount?.address ? LanguageLocalizations.of(context).me :item["toNickName"],style: TextStyle(color: ColorStyle.white),),
                                              ),
                                              onTap: (){
                                                Contact toContact = Contact();
                                                toContact.address = item["toAddress"];
                                                toContact.nickname = item["toNickName"];
                                                toContact.avatar = item["toAvatar"];
                                                Navigator.of(context).pushNamed("contact_info",arguments: {"contact":toContact});
                                              },
                                            ),
                                            Container(
                                              padding: EdgeInsets.only(right: 2),
                                              child: Text(":",style: TextStyle(color: ColorStyle.white),),
                                            ),
                                            Expanded(child: Container(
                                              child: Text(item["content"] ,maxLines: 1,overflow: TextOverflow.ellipsis,),
                                            ),)
                                          ],
                                        ),
                                        Text(timestampToYMDHMS(DateTime.parse(item["createTime"]).millisecondsSinceEpoch)),
                                      ],
                                    )
                                ),
                                Container(width: 15,),
                                if(imageList.length > 0)CachedNetworkImage(
                                  width: 50,
                                  height: 50,
                                  imageUrl: imageList[0],
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Icon(Icons.image),
                                  errorWidget: (context, url, error) => Icon(Icons.image),
                                )
                              ],
                            ),
                          )
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        )
    );

  }


  void showMomentMenu(Moment moment){
    menu = PopupMenu(
        config: MenuConfig(
          itemHeight: 44,
          itemWidth: 80,
          type: MenuType.grid,
          backgroundColor: ColorStyle.white,
          lineColor: ColorStyle.lineColor,
        ),
        items: [
          if(moment.likeList != null && jsonEncode(moment.likeList).contains(Global.profile.currentAccount!.address!)) MenuItem(title: LanguageLocalizations.of(context).cancel,image: Image.asset("images/icon_moment_red_heart.png"),textStyle: TextStyle(color: ColorStyle.black,fontSize: 14)),
          if(moment.likeList == null || !jsonEncode(moment.likeList).contains(Global.profile.currentAccount!.address!))MenuItem(title: LanguageLocalizations.of(context).moment_like,image: Image.asset("images/icon_moment_heart.png",color: ColorStyle.mainTextColor,),textStyle: TextStyle(color: ColorStyle.black,fontSize: 14)),
          MenuItem(title: LanguageLocalizations.of(context).comment,image: Image.asset("images/icon_remark.png",color: ColorStyle.mainTextColor,),textStyle: TextStyle(color: ColorStyle.black,fontSize: 14)),
        ],
        onClickMenu: (item) async {
          if(item.menuTitle == LanguageLocalizations.of(context).cancel){

          }
          if(item.menuTitle == LanguageLocalizations.of(context).moment_like){

          }
          if(item.menuTitle == LanguageLocalizations.of(context).comment){

          }

        },
        onDismiss: (){

        },
        context: context);

    menu?.show(widgetKey: moment.key);
  }


  Future<void> getMessages() async {
    try{
      var result = await Api(context).friendCircleMsgList(address: Global.profile.currentAccount?.address);
      messages.clear();
      setState(() {
        messages.addAll(result);
      });
    }catch(e){
      print(e);
    }

  }

  void clearMomentsMsgCount() async {
    try{
      await Api().friendCircleMsgRead(address: Global.profile.currentAccount?.address);
      Global.profile.currentAccount?.momentsNewsCount = null;
      Global.profile.currentAccount?.momentsNewsList = null;
      Provider.of<UserModel>(context, listen: false).account = Global.profile.currentAccount;
      Global.saveProfile();
    }catch(e){

    }
  }

}
