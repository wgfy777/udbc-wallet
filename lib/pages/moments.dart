import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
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

import 'package:popup_menu/popup_menu.dart';
import 'package:provider/provider.dart';
import 'package:rich_text_view/rich_text_view.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/moments_service.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/moment.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/smart_text_field.dart';


class MomentsScreen extends StatefulWidget {

  MomentsScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _MomentsScreenState();

}

class _MomentsScreenState extends State<MomentsScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List<Moment?> momentList = [];
  var pageNum = 1;
  PopupMenu? menu;

  MomentsListener? momentsListener;
  ScrollController scrollController = ScrollController();
  double pixels = 0;

  @override
  void initState() {
    momentList = Global.tempMoments;
    super.initState();
    momentsListener = (value) {
      momentList.forEach((element) {
        if(element?.id == value?.id){
          momentList[momentList.indexOf(element)] = value;
        }
      });
    };
    MomentsService.addMomentListener(momentsListener);
    scrollController.addListener(() {
      print(scrollController.position.pixels);
      setState(() {
        pixels = scrollController.position.pixels;
        if(pixels > 255){
          pixels = 255;
        }
        if(pixels < 0){
          pixels = 0;
        }
      });
    });
  }


  @override
  void dispose() {
    MomentsService.removeMomentListener(momentsListener);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<UserModel>(
        builder: (BuildContext? context, UserModel? user, Widget? child) {
          return new Scaffold(
              appBar: Appbar(
                  backgroundColor: ColorStyle.pageBackgroundColor.withAlpha(pixels.toInt()),
                  iconColor: Color.fromARGB(255, 255 - pixels.toInt(), 255 - pixels.toInt(), 255 - pixels.toInt()),
                  title: LanguageLocalizations.of(context).moments,
                  textColor: ColorStyle.white.withAlpha(pixels.toInt()),
                  actions: [
                    GestureDetector(
                      child: Image.asset("images/icon_trailing.png",color: Color.fromARGB(255, 255 - pixels.toInt(), 255 - pixels.toInt(), 255 - pixels.toInt()),),
                      onTap: () async {
                        var result = await Navigator.of(context!).pushNamed("moment_send");
                        if(result == true){
                          getMoments();
                        }
                      },
                    )
                  ]
              ).init(context!),
              backgroundColor: ColorStyle.pageBackgroundColor,
              extendBodyBehindAppBar: true,
              body: GestureDetector(
                onTap: () {
                  FocusScope.of(context).requestFocus(_blankNode);
                },
                behavior: HitTestBehavior.translucent,
                child: Stack(
                  children: [
                    Align(
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.width / 2,
                        color: ColorStyle.hintTextColor,
                      ),
                      alignment: Alignment.topCenter,
                    ),
                    Positioned(
                      child: RefreshListView(
                        scrollController: scrollController,
                        itemCount: momentList.length + 1,
                        onInit: (widget) async {
                          await getMoments();
                          widget.setItemData(momentList);
                        },
                        onRefresh: (widget) async {
                          pageNum = 1;
                          await getMoments();
                        },
                        onLoadMore: (widget) async {
                          pageNum++;
                          await getMoments();
                        },
                        itemBuilder: (context,index){
                          Contact? msgContact;
                          int? momentsNewsCount;
                          if(user != null && user.account != null && user.account?.momentsNewsCount != null && user.account!.momentsNewsCount! > 0){
                            momentsNewsCount = user.account!.momentsNewsCount!;
                            msgContact = Contact();
                            msgContact.address = user.account!.momentsNewsList[0]["address"];
                            msgContact.avatar = user.account!.momentsNewsList[0]["avatar"];
                          }
                          if(index == 0){
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: MediaQuery.of(context).size.width / 2 + 30,
                                  child: Stack(
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        height: MediaQuery.of(context).size.width / 2,
                                        color: ColorStyle.pageBackgroundColor,
                                        child: Stack(
                                          children: [
                                            ClipRect(
                                              child:OverflowBox(
                                                child: AccountAvatar(Global.profile.currentAccount,width: MediaQuery.of(context).size.width,height: MediaQuery.of(context).size.width,radius: 0),
                                                maxHeight: MediaQuery.of(context).size.width,
                                                maxWidth: MediaQuery.of(context).size.width,
                                              ),
                                            ),


                                            ClipRect(
                                              child: Container(
                                                width: MediaQuery.of(context).size.width,
                                                height: MediaQuery.of(context).size.width,
                                                child: BackdropFilter(
                                                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                                  child: Container(color: ColorStyle.black.withAlpha(50),),
                                                ),
                                              ),
                                            ),


                                          ],
                                        ),
                                      ),
                                      Positioned(
                                        right: 0,
                                        left: 0,
                                        bottom: 0,
                                        child: Container(
                                          height: 30,
                                          color: ColorStyle.pageBackgroundColor,
                                        ),
                                      ),
                                      Positioned(
                                        right: 20,
                                        bottom: 0,
                                        child: GestureDetector(
                                          child: AccountAvatar(Global.profile.currentAccount,width: 70,height: 70,radius: 70),
                                          onTap: () async {
                                            Contact contact = Contact();
                                            contact.address = Global.profile.currentAccount?.address;
                                            contact.nickname = Global.profile.currentAccount?.name;
                                            contact.avatar = Global.profile.currentAccount?.avatar;
                                            await Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                            setState(() { });
                                            // Navigator.of(context).pushNamed("moments_of_user",arguments: {"user":Global.profile.currentAccount});
                                          },
                                        ),
                                      ),
                                      Positioned(
                                        right: 100,
                                        bottom: 36,
                                        child: Text("${Global.profile.currentAccount?.name}",style: TextStyle(color: ColorStyle.white,fontSize: 20,fontWeight: FontWeight.bold),),
                                      ),

                                    ],
                                  ),
                                ),
                                if(msgContact != null) GestureDetector(
                                  child: Container(
                                    padding: EdgeInsets.fromLTRB(10, 6, 10, 6),
                                    margin: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        color: ColorStyle.subTextColor,
                                        borderRadius: BorderRadius.circular(20)
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ContactAvatar(msgContact,width: 26,height: 26),
                                        Container(width: 4,),
                                        Text(sprintf(LanguageLocalizations.of(context).new_msg_count,["${momentsNewsCount}"]),style: TextStyle(color: ColorStyle.white),),
                                      ],
                                    ),
                                  ),
                                  onTap: (){
                                    Navigator.of(context).pushNamed("moment_message");
                                  },
                                ),

                              ],
                            );
                          }
                          Moment? moment;
                          if(momentList.isNotEmpty){
                            moment = momentList[index-1];
                          }
                          if(moment == null){
                            return Container();
                          }
                          var crossCount = 3;
                          if(moment.imageList != null){
                            if(moment.imageList!.length < 3){
                              crossCount = 2;
                            }
                          }
                          return Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                                color: ColorStyle.pageBackgroundColor,
                                border: Border(bottom: BorderSide(color: ColorStyle.lineColor,width: 0.75))
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  child: MomentAvatar(moment,width: 50,height: 50,radius: 50),
                                  onTap: () async {
                                    Contact contact = Contact();
                                    contact.address = moment?.address;
                                    contact.nickname = moment?.nickName;
                                    contact.avatar = moment?.address;
                                    await Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                    setState(() { });
                                  },
                                ),
                                Container(width: 10,),
                                Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(height: 4,),
                                        GestureDetector(
                                          child: Text(moment.nickName ?? "",style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),),
                                          onTap: () async {
                                            Contact contact = Contact();
                                            contact.address = moment?.address;
                                            contact.nickname = moment?.nickName;
                                            contact.avatar = moment?.avatar;
                                            await Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                            setState(() { });
                                          },
                                        ),
                                        if(TextUtils.isEmpty(moment.content) == false)Container(
                                          width: double.infinity,
                                          padding: EdgeInsets.only(top: 6,bottom: 10),
                                          child: RichTextView(
                                            text: moment.content ?? "",
                                            supportedTypes: [
                                              UrlParser(onTap: (url) {
                                                Navigator.of(context).pushNamed("dapp_browser",arguments: {"url":url.value});
                                              }),
                                            ],
                                            style: TextStyle(fontSize: 16),
                                            truncate: true,
                                            selectable: false,
                                            maxLines: 6,
                                            viewMoreText: LanguageLocalizations.of(context).full_text,
                                            viewLessText: LanguageLocalizations.of(context).fold,
                                            linkStyle: TextStyle(color: ColorStyle.themeColor),
                                            viewMoreLessStyle: TextStyle(color: ColorStyle.textBlue),

                                          ),
                                        ),

                                        GridView.count(
                                          crossAxisCount: crossCount,
                                          shrinkWrap: true,
                                          padding: EdgeInsets.zero,
                                          crossAxisSpacing: 5,
                                          mainAxisSpacing: 5,
                                          physics: NeverScrollableScrollPhysics(),
                                          children: moment.imageList!.map((e){
                                            return Container(
                                              child: GestureDetector(
                                                child: CachedNetworkImage(
                                                  width: (MediaQuery.of(context).size.width - 100+10)/crossCount,
                                                  height: (MediaQuery.of(context).size.width - 100+10)/crossCount,
                                                  imageUrl: e,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) => Icon(Icons.image),
                                                  errorWidget: (context, url, error) => Icon(Icons.image),
                                                ),
                                                onTap: (){
                                                  Navigator.of(context).pushNamed("photo_view",arguments: {"url":moment?.imageList,"index":moment!.imageList!.indexOf(e!)});
                                                },
                                              ),
                                            );
                                          }).toList(),
                                        ),

                                        Container(height: 10,),

                                        Row(
                                          children: [
                                            Text(LanguageLocalizations.of(context).publish_time + " " + (moment.isToday() ? timestampToHM(DateTime.parse(moment.createTime!).millisecondsSinceEpoch) : timestampToYMDHM(DateTime.parse(moment.createTime!).millisecondsSinceEpoch)),style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                                            Container(width: 6,),
                                            if((moment.areType == 3 || moment.areType == 4) && moment.isSelfSend()) Container(
                                              child: Icon(Icons.people,size: 18,color: ColorStyle.subTextColor,),
                                              margin: EdgeInsets.only(right: 6),
                                            ),
                                            if(moment.areType == 2 && moment.isSelfSend()) Container(
                                              child: Icon(Icons.lock,size: 18,color: ColorStyle.subTextColor,),
                                              margin: EdgeInsets.only(right: 6),
                                            ),
                                            if(moment.address == Global.profile.currentAccount?.address) GestureDetector(
                                              child: Image.asset("images/icon_moment_delete.png"),
                                              onTap: (){
                                                showConfirmDialog(context, LanguageLocalizations.of(context).confirm_delete_moment,callback: () async {

                                                  try{
                                                    showLoading(context);
                                                    await Api().friendCircleDel(address: Global.profile.currentAccount?.address,id: moment?.id);
                                                    Navigator.of(context).pop();
                                                    setState(() {
                                                      momentList.remove(moment);
                                                    });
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
                                                    color: ColorStyle.themeDarkColor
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
                                                key: moment.key,
                                              ),
                                              onTap: (){
                                                showMomentMenu(moment!);
                                              },
                                            )
                                          ],
                                        ),

                                        Container(
                                          width: double.infinity,
                                          margin: EdgeInsets.only(top: 10),
                                          decoration: BoxDecoration(
                                            color: ColorStyle.themeDarkColor,
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          child: Column(
                                            children: [
                                              if(moment.likeList != null && moment.likeList!.length >0) Container(
                                                padding: EdgeInsets.all(10),
                                                child: Row(
                                                  children: moment.likeList!.map((e) {
                                                    return Row(
                                                      children: [
                                                        if(moment!.likeList!.indexOf(e) == 0) Image.asset("images/icon_moment_heart.png",),
                                                        if(moment.likeList!.indexOf(e) > 0) Text(","),
                                                        Container(width: 5,),
                                                        GestureDetector(
                                                          child: Text(e["nickName"],style: TextStyle()),
                                                          onTap: () async {
                                                            Contact contact = Contact();
                                                            contact.address = e["address"];
                                                            contact.nickname = e["nickName"];
                                                            contact.avatar = e["avatar"];
                                                            await Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                                            setState(() {

                                                            });
                                                          },
                                                        )
                                                      ],
                                                    );
                                                  }).toList(),
                                                ),
                                              ),
                                              if(moment.commentList != null && moment.commentList!.length >0) Container(
                                                height: 1,
                                                color: ColorStyle.lineColor,
                                              ),
                                              if(moment.commentList != null && moment.commentList!.length >0) Container(
                                                padding: EdgeInsets.all(10),
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: moment.commentList!.map((e) {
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
                                                          showCommentMenu(e,moment?.id);
                                                        },
                                                        child: Row(
                                                          crossAxisAlignment: CrossAxisAlignment.baseline,
                                                          textBaseline: TextBaseline.alphabetic,
                                                          children: [
                                                            GestureDetector(
                                                              child: Container(
                                                                padding: EdgeInsets.only(top: 0),
                                                                child: Text(e["address"] == Global.profile.currentAccount?.address ? LanguageLocalizations.of(context).me :e["nickName"],style: TextStyle(color: ColorStyle.textBlue),),
                                                              ),
                                                              onTap: () async {
                                                                Contact contact = Contact();
                                                                contact.address = e["address"];
                                                                contact.nickname = e["nickName"];
                                                                contact.avatar = e["avatar"];
                                                                await Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                                                setState(() {

                                                                });
                                                              },
                                                            ),
                                                            if(TextUtils.isEmpty(e["toAddress"]) == false) GestureDetector(
                                                              child: Container(
                                                                padding: EdgeInsets.only(top: 0),
                                                                child: Text(LanguageLocalizations.of(context).reply,),
                                                              ),
                                                            ),
                                                            if(TextUtils.isEmpty(e["toAddress"]) == false) GestureDetector(
                                                              child: Container(
                                                                padding: EdgeInsets.only(top: 0),
                                                                child: Text(e["toAddress"] == Global.profile.currentAccount?.address ? LanguageLocalizations.of(context).me :e["toNickName"],style: TextStyle(color: ColorStyle.textBlue),),
                                                              ),
                                                              onTap: () async {
                                                                Contact contact = Contact();
                                                                contact.address = e["toAddress"];
                                                                contact.nickname = e["toNickName"];
                                                                contact.avatar = e["toAvatar"];
                                                                await Navigator.of(context).pushNamed("contact_info",arguments: {"contact":contact});
                                                                setState(() {

                                                                });
                                                              },
                                                            ),
                                                            Container(
                                                              padding: EdgeInsets.only(top: 0,right: 2),
                                                              child: Text(":",style: TextStyle(color: ColorStyle.textBlue),),
                                                            ),
                                                            Expanded(child: Container(
                                                              child: Text(e["content"],style: TextStyle(fontSize: 14),),
                                                              padding: EdgeInsets.only(top: 0,bottom: 0),
                                                            )),
                                                            Container(height: 3,),
                                                          ],
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                ),
                                              ),

                                            ],
                                          ),
                                        ),

                                      ],
                                    )
                                )
                              ],
                            ),
                          );
                        },
                      ),
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: 0,
                    )
                  ],
                ),
              )
          );
        });

  }




  Future<void> getMoments() async {

    try{

      var result = await Api(context).friendCircleMyList(address: Global.profile.currentAccount?.address,
        pageNum: pageNum,
      );
      if(pageNum == 1){
        momentList = [];
      }
      result?.list?.forEach((element) {
        element?.commentList?.forEach((comment) {
          comment["key"] = GlobalKey();
        });
        momentList.add(element);
      });
      Global.tempMoments = momentList;
      setState(() {

      });
    }catch(e){
      print(e);
    }

  }

  Future<void> getMoment(int? circleId) async {
    try{
      var result = await Api(context).friendCircleDetail(address: Global.profile.currentAccount?.address,
        circleId: circleId,
      );
      result?.commentList?.forEach((comment) {
        comment["key"] = GlobalKey();
      });
      momentList.forEach((element) {
        if(element?.id == result?.id){
          setState(() {
            momentList[momentList.indexOf(element)] = result;
          });
        }
      });
    }catch(e){
      print(e);
    }

  }

  Future<void> like(int? circleId,bool add) async {
    try{
      showLoading(context);
      var result = await Api(context).friendCircleLike(address: Global.profile.currentAccount?.address,
        circleId: circleId,
        add: add,
      );
      await getMoment(circleId);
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
      await getMoment(circleId);
      Navigator.of(context).pop();
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
  }

  Future<void> commentDel(int? id,int? circleId) async {
    try{
      showLoading(context);
      var result = await Api(context).friendCircleCommentDel(address: Global.profile.currentAccount?.address,
        id: id,
      );
      await getMoment(circleId);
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

  void showCommentMenu(dynamic comment,int? circleId){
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
            commentDel(comment["id"],circleId);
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


}
