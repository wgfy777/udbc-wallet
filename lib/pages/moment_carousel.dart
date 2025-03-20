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
import 'package:photo_view/photo_view.dart';
import 'package:popup_menu/popup_menu.dart';
import 'package:rich_text_view/rich_text_view.dart';
import 'package:uuid/uuid.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

import '../common/bottom_sheet.dart';
import '../common/custom_cache_manager.dart';
import '../common/image_utils.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/moment.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/smart_text_field.dart';


class MomentCarouselScreen extends StatefulWidget {

  MomentCarouselScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _MomentCarouselScreenState();

}

class _MomentCarouselScreenState extends State<MomentCarouselScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List<Moment?>? moments = [];
  Moment? moment;
  var returnValue = false;
  PageController? _pageController;
  List<dynamic> images = [];
  List<ImageProvider?> imageProviders = [];
  int? currentIndex = 0;
  String? currentUrl;

  @override
  void initState() {
    super.initState();
    moments = widget.arguments?["moments"];
    moment = widget.arguments?["moment"];
    if(moments != null){
      moments?.forEach((element) {
        if(element != null){
          images.addAll(element.imageList!);
        }
      });
    }
    currentUrl = widget.arguments?["currentUrl"];
    currentIndex = images.indexOf(currentUrl);
    if(currentIndex == null){
      currentIndex = 0;
    }
    _pageController = new PageController(
      //用来配置PageView中默认显示的页面 从0开始
      initialPage: currentIndex!,
      keepPage: true,
    );
    _pageController?.addListener(() {
      double? page = _pageController?.page;
      if(page != null){
        var url = images[page.toInt()];
        moments?.forEach((element) {
          if(element?.imageList?.contains(url) == true){
            setState(() {
              moment = element;
              currentUrl = url;
            });
          }
        });
      }

    });
    initImages();
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController?.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          titleWidget: Column(
            children: [
              Text(timestampToYMDHMS(DateTime.parse(moment!.createTime!).millisecondsSinceEpoch),style: TextStyle(color: ColorStyle.white,fontSize: 16),),
              Text("${(moment?.imageList?.indexOf(currentUrl) ?? 0)+1}/${moment?.imageList?.length}",style: TextStyle(color: ColorStyle.white,fontSize: 12)),
            ],
          ),
          returnValue: returnValue,
          backgroundColor: ColorStyle.darkGray,
          textColor: ColorStyle.white,
          iconColor: ColorStyle.white,
          actions: [
            if(moment!.isSelfSend())Container(
              child: IconButton(
                icon: Icon(Icons.more_horiz,color: ColorStyle.white,),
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
        backgroundColor: ColorStyle.black,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Stack(
            children: [
              Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: 70,
                  child: PageView(
                    controller: _pageController,
                    children: imageProviders.map((element){
                      if(element == null){
                        return Stack(
                          children: [
                            Align(
                              child: Container(
                                width: 40,
                                height: 40,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(ColorStyle.themeColor),
                                ),
                              ),
                              alignment: Alignment.center,
                            )
                          ],
                        );
                      }
                      return GestureDetector(
                        child: PhotoView(
                          imageProvider: element,
                        ),
                        onLongPress: () async {
                          showSelectItem(context,"",items: [LanguageLocalizations.of(context).save_to_album],callback: (value) async {
                            if(value == LanguageLocalizations.of(context).save_to_album){
                              Navigator.of(context).pop();
                              var path = images[imageProviders.indexOf(element)];
                              if(path?.startsWith("http") == true){
                                var file = await CustomCacheManager.instance.getSingleFile(path);
                                if(await file.exists()){
                                  var result = await ImageUtils.saveImage(context, file.path);
                                }
                              }else{
                                var result = await ImageUtils.saveImage(context, path);
                              }
                            }
                          });


                        },
                      );
                    }).toList(),
                  )
              ),

              Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 70,
                    color: ColorStyle.darkGray,
                    padding: EdgeInsets.only(left: 15,right: 15),
                    child: Row(
                      children: [

                        GestureDetector(
                          child: Container(
                            color: ColorStyle.darkGray,
                            child: Row(
                              children: [
                                if(moment?.likeList != null && jsonEncode(moment!.likeList).contains(Global.profile.currentAccount!.address!))Image.asset("images/icon_moment_red_heart.png"),
                                if(moment?.likeList == null || !jsonEncode(moment!.likeList).contains(Global.profile.currentAccount!.address!))Image.asset("images/icon_moment_heart.png"),
                                Container(width: 5,),
                                if(moment?.likeList != null && moment!.likeList!.length > 0)Text("${moment!.likeList!.length}",style: TextStyle(color: ColorStyle.white),),
                                if(moment?.likeList == null || moment!.likeList!.length == 0)Text(LanguageLocalizations.of(context).moment_like,style: TextStyle(color: ColorStyle.white),),
                              ],
                            ),
                          ),
                          onTap: (){
                            var l = false;
                            if(moment?.likeList == null || !jsonEncode(moment!.likeList).contains(Global.profile.currentAccount!.address!)){
                              l = true;
                            }
                            like(moment?.id, l);
                          },
                        ),

                        GestureDetector(
                          child: Container(
                            color: ColorStyle.darkGray,
                            margin: EdgeInsets.only(left: 15),
                            child: Row(
                              children: [
                                Image.asset("images/icon_remark.png"),
                                Container(width: 5,),
                                if(moment?.commentList != null && moment!.commentList!.length > 0)Text("${moment!.commentList!.length}",style: TextStyle(color: ColorStyle.white),),
                                if(moment?.commentList == null || moment!.commentList!.length == 0)Text(LanguageLocalizations.of(context).comment,style: TextStyle(color: ColorStyle.white),),
                              ],
                            ),
                          ),
                          onTap: (){
                            showEnterContent(context,onConfirm: (value){
                              comment(moment?.id, value, null);
                            });
                          },
                        ),

                        Expanded(child: Container()),

                        GestureDetector(
                          child: Container(
                            color: ColorStyle.darkGray,
                            margin: EdgeInsets.only(left: 15),
                            child: Row(
                              children: [
                                Text(LanguageLocalizations.of(context).detail,style: TextStyle(color: ColorStyle.white),),
                                Container(width: 5,),
                                Icon(Icons.navigate_next,color: ColorStyle.white,),
                              ],
                            ),
                          ),
                          onTap:() async {
                            var result = await Navigator.of(context).pushNamed("moment_detail",arguments: {"moment":moment});
                            if(result == true){
                              getMoment();
                            }
                          },
                        ),

                      ],
                    ),
                  )
              ),

              Positioned(
                  left: 0,
                  right: 0,
                  bottom: 70,
                  child: Container(
                    padding: EdgeInsets.all(15),
                    alignment: Alignment.center,
                    color: ColorStyle.black.withAlpha(50),
                    child: Row(
                      children: [

                        Expanded(child: Text(moment?.content ?? "",style: TextStyle(color: ColorStyle.white),maxLines: 2,overflow: TextOverflow.ellipsis,)),

                        if(moment?.areType != 1)Container(
                          margin: EdgeInsets.only(left: 15),
                          child: Row(
                            children: [
                              if((moment?.areType == 3 || moment?.areType == 4) && moment?.isSelfSend() == true) Container(
                                child: Icon(Icons.people,size: 18,color: ColorStyle.white,),
                                margin: EdgeInsets.only(right: 6),
                              ),
                              if(moment?.areType == 2 && moment?.isSelfSend() == true) Container(
                                child: Icon(Icons.lock,size: 18,color: ColorStyle.white,),
                                margin: EdgeInsets.only(right: 6),
                              ),
                            ],
                          ),
                        ),

                      ],
                    ),
                  )
              ),




            ],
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

  Future<void> getMoment() async {
    try{
      var result = await Api(context).friendCircleDetail(address: Global.profile.currentAccount?.address,
        circleId: moment?.id,
      );
      setState(() {
        var index = moments!.indexOf(moment);
        moment = result;
        moments![index] = moment;
      });
      returnValue = true;
      MomentsService.sendMomentNotification(moment);
    }catch(e){
      print(e);
    }

  }



  void initImages() async {
    images.forEach((element) {
      imageProviders.add(null);
    });
    for(int i =0;i<images.length;i++){
      var element = images[i];
      if(element?.startsWith("http") == true){
        var file = await CustomCacheManager.instance.getSingleFile(element!);
        if(await file.exists()){
          imageProviders[i] = Image.file(file).image;
        }
        setState(() {});
      }else{
        if(!TextUtils.isEmpty(element)){
          imageProviders[i] = Image.file(File(element!)).image;
        }
        setState(() {});
      }
    }
  }

}
