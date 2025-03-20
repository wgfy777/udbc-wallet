import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/country_code.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/country.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:launch_app_store/launch_app_store.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/widget.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class FeedbackScreen extends StatefulWidget {

  @override
  State createState() => new _FeedbackScreenState();

}

class _FeedbackScreenState extends State<FeedbackScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  TextEditingController? titleController = TextEditingController();
  TextEditingController? detailsController = TextEditingController();
  List images = [''];
  String titleText = '';
  String detailsText = '';

  @override
  void initState() {
    super.initState();
  }


  @override
  void dispose() {
    titleController?.dispose();
    detailsController?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).feed_back,
          actions: <Widget>[

            IconButton(
              color: Colors.transparent,
              onPressed: () {
                Navigator.of(context).pushNamed("feedback_history");
              },
              icon: Icon(Icons.event_repeat_outlined,color: Colors.black.withOpacity(0.8),size: 24,)
            ),
          ]
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height,
            child: SingleChildScrollView(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      // padding: EdgeInsets.all(Constant.pagePadding),
                      color: ColorHolder.tab,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(height: 10),
                          Container(
                            height: 80,
                            padding: EdgeInsets.only(left: Constant.pagePadding,right: Constant.pagePadding),
                            child: Stack(
                              children: [
                                SmartTextField(
                                  title: LanguageLocalizations.of(context).q_title,
                                  hintText:  LanguageLocalizations.of(context).enter_title,
                                  controller: titleController,
                                  textInputType: TextInputType.numberWithOptions(decimal: true),
                                  hideLine: true,
                                  onChanged: (value){
                                    if(value != null){
                                      titleText = value;
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),

                          Container(height: 1,color: ColorStyle.lineColor,),

                          Container(height: 10,color: ColorStyle.lineColor,),

                          Container(
                            padding: EdgeInsets.fromLTRB(Constant.pagePadding, Constant.pagePadding, Constant.pagePadding, 0),
                            child: Stack(
                              children: [
                                Container(
                                  padding: EdgeInsets.only(bottom: 10),
                                  child: SmartTextField(
                                    title: LanguageLocalizations.of(context).problem_description,
                                    hintText: LanguageLocalizations.of(context).enter_problem_description,
                                    controller: detailsController,
                                    fontSize: 16,
                                    maxLines: null,
                                    textInputType: TextInputType.multiline,
                                    maxLength: 200,
                                    textInputAction: TextInputAction.newline,
                                    hideLine: true,
                                    onChanged: (value){
                                      if(value != null){
                                        detailsText = value;
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(height: 10,color: ColorStyle.lineColor,),
                          Container(
                            padding: EdgeInsets.all(Constant.pagePadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(LanguageLocalizations.of(context).upload_pictures),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: images.map((e) => mediaView(e,()=>{
                                    if(images.length < 4){
                                      uploadImg()
                                    }
                                  })).toList(),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            height: 50,
                            margin: EdgeInsets.all(Constant.pagePadding),
                            child: MainButton(LanguageLocalizations.of(context).confirm,onTap: () async {
                              if(titleText == null || titleText.length <= 0 || titleText.length > 20){
                                showError(context, LanguageLocalizations.of(context).limit_1_20);
                                return;
                              }
                              // problemAdd
                              String imagesUrls = images.join(',');
                              showLoading(context);
                              var result = await Api(context).problemAdd(Global.profile?.currentAccount?.address,titleText,detailsText,imagesUrls,"");
                              setState(() {
                                images = [""];
                                titleText = '';
                                titleController?.text = '';
                                detailsText = '';
                                detailsController?.text = '';
                              });
                              Navigator.of(context).pop();
                              Navigator.of(context).pushNamed("feedback_history");
                            },borderRadius: BorderRadius.circular(50)),
                          ),
                        ],
                      ),
                    ),
                  ]
              ),
            )
          ),

        )
    );

  }

  Widget mediaView(String url,onTap){
    return url == '' && images.length < 4 ? GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(top: 10,right: 15),
        width: MediaQuery.of(context).size.width * 0.2,
        height: MediaQuery.of(context).size.width * 0.2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: ColorHolder.card
        ),
        child: Container(
          child: Align(
            child: Icon(Icons.add_rounded,size: 40,color: Colors.grey,)
          )
        ),
      ),
    ) : (images.length <= 4) ? GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(top: 10,right: 15),
        width: MediaQuery.of(context).size.width * 0.2,
        height: MediaQuery.of(context).size.width * 0.2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: images.length != 4 ?  ColorHolder.card : Colors.transparent
        ),
        child: Container(
          child: Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: images.length != 4 ?  ColorHolder.card : Colors.transparent
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                width: MediaQuery.of(context).size.width * 0.2,
                height: MediaQuery.of(context).size.width * 0.2,
                imageUrl: url,
                placeholder: (context, url) => Container(color: ColorStyle.transparent,),
                errorWidget: (context, url, error) => Container(color: ColorStyle.transparent,),
                fit: BoxFit.cover,
              ),
            )
          )
        ),
      ),
    ) : Container();
  }

  void getAppVersion() async {
    try{
      if(Platform.isIOS){
        await LaunchReview.launch(androidAppId: Global.packageInfo!.packageName, iOSAppId: Global.iOSAppId);
        return;
      }

      showLoading(context);
      var result = await Api(context).appVersion(Platform.isIOS ? "ios" : "android");
      Navigator.of(context).pop();
      print("buildNumber: ${Global.packageInfo?.buildNumber}");
      if(result["versionNum"] <= num.parse(Global.packageInfo!.buildNumber)){
        showSuccess(context, LanguageLocalizations.of(context).already_last_version);
        return;
      }
      // result["downloadUrl"] = "https://www.goodlucktrading.net/downloads/juuce/app-release.apk";

      await launch(result["downUrl"]);

    }catch(e){
      Navigator.of(context).pop();
    }
  }

  Future<void> uploadImg() async {

    var image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if(image?.path != null){
      File file = File(image!.path);
      try{
        showLoading(context);
        var result = await Api(context).upLoadFile(file, Global.profile?.currentAccount?.address);
        if(images.length < 4){
          setState(() {
            images.insert(images.length-1,result["url"]);
          });
          print("2");
        }
        Navigator.of(context).pop();
      }catch(e){
        Navigator.of(context).pop();
      }
    }
  }



}
