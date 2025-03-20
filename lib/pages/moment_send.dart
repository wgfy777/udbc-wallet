import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/contact.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';

import 'package:image_picker/image_picker.dart';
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


class MomentSendScreen extends StatefulWidget {

  MomentSendScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _MomentSendScreenState();

}

class _MomentSendScreenState extends State<MomentSendScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List<String?> photos = [];
  List<AssetEntity>? photoFiles;
  List<Session?>? contacts = [];
  int? visibility = 0;
  String? content;
  bool showGarbage = false;
  TextEditingController textEditingController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if(Global.draftMoment != null){
      visibility = Global.draftMoment?.areType;
      contacts = Global.draftMoment?.contacts;
      photoFiles = Global.draftMoment?.photoFiles;
      content = Global.draftMoment?.content;
      textEditingController.text = content ?? "";
    }
    initPhoto();
  }

  Future<void> initPhoto() async{
    if(photoFiles != null){
      for(int i = 0;i<photoFiles!.length;i++){
        var element = photoFiles![i];
        var file = await element.file;
        photos.add(file?.path);
      }
    }
    setState(() {
      if(photos.length < 9){
        photos.add("add");
      }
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
          leadingPressed: (){
            if(TextUtils.isEmpty(content) && (photoFiles == null || photoFiles!.isEmpty)){
              exitConfirm();
            }else{
              saveConfirm();
            }
          },
          actions: [
            Container(
              padding: EdgeInsets.all(10),
              child: SmartButton(
                text: LanguageLocalizations.of(context).publish,
                backgroundColor: TextUtils.isEmpty(content) && photos.length < 2 ? ColorStyle.themeColor.withAlpha(150) : ColorStyle.themeColor,
                textColor: ColorStyle.white,
                radius: 10,
                onPressed: (){
                  if(TextUtils.isEmpty(content) && photos.length < 2){
                    return;
                  }
                  sendMoments();
                },
              ),
            )
          ]
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    SmartTextField(
                      controller: textEditingController,
                      hintText: LanguageLocalizations.of(context).thoughts_at_moment,
                      maxLines: null,
                      maxLength: 2000,
                      hideLine: true,
                      onChanged: (value){
                        setState(() {
                          content = value;
                        });
                      },
                    ),
                    Container(height: 8,),
                    Container(width: double.infinity,height: 1,color: ColorStyle.lineColor,),
                    Container(height: 15,),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      crossAxisSpacing: 5,
                      mainAxisSpacing: 5,
                      physics: NeverScrollableScrollPhysics(),
                      children: photos.map((e) {
                        if(e == "add"){
                          return GestureDetector(
                            child: Container(
                              width: (MediaQuery.of(context).size.width - 40)/3,
                              height: (MediaQuery.of(context).size.width - 40)/3,
                              color: ColorStyle.themeDarkColor,
                              child: Icon(Icons.add,color: ColorStyle.subTextColor,),
                            ),
                            onTap: () async {
                              toSelectPhotos();
                            },
                          );
                        }
                        // return MediaThumbnail(
                        //   path: e,
                        //   width: (MediaQuery.of(context).size.width - 40)/3,
                        //   height: (MediaQuery.of(context).size.width - 40)/3,
                        //   type: 6,
                        // );
                        return Container(
                          width: (MediaQuery.of(context).size.width - 40)/3,
                          height: (MediaQuery.of(context).size.width - 40)/3,
                          child: Stack(
                            children: [
                              Positioned(
                                child: GestureDetector(
                                  child: Draggable(
                                    feedback: Container(
                                      width: (MediaQuery.of(context).size.width - 40)/3,
                                      height: (MediaQuery.of(context).size.width - 40)/3,
                                      child: Image.file(File(e!),fit: BoxFit.cover,),
                                    ),
                                    childWhenDragging: Container(
                                      width: (MediaQuery.of(context).size.width - 40)/3,
                                      height: (MediaQuery.of(context).size.width - 40)/3,
                                      color: ColorStyle.white,
                                    ),
                                    child: Image.file(File(e),fit: BoxFit.cover,),
                                    onDragStarted: () {
                                      setState(() {
                                        showGarbage = true;
                                      });
                                    },
                                    onDragEnd: (DraggableDetails details) {
                                      setState(() {
                                        showGarbage = false;
                                      });
                                    },
                                    onDragCompleted: (){
                                      setState(() {
                                        bool add = false;
                                        if(photos.length == 9){
                                          add = true;
                                        }
                                        photoFiles?.removeAt(photos.indexOf(e));
                                        photos.remove(e);
                                        if(add){
                                          photos.add("add");
                                        }
                                      });
                                    },
                                  ),
                                  onTap: (){
                                    toSelectPhotos();
                                  },
                                ),
                                left: 0,
                                right: 0,
                                top: 0,
                                bottom: 0,
                              ),
                              // Positioned(
                              //   child: GestureDetector(
                              //     child: Icon(Icons.cancel,color: ColorStyle.gray,size: 28,),
                              //     onTap: (){
                              //
                              //     },
                              //   ),
                              //   right: 2,
                              //   top: 2,
                              // )
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    GestureDetector(
                      child: Container(
                        padding: EdgeInsets.only(top: 15,bottom: 15),
                        color: ColorStyle.pageBackgroundColor,
                        child: Row(
                          children: [
                            Image.asset("images/icon_moment_people.png",color: ColorStyle.white,),
                            Container(width: 10,),
                            Expanded(child: Text(LanguageLocalizations.of(context).who_can_view)),
                            Text(getVisibility(),style: TextStyle(color: ColorStyle.subTextColor),),
                            Icon(Icons.navigate_next)
                          ],
                        ),
                      ),
                      onTap: () async {
                        var result = await Navigator.of(context).pushNamed("moment_visibility",arguments: {"visibility":visibility,"contacts":contacts});
                        if(result != null && result is Map){
                          var v = result["visibility"];
                          var c = result["contacts"];
                          setState(() {
                            visibility = v;
                            contacts = c;
                          });
                        }
                      },
                    ),
                    if(visibility == 2 || visibility == 3)Container(
                      height: 30,
                      width: double.infinity,
                      alignment: Alignment.centerRight,
                      child: Stack(
                        children: contacts!= null ? contacts!.map((e) {
                          var item = e;
                          if(contacts!.indexOf(e) > 10)return Container();
                          return Positioned(
                              right: contacts!.indexOf(e)  * 15,
                              child: SessionAvatar(item,width: 30,height: 30)
                          );
                        }).toList() : [],
                      ),
                    ),

                  ],
                ),
              ),
              Expanded(child: Container()),
              if(showGarbage)DragTarget<String>(
                  builder: (context, candidateData, rejectedData) {
                    return Container(
                      width: double.infinity,
                      height: 70,
                      color: ColorStyle.red,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.asset("images/icon_garbage.png",color: ColorStyle.white,),
                          Text("${candidateData.isEmpty ? LanguageLocalizations.of(context).drag_here_delete : LanguageLocalizations.of(context).release_to_delete}",style: TextStyle(color: ColorStyle.white,fontSize: 14),)
                        ],
                      ),
                    );
                  },
              ),

            ],
          ),
        )
    );

  }


  String getVisibility(){
    switch(visibility){
      case 0:
        return LanguageLocalizations.of(context).public;
      case 1:
        return LanguageLocalizations.of(context).private;
      case 2:
        return LanguageLocalizations.of(context).partially_visible;
      case 3:
        return LanguageLocalizations.of(context).not_show_anyone;
    }
    return LanguageLocalizations.of(context).public;
  }


  Future<void> exitConfirm() async{
    showConfirmDialog(context, LanguageLocalizations.of(context).exit_edit_confirm,callback: (){
      Navigator.of(context).pop();
    });
  }

  Future<void> saveConfirm() async {
    List<String?>? users = [];
    contacts?.forEach((element) {
      users.add(element?.contact);
    });
    List<String?> images = [];
    for(var photo in photos){
      if(!TextUtils.isEmpty(photo) && photo != "add"){
        var file = File(photo!);
        images.add(file.path);
      }
    }
    showConfirmDialog(context, LanguageLocalizations.of(context).save_edit_confirm,cancel: LanguageLocalizations.of(context).not_save,confirm: LanguageLocalizations.of(context).save,callback: (){
      Moment draftMoment = Moment();
      draftMoment.content = content;
      draftMoment.photoFiles = photoFiles;
      draftMoment.areType = visibility;
      draftMoment.contacts = contacts;
      Global.draftMoment = draftMoment;
      Navigator.of(context).pop();
    },cancelCallback: (){
      Navigator.of(context).pop();
    });
  }

  Future<void> sendMoments() async {

    if(content != null && content!.length > 2000){
      showError(context, LanguageLocalizations.of(context).cannot_post_moments);
      return;
    }
    
    try{
      showLoading(context);
      List<String?>? users = [];
      contacts?.forEach((element) {
        users.add(element?.contact);
      });
      List<String?> images = [];
      for(var photo in photos){
        if(!TextUtils.isEmpty(photo) && photo != "add"){
          var file = File(photo!);
          var uploadResult = await Api(context).upLoadFile(file, Global.profile.currentAccount?.address);
          images.add(uploadResult["url"]);
        }
      }
      var result = await Api(context).friendCircleAdd(address: Global.profile.currentAccount?.address,
          content: content,
          areType: ((visibility ?? 0) + 1).toString(),
          members: users,
          imageList: images,
      );
      Global.draftMoment = null;
      Global.saveProfile();
      Navigator.of(context).pop();
      Navigator.of(context).pop(true);
    }catch(e){
      Navigator.of(context).pop();
      print(e);
    }
    
  }


  void toSelectPhotos() async {
    final List<AssetEntity>? result = await AssetPicker.pickAssets(context,pickerConfig: AssetPickerConfig(
        selectedAssets: photoFiles
    ));
    if(result != null){
      photos.clear();
      for(int i = 0;i<result.length;i++){
        var element = result[i];
        var file = await element.file;
        photos.add(file?.path);
      }
      if(photos.length < 9){
        photos.add("add");
      }
      setState(() {
        photoFiles = result;
      });
    }
  }


}
