import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/contact.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';

import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/moments_service.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/moment.dart';
import '../widgets/appbar.dart';
import '../widgets/media_thumbnail.dart';
import '../widgets/smart_text_field.dart';


class MomentsOfUserScreen extends StatefulWidget {

  MomentsOfUserScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _MomentsOfUserScreenState();

}

class _MomentsOfUserScreenState extends State<MomentsOfUserScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  Map<String,List<Moment?>> momentsMap = {};
  int pageNum = 1;
  Contact? _contact;
  MomentsListener? momentsListener;

  @override
  void initState() {
    super.initState();
    var today = timestampToYMD(DateTime.now().millisecondsSinceEpoch);
    _contact = widget.arguments?["contact"];
    if(_contact?.isSelf() == true){
      momentsMap[today] = [];
    }
    momentsListener = (moment) {
      momentsMap.forEach((key, value) {
        value.forEach((element) {
          if(element?.id == moment?.id){
            value[value.indexOf(element)] = moment;
          }
        });
      });
    };
    MomentsService.addMomentListener(momentsListener);
  }


  @override
  void dispose() {
    MomentsService.removeMomentListener(momentsListener);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          backgroundColor: ColorStyle.transparent,
          actions: [
            if(_contact?.address == Global.profile.currentAccount?.getAddress()) GestureDetector(
              child: Image.asset("images/icon_moment_message.png"),
              onTap: () async {
                await Navigator.of(context).pushNamed("moment_message",arguments: {"contact":_contact});
              },
            )
          ]
        ).init(context),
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
                  color: ColorStyle.pageBackgroundColor,
                ),
                alignment: Alignment.topCenter,
              ),
              Positioned(
                child: RefreshListView(
                    itemCount: momentsMap.length + 1,
                    onInit: (widget) async {
                      await getMoments();
                      widget.setItemData([]);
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
                      if(index == 0){
                        return Column(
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
                                            child: ContactAvatar(_contact,width: MediaQuery.of(context).size.width,height: MediaQuery.of(context).size.width,radius: 0),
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
                                    child: ContactAvatar(_contact,width: 70,height: 70,radius: 70),
                                  ),
                                  Positioned(
                                    right: 100,
                                    bottom: 36,
                                    child: Text("${_contact?.nickname}",style: TextStyle(color: ColorStyle.white,fontSize: 20,fontWeight: FontWeight.bold),),
                                  ),

                                ],
                              ),
                            ),


                          ],
                        );
                      }

                      List<String> keys = momentsMap.keys.toList();
                      var key = keys[index-1];
                      List<Moment?>? moments = momentsMap[key];
                      if(moments == null){
                        return Container();
                      }
                      var itemCount = moments.length ;
                      return Container(
                        padding: EdgeInsets.all(20),
                        child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: itemCount+1,
                            padding: EdgeInsets.zero,
                            physics: NeverScrollableScrollPhysics(),
                            itemBuilder: (c,i){
                              if(i == 0){
                                if(key == timestampToYMD(DateTime.now().millisecondsSinceEpoch) && _contact?.isSelf() == true){
                                  return Container(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          child: Text(LanguageLocalizations.of(context).today,style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),overflow: TextOverflow.ellipsis,maxLines: 1,),
                                          width: 60,
                                        ),
                                        Container(width: 10,),
                                        GestureDetector(
                                          child: Container(
                                            child: Image.asset("images/icon_moment_camera.png"),
                                            color: ColorStyle.themeDarkColor,
                                            width: 100,
                                            height: 100,
                                            alignment: Alignment.center,
                                          ),
                                          onTap: () async {
                                           var result = await Navigator.of(context).pushNamed("moment_send");
                                           if(result == true){
                                             getMoments();
                                           }
                                          },
                                        )
                                      ],
                                    ),
                                  );
                                }else{
                                  return Container();
                                }
                              }
                              var today = timestampToYMD(DateTime.now().millisecondsSinceEpoch);
                              Moment? previousMoment;
                              String? previousMomentYear;
                              if(i > 1){
                                previousMoment = moments[i-2];
                                previousMomentYear = timestampToYMD(DateTime.parse(previousMoment!.createTime!).millisecondsSinceEpoch)[0];
                              }
                              var isToday = key == today;
                              var thisYear = today.split("-")[0];
                              var year = key.split("-")[0];
                              var month = key.split("-")[1];
                              var day = key.split("-")[2];
                              Moment? moment = moments[i-1];
                              var crossCount = 3;
                              if(moment!.imageList != null){
                                if(moment.imageList!.length < 3){
                                  crossCount = moment.imageList!.length;
                                }
                              }
                              return Container(
                                margin: EdgeInsets.only(top: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if(year != thisYear && (previousMomentYear == null || previousMomentYear != year)) Container(
                                      child: Text(year,style: Constant.titleText,),
                                      margin: EdgeInsets.only(top: 10,bottom: 10),
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              if(i == 1 && moment?.isSelfSend() == false && isToday) Container(
                                                child: Text(LanguageLocalizations.of(context).today,style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),overflow: TextOverflow.ellipsis,maxLines: 1,),
                                                width: 60,
                                              ),
                                              if(i == 1 && !isToday)Text(day,style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                                              if(i == 1 && !isToday)Container(
                                                child: Text(month + LanguageLocalizations.of(context).month,style: TextStyle(fontSize: 14)),
                                                margin: EdgeInsets.only(top: 6),
                                              ),
                                            ],
                                          ),
                                          width: 60,
                                        ),

                                        Container(width: 10,),
                                        Expanded(
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                if(moment!.imageList != null && moment.imageList!.length > 0) Container(
                                                  margin: EdgeInsets.only(right: 10),
                                                  width: 100,
                                                  child: GridView.count(
                                                    crossAxisCount: crossCount,
                                                    shrinkWrap: true,
                                                    padding: EdgeInsets.zero,
                                                    crossAxisSpacing: 2,
                                                    mainAxisSpacing: 2,
                                                    physics: NeverScrollableScrollPhysics(),
                                                    children: moment.imageList!.map((e){
                                                      return Container(
                                                        child: GestureDetector(
                                                          child: Stack(
                                                            children: [
                                                              CachedNetworkImage(
                                                                width: 100/crossCount,
                                                                height: 100/crossCount,
                                                                imageUrl: e,
                                                                fit: BoxFit.cover,
                                                                placeholder: (context, url) => Icon(Icons.image),
                                                                errorWidget: (context, url, error) => Icon(Icons.image),
                                                              ),
                                                              if(moment.imageList!.indexOf(e) == moment.imageList!.length - 1 && moment.isSelfSend()) Positioned(
                                                                  child: getType(moment, crossCount),
                                                                right: 0,
                                                                bottom: 0,
                                                              )
                                                            ],
                                                          ),
                                                          onTap: () async {
                                                            List<Moment?> momentList = [];
                                                            momentsMap.forEach((key, value) {
                                                              momentList.addAll(value);
                                                            });
                                                            var result = await Navigator.of(context).pushNamed("moment_carousel",arguments: {"moments":momentList,"moment":moment,"currentUrl":e});
                                                            setState(() {});
                                                          },
                                                        ),
                                                      );
                                                    }).toList(),
                                                  ),
                                                ),

                                                Expanded(
                                                    child: GestureDetector(
                                                      child: Container(
                                                        padding: EdgeInsets.all(5),
                                                        color: moment.imageList == null || moment.imageList!.length == 0 ? ColorStyle.pageBackgroundColor : ColorStyle.themeDarkColor,
                                                        width: double.infinity,
                                                        child: Text(moment.content ?? "",maxLines: 5,overflow: TextOverflow.ellipsis,),
                                                      ),
                                                      onTap: () async {
                                                        var result = await Navigator.of(context).pushNamed("moment_detail",arguments: {"moment":moment});
                                                        if(result == true){
                                                          getMoments();
                                                        }
                                                      },
                                                    )
                                                ),

                                              ],
                                            )
                                        )
                                      ],
                                    )
                                  ],
                                ),
                              );
                            }),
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

  }

  Widget getType(Moment? moment,int scale){

    if(moment?.areType == 3){
      return Transform.scale(
        scale: 0.8 / 1,
        child: Icon(Icons.people,size: 18,color: ColorStyle.white,),
      );
    }
    if(moment?.areType == 2){
      return Transform.scale(
        scale: 0.8 / 1,
        child: Icon(Icons.lock,size: 18,color: ColorStyle.white,),
      );
    }
    return Container();
  }

  Future<void> getMoments() async {

    try{
      var result = await Api(context).friendCircleOfUser(address: Global.profile.currentAccount?.address,
        userAddress: _contact?.address,
        pageNum: pageNum,
      );

      if(pageNum == 1){
        momentsMap.clear();
        if(_contact?.isSelf() == true){
          var today = timestampToYMD(DateTime.now().millisecondsSinceEpoch);
          momentsMap[today] = [];
        }
      }
      result?.list?.forEach((element) {
        var date = timestampToYMD(DateTime.parse(element!.createTime!).millisecondsSinceEpoch);
        var list = momentsMap[date];
        if(list == null){
          list = [];
        }
        list.add(element);
        momentsMap[date] = list;
      });
      setState(() {

      });
    }catch(e){
      print(e);
    }

  }


}
