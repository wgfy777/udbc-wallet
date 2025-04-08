


import 'package:FlutterProject/common/style/common_style.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/widgets/select_group_user.dart';
import 'package:FlutterProject/widgets/select_node.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';

import '../i10n/localization_intl.dart';
import '../models/account.dart';
import '../models/message.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/enter_content.dart';
import '../widgets/enter_number.dart';
import '../widgets/enter_password.dart';
import '../widgets/enter_text.dart';
import '../widgets/select_account.dart';
import '../widgets/select_contact.dart';
import '../widgets/select_country_view.dart';
import '../widgets/select_network.dart';
import '../widgets/select_network_node.dart';
import '../widgets/smart_text_field.dart';
import 'global.dart';

Future<void> showSelectItem(context, String? title, {ValueChanged<String>? callback,List<String>? items}) async {
  bool? clear = false;
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context,state){
          return AnimatedPadding(
            padding: MediaQuery.of(context).viewInsets,
            duration: const Duration(milliseconds: 80),
            child: ClipRRect(
              borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
              child: Container(
                width: double.infinity,
                color: ColorStyle.cardBackgroundColor,
                child: Container(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      if(!TextUtils.isEmpty(title))Container(
                        height: 60,
                        alignment: Alignment.center,
                        child: Text(title!,style: TextStyle(fontWeight: FontWeight.bold,fontFamily: Global.fontFamily),),
                      ),


                      Container(
                        height: 1,
                        color: ColorStyle.lineColor,
                      ),

                      if(items != null) Column(
                        children: items.map((e) {
                          return SmartButton(
                            child: Container(
                              height: 50,
                              alignment: Alignment.center,
                              child: Text(e,style: TextStyle(fontFamily: Global.fontFamily),),
                            ),
                            onPressed: () async {
                              if(callback != null){
                                callback(e);
                              }
                            },
                          );
                        }).toList(),
                      ),



                      Container(
                        height: 10,
                        color: ColorStyle.lineColor,
                      ),

                      GestureDetector(
                        child: Container(
                          color: ColorStyle.cardBackgroundColor,
                          height: 50,
                          alignment: Alignment.center,
                          child: Text(LanguageLocalizations.of(context).cancel,style: TextStyle(fontFamily: Global.fontFamily),),
                        ),
                        onTap: () async {
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
      }, context: context!);


}

Future<void> showDeleteSession(context, String title, [ValueChanged<bool?>? callback, String? confirm, String? cancel]) async {
  bool? clear = false;
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context,state){
          return AnimatedPadding(
            padding: MediaQuery.of(context).viewInsets,
            duration: const Duration(milliseconds: 80),
            child: ClipRRect(
              borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
              child: Container(
                width: double.infinity,
                color: ColorStyle.cardBackgroundColor,
                child: Container(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 60,
                        alignment: Alignment.center,
                        child: Text(title,style: TextStyle(fontWeight: FontWeight.bold),),
                      ),

                      Container(
                        height: 60,
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Checkbox(value: clear,
                                onChanged: (value){
                                  state((){
                                    clear = value;
                                  });
                                }
                            ),
                            Text(LanguageLocalizations.of(context).clear_history_message),
                          ],
                        ),
                      ),
                      Container(
                        height: 1,
                        color: ColorStyle.lineColor,
                      ),
                      GestureDetector(
                        child: Container(
                          color: ColorStyle.cardBackgroundColor,
                          height: 50,
                          alignment: Alignment.center,
                          child: Text(LanguageLocalizations.of(context).confirm,style: TextStyle(color: ColorStyle.red),),
                        ),
                        onTap: () async {
                          Navigator.of(context).pop();
                          if(callback != null){
                            callback(clear);
                          }
                        },
                      ),
                      Container(
                        height: 10,
                        color: ColorStyle.lineColor,
                      ),

                      GestureDetector(
                        child: Container(
                          color: ColorStyle.cardBackgroundColor,
                          height: 50,
                          alignment: Alignment.center,
                          child: Text(LanguageLocalizations.of(context).cancel),
                        ),
                        onTap: () async {
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
      }, context: context!);


}


Future<void> showAutoClearHistory(context, String title,int? currentDays, [ValueChanged<int?>? callback, String? confirm, String? cancel]) async {
  int? days = currentDays;
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context,state){
          return AnimatedPadding(
            padding: MediaQuery.of(context).viewInsets,
            duration: const Duration(milliseconds: 80),
            child: ClipRRect(
              borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
              child: Container(
                width: double.infinity,
                color: ColorStyle.pageBackgroundColor,
                child: Container(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 60,
                        padding: EdgeInsets.only(left: 15,right: 15),
                        alignment: Alignment.center,
                        child: Stack(
                          children: [
                            Align(
                              child: Text(title,style: TextStyle(fontWeight: FontWeight.bold),),
                              alignment: Alignment.center,
                            ),
                            Align(
                              child: GestureDetector(
                                onTap: (){
                                  Navigator.of(context).pop();
                                  if(callback != null){
                                    callback(days);
                                  }
                                },
                                child: Container(
                                  padding: EdgeInsets.all(5),
                                  child: Text(LanguageLocalizations.of(context).confirm,style: TextStyle(fontWeight: FontWeight.bold),),
                                )
                              ),
                              alignment: Alignment.centerRight,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 1,
                        color: ColorStyle.lineColor,
                      ),

                      GestureDetector(
                        child: Container(
                          color: days == 0 ? ColorStyle.themeColor : ColorStyle.cardBackgroundColor ,
                          height: 50,
                          alignment: Alignment.center,
                          child: Text(LanguageLocalizations.of(context).no_clear,style: TextStyle(color: days == 0 ? ColorStyle.white : ColorStyle.black ),),
                        ),
                        onTap: () async {
                          state((){
                            days = 0;
                          });
                        },
                      ),


                      GestureDetector(
                        child: Container(
                          color: days == 1 ? ColorStyle.themeColor : ColorStyle.cardBackgroundColor ,
                          height: 50,
                          alignment: Alignment.center,
                          child: Text(LanguageLocalizations.of(context).one_day,style: TextStyle(color: days == 1 ? ColorStyle.white : ColorStyle.black ),),
                        ),
                        onTap: () async {
                          state((){
                            days = 1;
                          });
                        },
                      ),

                      GestureDetector(
                        child: Container(
                          color: days == 3 ? ColorStyle.themeColor : ColorStyle.cardBackgroundColor ,
                          height: 50,
                          alignment: Alignment.center,
                          child: Text(LanguageLocalizations.of(context).three_day,style: TextStyle(color: days == 3 ? ColorStyle.white : ColorStyle.black ),),
                        ),
                        onTap: () async {
                          state((){
                            days = 3;
                          });
                        },
                      ),


                      GestureDetector(
                        child: Container(
                          color: days == 7 ? ColorStyle.themeColor : ColorStyle.cardBackgroundColor ,
                          height: 50,
                          alignment: Alignment.center,
                          child: Text(LanguageLocalizations.of(context).one_week,style: TextStyle(color: days == 7 ? ColorStyle.white : ColorStyle.black ),),
                        ),
                        onTap: () async {
                          state((){
                            days = 7;
                          });
                        },
                      ),

                      GestureDetector(
                        child: Container(
                          color: days == 30 ? ColorStyle.themeColor : ColorStyle.cardBackgroundColor ,
                          height: 50,
                          alignment: Alignment.center,
                          child: Text(LanguageLocalizations.of(context).one_month,style: TextStyle(color: days == 30 ? ColorStyle.white : ColorStyle.black ),),
                        ),
                        onTap: () async {
                          state((){
                            days = 30;
                          });
                        },
                      ),


                      Container(
                        height: 10,
                        color: ColorStyle.lineColor,
                      ),

                      GestureDetector(
                        child: Container(
                          color: ColorStyle.cardBackgroundColor,
                          height: 50,
                          alignment: Alignment.center,
                          child: Text(LanguageLocalizations.of(context).cancel),
                        ),
                        onTap: () async {
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
      }, context: context!);


}



Future<void> showSelectLanguage(context, String title,List<dynamic>? languages, ValueChanged<dynamic>? onResult) async {

  String? currentLocal = Global.profile.locale;

  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context,state){
          return AnimatedPadding(
            padding: MediaQuery.of(context).viewInsets,
            duration: const Duration(milliseconds: 80),
            child: ClipRRect(
              borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
              child: Container(
                width: double.infinity,
                color: ColorStyle.cardBackgroundColor,
                child: Container(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        color: ColorStyle.cardBackgroundColor,
                        height: 60,
                        padding: EdgeInsets.only(left: 15,right: 15),
                        alignment: Alignment.center,
                        child: Stack(
                          children: [
                            Align(
                              child: Text(title,style: TextStyle(fontWeight: FontWeight.bold),),
                              alignment: Alignment.center,
                            ),
                            // Align(
                            //   child: GestureDetector(
                            //     onTap: (){
                            //       Navigator.of(context).pop();
                            //       if(onResult != null){
                            //         onResult(currentLocal);
                            //       }
                            //     },
                            //     child: Container(
                            //       padding: EdgeInsets.all(5),
                            //       color: ColorStyle.white,
                            //       child: Text(LanguageLocalizations.of(context).confirm,style: TextStyle(fontWeight: FontWeight.bold,color: ColorStyle.themeColor),),
                            //     ),
                            //   ),
                            //   alignment: Alignment.centerRight,
                            // ),
                          ],
                        ),
                      ),
                      Container(
                        height: 1,
                        color: ColorStyle.lineColor,
                      ),


                      Column(
                        children: languages!.map((e) {
                          return GestureDetector(
                            child: Container(
                              color: e["key"] == currentLocal ? ColorStyle.tbRed : ColorStyle.cardBackgroundColor ,
                              height: 50,
                              alignment: Alignment.center,
                              child: Text(e["value"],style: TextStyle(color: e["key"] == currentLocal ? ColorHolder.textWhite : ColorHolder.text ),),
                            ),
                            onTap: () async {
                              Navigator.of(context).pop();
                              if(onResult != null){
                                onResult(e["key"]);
                              }
                              // state((){
                              //   currentLocal = e["key"];
                              // });
                            },
                          );
                        }).toList(),
                      ),



                    ],
                  ),
                ),
              ),
            ),
          );
        });
      }, context: context!);


}

Future<String?> showSelectSystemAvatar(BuildContext context) async {
  var images = [];
  for(int i = 0;i<Global.avatarCount;i++){
    images.add("${i+1}");
  }
  var avatar = await showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.8,
              color: ColorStyle.cardBackgroundColor,
              child: Container(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 50,
                      alignment: Alignment.center,
                      child: Text(LanguageLocalizations.of(context).system_avatar),
                    ),

                    Expanded(
                        child: Container(
                          padding: EdgeInsets.all(5),
                          child: GridView.count(
                            crossAxisCount: 5,
                            mainAxisSpacing: 5,
                            crossAxisSpacing: 5,
                            children: images.map((el) {
                              return Container(
                                child: GestureDetector(
                                  child: Image.asset("images/avatar/Number=${el}.png"),
                                  onTap: (){
                                    Navigator.of(context).pop(el);
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        )
                    ),

                    Container(height: 5,color: ColorStyle.lineColor,),

                    Container(
                      height: 50,
                      width: double.infinity,
                      child: SmartButton(
                        child: Text(LanguageLocalizations.of(context).cancel,style: TextStyle(color: ColorHolder.text),),
                        onPressed: () async {
                          Navigator.of(context).pop();
                        } ,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      });
  return avatar;
}

Future<void> showSelectPictureOrTakePhoto(BuildContext context,ValueChanged<Map<String,dynamic>?>? onResult,{bool? selectVideo = false,bool? showCamera = true,bool? showSystemAvatar = false,bool isDismissible = true}) async {
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      isDismissible: isDismissible,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.cardBackgroundColor,
              child: Container(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [



                    if(showSystemAvatar == true)
                    Container(
                      height: 50,
                      width: double.infinity,
                      child: SmartButton(
                        child: Text(LanguageLocalizations.of(context).system_avatar,style: TextStyle(color: ColorHolder.text),),
                        onPressed:  () async {
                          Navigator.of(context).pop();
                          var path = await showSelectSystemAvatar(context);
                          if(onResult != null){
                            Map<String,dynamic> data = {};
                            data["isPic"] = true;
                            if(TextUtils.isEmpty(path)){
                              return;
                            }
                            data["path"] = path;
                            onResult(data);
                          }
                        } ,
                      ),
                    ),

                    if(showSystemAvatar == true)  Container(height: 0.75,color: ColorStyle.lineColor,),

                    Container(
                      height: 50,
                      width: double.infinity,
                      child: SmartButton(
                        child: Text(LanguageLocalizations.of(context).album,style: TextStyle(color: ColorHolder.text),),
                        onPressed:  () async {
                          Navigator.of(context).pop();
                          var image = await ImagePicker().pickImage(source: ImageSource.gallery);
                          if(onResult != null){
                            Map<String,dynamic> data = {};
                            data["isPic"] = true;
                            data["path"] = image?.path;
                            onResult(data);
                          }
                        } ,
                      ),
                    ),


                    if(showCamera == true)  Container(height: 0.75,color: ColorStyle.lineColor,),

                    if(showCamera == true) Container(
                      height: 50,
                      width: double.infinity,
                      child: SmartButton(
                        child: Text(LanguageLocalizations.of(context).take_photo,style: TextStyle(color: ColorHolder.text),),
                        onPressed:  () async {
                          Navigator.of(context).pop();
                          var image = await ImagePicker().pickImage(source: ImageSource.camera);
                          if(onResult != null){
                            Map<String,dynamic> data = {};
                            data["isPic"] = true;
                            data["path"] = image?.path;
                            onResult(data);
                          }
                        } ,
                      ),
                    ),




                    if(selectVideo!)  Container(height: 0.75,color: ColorStyle.lineColor,),

                    if(selectVideo) Container(
                      height: 50,
                      width: double.infinity,
                      child: SmartButton(
                        child: Text(LanguageLocalizations.of(context).video,style: TextStyle(color: ColorHolder.text),),
                        onPressed:  () async {
                          Navigator.of(context).pop();
                          var image = await ImagePicker().pickVideo(source: ImageSource.gallery);
                          if(onResult != null){
                            Map<String,dynamic> data = {};
                            data["isPic"] = false;
                            data["path"] = image?.path;
                            onResult(data);
                          }
                        } ,
                      ),
                    ),


                    Container(height: 5,color: ColorStyle.lineColor,),

                    Container(
                      height: 50,
                      width: double.infinity,
                      child: SmartButton(
                        child: Text(LanguageLocalizations.of(context).cancel,style: TextStyle(color: ColorHolder.text),),
                        onPressed:  () async {
                          Navigator.of(context).pop();
                          if(onResult != null){
                            onResult(null);
                          }
                        } ,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }, context: context);


}


Future<void> showConfirmModalBottomSheet(context, String title, {Function? callback, String? confirm, String? cancel, Widget? customWidget, Color? backgroundColor}) async {
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: backgroundColor ?? ColorStyle.cardBackgroundColor,
              child: Container(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    customWidget ?? Container(
                      color: ColorStyle.cardBackgroundColor,
                      alignment: Alignment.center,
                      padding: EdgeInsets.all(15),
                      child: Text(title),
                    ),
                    Container(
                      height: 1,
                      color: ColorStyle.lineColor,
                    ),
                    GestureDetector(
                      child: Container(
                        color: ColorStyle.cardBackgroundColor,
                        height: 50,
                        alignment: Alignment.center,
                        child: Text(LanguageLocalizations.of(context).confirm,style: TextStyle(color: ColorStyle.red),),
                      ),
                      onTap: () async {
                        Navigator.of(context).pop();
                        if(callback != null){
                          callback();
                        }
                      },
                    ),
                    Container(
                      height: 10,
                      color: ColorStyle.lineColor,
                    ),

                    GestureDetector(
                      child: Container(
                        color: ColorStyle.cardBackgroundColor,
                        height: 50,
                        alignment: Alignment.center,
                        child: Text(LanguageLocalizations.of(context).cancel),
                      ),
                      onTap: () async {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }, context: context!);


}


Future<void> showInfoConfirm(context, String title, {ValueChanged<bool?>? callback, String? confirm, String? cancel, Widget? customWidget, Color? backgroundColor,bool hideButton = false}) async {
  var isConfirm = false;
  await showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: backgroundColor ?? ColorStyle.cardBackgroundColor,
              child: Container(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    customWidget ?? Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.all(15),
                      child: Text(title),
                    ),
                    Container(height: 10,),
                    if(hideButton == false) Container(
                      height: 1,
                      color: ColorStyle.lineColor,
                    ),

                    if(hideButton == false)Container(
                      margin: EdgeInsets.all(15),
                      child: Row(
                        children: [
                          // Expanded(
                          //     child: Container(
                          //         width: double.infinity,
                          //         height: Constant.buttonHeight,
                          //         margin: EdgeInsets.only(top: 20,bottom: 20),
                          //         alignment: Alignment.center,
                          //         child: CupertinoButton(
                          //           color: ColorStyle.editBackgroundColor,
                          //           minSize: double.infinity,
                          //           disabledColor: ColorStyle.editBackgroundColor,
                          //           borderRadius: BorderRadius.circular(Constant.buttonRadius),
                          //           child: Text(cancel ?? LanguageLocalizations.of(context).cancel,style: TextStyle(color: ColorStyle.themeColor),),
                          //           onPressed: (){
                          //             Navigator.of(context).pop();
                          //             if(callback != null){
                          //               callback(false);
                          //             }
                          //           } ,
                          //         )
                          //     )
                          // ),
                          // Container(width: 20,),


                          Expanded(
                              child: Container(
                                  width: double.infinity,
                                  height: Constant.buttonHeight,
                                  margin: EdgeInsets.only(top: 20,bottom: 20),
                                  alignment: Alignment.center,
                                  child: SubButton(cancel ?? LanguageLocalizations.of(context).cancel,onTap: () async {
                                    Navigator.of(context).pop();
                                    isConfirm = false;
                                  },borderRadius: BorderRadius.circular(50)),
                              )
                          ),

                          Container(width: 15,),

                          Expanded(
                              child: Container(
                                  width: double.infinity,
                                  height: Constant.buttonHeight,
                                  margin: EdgeInsets.only(top: 20,bottom: 20),
                                  alignment: Alignment.center,
                                  child: MainButton(confirm ?? LanguageLocalizations.of(context).confirm,onTap: () async {
                                    Navigator.of(context).pop();
                                    isConfirm = true;
                                  },borderRadius: BorderRadius.circular(50)),
                              )
                          ),

                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }, context: context!);

  if(callback != null){
    callback(isConfirm);
  }

}



void showSelectCountry(context, ValueChanged<dynamic> onValue){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return ClipRRect(
          borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
          child: Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.8,
            color: ColorStyle.colorF5F5F5,
            child: SelectCountryView(onValue: onValue,),
          ),
        );
      }, context: context);
}


void showSelectNode(BuildContext? context,List<dynamic> nodes , {ValueChanged<dynamic>? onSelect}){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.colorF5F5F5,
              child: SelectNodeView(nodes: nodes,onSelect: onSelect,),
            ),
          ),
        );
      }, context: context!);
}

void showEnterPassword(BuildContext context ,{title,hintText, ValueChanged<String?>? onChange, ValueChanged<String?>? onConfirm}){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.colorF5F5F5,
              child: EnterPasswordView(title: title,hintText: hintText,onChanged: onChange,onConfirm: onConfirm,),
            ),
          ),
        );
      }, context: context!);
}


void showEnterNumber(BuildContext? context ,{title,hintText, ValueChanged<String?>? onConfirm}){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.colorF5F5F5,
              child: EnterNumberView(title: title,hintText: hintText,onConfirm: onConfirm,),
            ),
          ),
        );
      }, context: context!);
}

void showEnterContent(BuildContext? context,{ title,hintText, ValueChanged<String?>? onConfirm}){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.colorF5F5F5,
              child: EnterContentView(title: title,hintText: hintText,onConfirm: onConfirm,autofocus: true,),
            ),
          ),
        );
      }, context: context!);
}


void showEnterText(BuildContext? context ,{title,hintText,content,autofocus = true,authPop = true, checkEmpty = true,int? limit, ValueChanged<String?>? onConfirm}){
  final textEditingController = TextEditingController();
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.pageBackgroundColor,
              child: EnterTextView(controller : textEditingController,title: title,hintText: hintText,content: content,autofocus: autofocus,authPop: authPop,limit: limit,checkEmpty: checkEmpty,onConfirm: onConfirm,),
            ),
          ),
        );
      }, context: context!);
}

void showIdentityVerification(BuildContext? context ,{String? title,String? hintText,ValueChanged<bool?>? onResult}) async{
  String? errorText;
  if(Global.profile.useBiometrics == true){
    final LocalAuthentication auth = LocalAuthentication();
    try {
      var didAuthenticate = await auth.authenticate(
          localizedReason: LanguageLocalizations.of(context).authorize_use_biometrics,
          options: const AuthenticationOptions(biometricOnly: true));
      if(onResult != null){
        onResult(didAuthenticate);
      }
    } on PlatformException {
      if(onResult != null){
        onResult(false);
      }
    }
  }else{

    showModalBottomSheet(
        backgroundColor: ColorStyle.transparent,
        isScrollControlled: true,
        isDismissible: false,
        builder: (BuildContext context) {
          return StatefulBuilder(builder: (context,state){
            return AnimatedPadding(
              padding: MediaQuery.of(context).viewInsets,
              duration: const Duration(milliseconds: 80),
              child: ClipRRect(
                borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
                child: Container(
                  width: double.infinity,
                  color: ColorStyle.cardBackgroundColor,
                  child: EnterPasswordView(title: title,hintText: hintText,errorText: errorText,onConfirm: (value){
                    if(value == null){
                      if(onResult != null){
                        onResult(null);
                      }
                    }else{
                      if(onResult != null){
                        var password = Global.profile.password;
                        if(TextUtils.isEmpty(password)){
                          password = Global.profile.currentAccount?.password;
                        }
                        var result = value == password;
                        if(!result){
                          state(() {
                            errorText = LanguageLocalizations.of(context).password_error;
                          });
                        }else{
                          Navigator.of(context).pop();
                          onResult(result);
                        }
                      }
                    }

                  },),
                ),
              ),
            );
          });
        }, context: context!);
  }


}

void showSelectNetworkAndNode(BuildContext? context ,List<dynamic> nodes,{ValueChanged<Network?>? onSelect,bool onlySelect = false,String? title,List<Network?>? networks,ValueChanged<dynamic>? onSelectNode}){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            // borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.white,
              child: SelectNetworkNodeView(onSelect: onSelect,onlySelect: onlySelect,title: title,networks: networks,onSelectNode : onSelectNode,nodes : nodes),
            ),
          ),
        );
      }, context: context!);
}


void showSelectNetwork(BuildContext? context ,{ValueChanged<Network?>? onSelect,bool onlySelect = false,String? title,List<Network?>? networks}){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            // borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.white,
              child: SelectNetworkView(onSelect: onSelect,onlySelect: onlySelect,title: title,networks: networks,),
            ),
          ),
        );
      }, context: context!);
}


void showSelectAccount(BuildContext? context ,{ValueChanged<Account?>? onSelect}){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context,state){
          return AnimatedPadding(
            padding: MediaQuery.of(context).viewInsets,
            duration: const Duration(milliseconds: 80),
            child: ClipRRect(
              // borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
              child: Container(
                width: double.infinity,
                color: ColorStyle.white,
                child: SelectAccountView(onSelect: onSelect,),
              ),
            ),
          );
        });
      }, context: context!);
}

void showSelectContact(BuildContext? context ,{int? maxCount = 1,int? mixCount = 1,ValueChanged<List<Session?>?>? onSelect}){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.cardBackgroundColor,
              child: SelectContactView(onSelect: onSelect,mixCount: mixCount,maxCount: maxCount,),
            ),
          ),
        );
      }, context: context!);
}

void showSelectGroupUser(BuildContext? context ,List<dynamic>? users,{int? maxCount = 1,int? mixCount = 1,List<dynamic>? selectedUsers,ValueChanged<List<dynamic>?>? onSelect}){
  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        //构建弹框中的内容
        return AnimatedPadding(
          padding: MediaQuery.of(context).viewInsets,
          duration: const Duration(milliseconds: 80),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
            child: Container(
              width: double.infinity,
              color: ColorStyle.cardBackgroundColor,
              child: SelectGroupUserView(onSelect: onSelect,mixCount: mixCount,maxCount: maxCount,users: users,),
            ),
          ),
        );
      }, context: context!);
}


void showShareToSession(BuildContext? context ,{ValueChanged<Session?>? onSelected,String? title}){

  List<Session> searchSessions = [];

  List<Session> sessions = [];
  Global.sessions?.forEach((element) {
    if(sessions.length < 10){
      if(element.type == 1 || element.type == 2){
        sessions.add(element);
      }
    }
  });
  searchSessions.clear();
  searchSessions.addAll(sessions);

  showModalBottomSheet(
      backgroundColor: ColorStyle.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context,state){
          return AnimatedPadding(
            padding: MediaQuery.of(context).viewInsets,
            duration: const Duration(milliseconds: 80),
            child: ClipRRect(
              borderRadius: BorderRadius.only(topRight: Radius.circular(Constant.buttonRadius),topLeft: Radius.circular(Constant.buttonRadius)),
              child: Container(
                width: double.infinity,
                color: ColorStyle.cardBackgroundColor,
                child: Container(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 60,
                        padding: EdgeInsets.only(left: 15,right: 15),
                        alignment: Alignment.center,
                        child: Stack(
                          children: [
                            Align(
                              child: Text(title ?? LanguageLocalizations.of(context).share_to,style: TextStyle(fontWeight: FontWeight.bold),),
                              alignment: Alignment.center,
                            ),
                            Align(
                              child: GestureDetector(
                                  onTap: (){
                                    Navigator.of(context).pop();

                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(5),
                                    child: Icon(Icons.clear),
                                  )
                              ),
                              alignment: Alignment.centerRight,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 1,
                        color: ColorStyle.lineColor,
                      ),
                      Container(
                        color: ColorStyle.cardBackgroundColor,
                        child: Container(
                          margin: EdgeInsets.only(left: 15,right: 15,top: 10,bottom: 10),
                          padding: EdgeInsets.only(left: 15,right: 15),
                          decoration: BoxDecoration(
                              color: ColorHolder.editTextBackground,
                              borderRadius: BorderRadius.circular(10)
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search,color: ColorStyle.hintTextColor,),
                              Container(width: 5,),
                              Expanded(
                                  child: SmartTextField(
                                    hideLine: true,
                                    hintText: LanguageLocalizations.of(context).search_member_name,
                                    onChanged: (text){
                                      if(text == null || text.length == 0){
                                        searchSessions.clear();
                                        state((){
                                          searchSessions.addAll(sessions);
                                        });
                                        return;
                                      }
                                      List<Session> arr = [];
                                      for(int i = 0; i<sessions.length; i++ ){
                                        if(sessions?[i].type == 2 && sessions?[i].contact?.indexOf(text) != -1){
                                          arr.add(sessions![i]);
                                        }else if(sessions?[i].name?.indexOf(text) != -1){
                                          arr.add(sessions![i]);
                                        }
                                      }
                                      searchSessions.clear();
                                      state((){
                                        searchSessions = arr;
                                      });
                                    },
                                  )
                              )
                            ],
                          ),
                        ),
                      ),
                      // Container(
                      //   width: double.infinity,
                      //   height: 250,
                      //   alignment: Alignment.topCenter,
                      //   padding: EdgeInsets.all(15),
                      //   child: GridView.builder(
                      //       itemCount: sessions.length,
                      //       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      //           crossAxisCount: 5,
                      //           crossAxisSpacing: 10,
                      //           mainAxisSpacing: 25
                      //       ),
                      //       itemBuilder: (context,index){
                      //         var e = sessions[index];
                      //         return GestureDetector(
                      //           child: Container(
                      //             child: Column(
                      //               mainAxisSize: MainAxisSize.max,
                      //               children: [
                      //                 SessionAvatar(e,width: 40,height: 40),
                      //                 Container(height: 4,),
                      //                 Text(e.name ?? "",style: TextStyle(fontSize: 12),maxLines: 1,overflow: TextOverflow.ellipsis,),
                      //               ],
                      //             ),
                      //           ),
                      //           onTap: (){
                      //             Navigator.of(context).pop();
                      //             if(onSelected != null){
                      //               onSelected(e);
                      //             }
                      //           },
                      //         );
                      //       }),
                      // ),
                      if(searchSessions.length > 0) SizedBox(
                        height: MediaQuery.of(context).size.height * 0.8,
                        child: Expanded(
                          child: ListView.builder(
                            itemCount: searchSessions.length,
                            itemBuilder: (context,index){
                              Session session = searchSessions[index];
                              return GestureDetector(
                                child: Container(
                                  height: 80,
                                  padding: EdgeInsets.fromLTRB(15, 0, 15, 0),
                                  decoration: BoxDecoration(
                                      border: Border(bottom: BorderSide(width: 1,color: ColorStyle.lineColor))
                                  ),
                                  child: Row(
                                    children: [

                                      ClipRRect(
                                        child: Container(
                                          child: SessionAvatar(session,width: 50,height: 50,radius: 10),
                                          width: 50,
                                          height: 50,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),

                                      Container(width: 15,),

                                      Expanded(
                                          child: Container(
                                            padding: EdgeInsets.fromLTRB(0, 15, 15, 15),
                                            child: Column(
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(session.name ?? "",style: Constant.boldText,maxLines: 1,overflow: TextOverflow.ellipsis,),
                                                    if(session.type == 2) Text(session.getLastLoginTime(context) ?? "",style: TextStyle(fontSize: 12,color: ColorStyle.subTextColor),),
                                                  ],
                                                ),
                                                Expanded(child: Container()),
                                                // widget.isAddressShow ? Text(TextUtils.simplifyAddress(session.contact),style: Constant.subText,) :
                                                if(session.type == 2) Text(session.contact.toString(),style: Constant.subText,),

                                              ],
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                            ),
                                          )
                                      ),

                                    ],
                                  ),
                                ),
                                onTap: (){
                                  Navigator.of(context).pop();
                                  if(onSelected != null){
                                    onSelected(session);
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          );
        });
      }, context: context!);
}




