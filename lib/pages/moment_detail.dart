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
import 'package:rich_text_view/rich_text_view.dart';
import 'package:uuid/uuid.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

import '../common/bottom_sheet.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/moment.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/smart_text_field.dart';


class MomentDetailScreen extends StatefulWidget {

  MomentDetailScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _MomentDetailScreenState();

}

class _MomentDetailScreenState extends State<MomentDetailScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  Moment? moment;
  var returnValue = false;
  PopupMenu? menu;

  @override
  void initState() {
    super.initState();
    moment = widget.arguments?["moment"];
    moment?.commentList?.forEach((comment) {
      comment["key"] = GlobalKey();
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
          title: LanguageLocalizations.of(context).detail,
          returnValue: returnValue,
          actions: [
            if(moment!.isSelfSend())Container(
              child: IconButton(
                icon: Icon(Icons.more_horiz,color: ColorStyle.black,),
                onPressed: (){
                  showSelectItem(context,"",items: [LanguageLocalizations.of(context).change_visible],callback: (value) async {
                    Navigator.of(context).pop();
                    if(value == LanguageLocalizations.of(context).change_visible){
                      List<Session?>? contacts = [];
                      if(moment!.members!= null){
                        for(var member in moment!.members!){
                          Global.sessions?.forEach((element) {
                            if(member == element.contact){
                              contacts.add(element);
                            }
                          });
                        }
                      }
                      var result = await Navigator.of(context).pushNamed("moment_visibility",arguments: {"visibility":moment!.areType! - 1,"contacts":contacts,"modify":true});
                      if(result != null && result is Map){
                        try{
                          showLoading(context);
                          List<String?>? users = [];
                          result["contacts"].forEach((element) {
                            users.add(element?.contact);
                          });
                          await Api().friendCircleAreTypeUpdate(address: Global.profile.currentAccount?.address,id: moment!.id,areType: result["visibility"] + 1,members: users);
                          Navigator.of(context).pop();
                          setState(() {
                            moment?.areType = result["visibility"] + 1;
                            moment?.members = users;
                            returnValue = true;
                          });
                        }catch(e){
                          Navigator.of(context).pop();
                        }
                      }

                    }
                  });
                },
              ),
            ),
          ]
        ).init(context),
        backgroundColor: ColorStyle.white,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        child: MomentAvatar(moment,width: 50,height: 50,radius: 50),
                        onTap: (){
                          Contact contact = Contact();
                          contact.address = moment?.address;
                          contact.nickname = moment?.nickName;
                          contact.avatar = moment?.avatar;
                          Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                          // Navigator.of(context).pushNamed("moments_of_user",arguments: {"user":Global.profile.currentAccount});
                        },
                      ),
                      Container(width: 10,),
                      Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(height: 4,),
                              Text(moment!.nickName ?? "",style: TextStyle(fontSize: 16,color: ColorStyle.textBlue,fontWeight: FontWeight.bold),),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.only(top: 6,bottom: 10),
                                child: RichTextView(
                                  text: moment?.content ?? "",
                                  supportedTypes: [
                                    UrlParser(onTap: (url) {
                                      Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":url.value});
                                    }),
                                  ],
                                  style: TextStyle(color: ColorStyle.mainTextColor,fontSize: 16),
                                  truncate: true,
                                  selectable: false,
                                  maxLines: 6,
                                  viewMoreText: LanguageLocalizations.of(context).full_text,
                                  viewLessText: LanguageLocalizations.of(context).fold,
                                  linkStyle: TextStyle(color: ColorStyle.themeColor),
                                  viewMoreLessStyle: TextStyle(color: ColorStyle.textBlue),
                                ),
                              ),
                            ],
                          )
                      )
                    ],
                  ),

                  if(moment != null)Container(
                    child: GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      crossAxisSpacing: 5,
                      mainAxisSpacing: 5,
                      physics: NeverScrollableScrollPhysics(),
                      children: moment!.imageList!.map((e){
                        return Container(
                          child: GestureDetector(
                            child: CachedNetworkImage(
                              width: (MediaQuery.of(context).size.width - 100+10)/3,
                              height: (MediaQuery.of(context).size.width - 100+10)/3,
                              imageUrl: e,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Icon(Icons.image),
                              errorWidget: (context, url, error) => Icon(Icons.image),
                            ),
                            onTap: (){
                              Navigator.of(context).pushNamed("photo_view",arguments: {"url":moment!.imageList,"index":moment!.imageList!.indexOf(e!)});
                            },
                          ),
                        );
                      }).toList(),
                    ),
                    margin: EdgeInsets.only(left: 60),
                  ),

                  Container(height: 10,),

                  if(moment != null)Container(
                    margin: EdgeInsets.only(left: 60),
                    child: Row(
                      children: [
                        Text(LanguageLocalizations.of(context).publish_time + " " + (moment!.isToday() ? timestampToHM(DateTime.parse(moment!.createTime!).millisecondsSinceEpoch) : timestampToYMDHM(DateTime.parse(moment!.createTime!).millisecondsSinceEpoch)),style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                        Container(width: 6,),
                        if((moment?.areType == 3 || moment?.areType == 4) && moment?.isSelfSend() == true) Container(
                          child: Icon(Icons.people,size: 18,color: ColorStyle.subTextColor,),
                          margin: EdgeInsets.only(right: 6),
                        ),
                        if(moment?.areType == 2 && moment?.isSelfSend() == true) Container(
                          child: Icon(Icons.lock,size: 18,color: ColorStyle.subTextColor,),
                          margin: EdgeInsets.only(right: 6),
                        ),
                        if(moment?.address == Global.profile.currentAccount?.address) GestureDetector(
                          child: Image.asset("images/icon_moment_delete.png"),
                          onTap: (){
                            showConfirmDialog(context, LanguageLocalizations.of(context).confirm_delete_moment,callback: () async {
                              try{
                                showLoading(context);
                                await Api().friendCircleDel(address: Global.profile.currentAccount?.address,id: moment!.id);
                                Navigator.of(context).pop();
                              }catch(e){
                                Navigator.of(context).pop();
                              }

                            });
                          },
                        ),

                        Expanded(child: Container()),
                        GestureDetector(
                          child: Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                color: ColorStyle.gray
                            ),
                            child: Row(
                              children: [
                                Container(width: 4,height: 4,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: ColorStyle.subTextColor
                                  ),
                                ),
                                Container(width: 5,),
                                Container(width: 4,height: 4,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: ColorStyle.subTextColor
                                  ),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(8),
                            key: moment?.key,
                          ),
                          onTap: (){
                            showMomentMenu(moment!);
                          },
                        )
                      ],
                    ),
                  ),


                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(top: 10,left: 60),
                    decoration: BoxDecoration(
                      color: ColorStyle.gray,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Column(
                      children: [
                        if(moment?.likeList != null && moment!.likeList!.length >0) Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: EdgeInsets.only(top: 8,right: 10),
                                child: Image.asset("images/icon_moment_heart.png",color: ColorStyle.textBlue,),
                              ),
                              Expanded(
                                  child: Wrap(
                                    spacing: 5,
                                    runSpacing: 5,
                                    children: moment!.likeList!.map((e) {
                                      Contact contact = Contact();
                                      contact.address = e["address"];
                                      contact.nickname = e["nickName"];
                                      contact.avatar = e["avatar"];
                                      return Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          GestureDetector(
                                            child: ContactAvatar(contact,width: 30,height: 30),
                                            onTap: (){
                                              Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                            },
                                          )
                                        ],
                                      );
                                    }).toList(),
                                  )
                              )
                            ],
                          ),
                        ),
                        if(moment?.commentList != null && moment!.commentList!.length >0) Container(
                          height: 1,
                          color: ColorStyle.lineColor,
                        ),
                        if(moment?.commentList != null && moment!.commentList!.length >0) Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: EdgeInsets.only(top: 20,right: 10,left: 10),
                              child: Image.asset("images/icon_remark.png",color: ColorStyle.textBlue,),
                            ),
                            Expanded(
                                child: Container(
                                  padding: EdgeInsets.only(top: 10,bottom: 10,right: 10),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: moment!.commentList!.map((e) {

                                      Contact contact = Contact();
                                      contact.address = e["address"];
                                      contact.nickname = e["nickName"];
                                      contact.avatar = e["avatar"];

                                      return Container(
                                        key: e["key"],
                                        child: SmartButton(
                                          alignment: Alignment.topLeft,
                                          backgroundColor: ColorStyle.gray,
                                          minimumSize: Size.zero,
                                          onPressed: (){
                                            showEnterContent(context,hintText: LanguageLocalizations.of(context).reply + "${e["nickName"]}：",onConfirm: (value){
                                              comment(moment?.id, value, e["address"]);
                                            });
                                          },
                                          onLongPress: (){
                                            showCommentMenu(e);
                                          },
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                child: GestureDetector(
                                                  child: ContactAvatar(contact,width: 30,height: 30),
                                                  onTap: (){
                                                    Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                                  },
                                                ),
                                                margin: EdgeInsets.only(right: 5,top: 6),
                                              ),
                                              Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      GestureDetector(
                                                        child: Container(
                                                          padding: EdgeInsets.only(top: 3),
                                                          child: Text(e["address"] == Global.profile.currentAccount?.address ? LanguageLocalizations.of(context).me :e["nickName"],style: TextStyle(color: ColorStyle.textBlue),),
                                                        ),
                                                        onTap: (){
                                                          Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                                        },
                                                      ),
                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          if(TextUtils.isEmpty(e["toAddress"]) == false) GestureDetector(
                                                            child: Container(
                                                              padding: EdgeInsets.only(top: 3),
                                                              child: Text(LanguageLocalizations.of(context).reply,),
                                                            ),
                                                          ),
                                                          if(TextUtils.isEmpty(e["toAddress"]) == false) GestureDetector(
                                                            child: Container(
                                                              padding: EdgeInsets.only(top: 3),
                                                              child: Text(e["toAddress"] == Global.profile.currentAccount?.address ? LanguageLocalizations.of(context).me :e["toNickName"],style: TextStyle(color: ColorStyle.textBlue),),
                                                            ),
                                                            onTap: (){
                                                              Contact contact = Contact();
                                                              contact.address = e["toAddress"];
                                                              contact.nickname = e["toNickName"];
                                                              contact.avatar = e["toAvatar"];
                                                              Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                                            },
                                                          ),
                                                          if(TextUtils.isEmpty(e["toAddress"]) == false)Container(
                                                            padding: EdgeInsets.only(top: 3,right: 2),
                                                            child: Text(":",style: TextStyle(color: ColorStyle.textBlue),),
                                                          ),
                                                          Expanded(child: Container(
                                                            child: Text(e["content"],textAlign: TextAlign.start,),
                                                            padding: EdgeInsets.only(top: 3,bottom: 3),
                                                          ),)
                                                        ],
                                                      )
                                                    ],
                                                  )
                                              )
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                )
                            )
                          ],
                        ),

                      ],
                    ),
                  ),

                ],
              ),
            ),
          ),
        )
    );

  }


  Future<void> like(int? circleId,bool add) async {
    try{
      showLoading(context);
      var result = await Api(context).friendCircleLike(address: Global.profile.currentAccount?.address,
        circleId: circleId,
        add: add,
      );
      await getMoment();
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }

  }


  Future<void> comment(int? circleId,String?  content,String?  toAddress) async {
    try{
      showLoading(context);
      var result = await Api(context).friendCircleCommentAdd(address: Global.profile.currentAccount?.address,
        circleId: circleId,
        content: content,
        toAddress: toAddress,
      );
      await getMoment();
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }

  Future<void> commentDel(int? id) async {
    try{
      showLoading(context);
      var result = await Api(context).friendCircleCommentDel(address: Global.profile.currentAccount?.address,
        id: id,
      );
      await getMoment();
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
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
            like(moment.id, false);
          }
          if(item.menuTitle == LanguageLocalizations.of(context).moment_like){
            like(moment.id, true);
          }
          if(item.menuTitle == LanguageLocalizations.of(context).comment){
            showEnterContent(context,onConfirm: (value){
              comment(moment.id, value, null);
            });
          }

        },
        onDismiss: (){

        },
        context: context);

    menu?.show(widgetKey: moment.key);
  }

  void showCommentMenu(dynamic comment){
    menu = PopupMenu(
        config: MenuConfig(
          itemHeight: 44,
          itemWidth: 80,
          type: MenuType.grid,
          backgroundColor: ColorStyle.white,
          lineColor: ColorStyle.lineColor,
        ),
        items: [
          if(comment["address"] == Global.profile.currentAccount?.getAddress()) MenuItem(title: LanguageLocalizations.of(context).delete,image: Image.asset("images/icon_moment_delete.png",color: ColorStyle.mainTextColor,),textStyle: TextStyle(color: ColorStyle.black,fontSize: 14)),
          MenuItem(title: LanguageLocalizations.of(context).copy,image: Image.asset("images/icon_moment_copy.png",color: ColorStyle.mainTextColor,),textStyle: TextStyle(color: ColorStyle.black,fontSize: 14)),
        ],
        onClickMenu: (item) async {
          if(item.menuTitle == LanguageLocalizations.of(context).delete){
            commentDel(comment["id"]);
          }
          if(item.menuTitle == LanguageLocalizations.of(context).copy){
            Clipboard.setData(ClipboardData(text:comment["content"]));
            showSuccess(context, LanguageLocalizations.of(context).copy_success);
          }

        },
        onDismiss: (){

        },
        context: context);

    menu?.show(widgetKey: comment["key"]);
  }



  Future<void> getMoment() async {
    try{
      var result = await Api(context).friendCircleDetail(address: Global.profile.currentAccount?.address,
        circleId: moment?.id,
      );
      setState(() {
        moment = result;
      });
      returnValue = true;
      MomentsService.sendMomentNotification(moment);
    }catch(e){
      print(e);
    }

  }



}
