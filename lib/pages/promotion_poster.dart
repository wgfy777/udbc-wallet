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
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/style/style_holder.dart';
import '../common/widget.dart';
import '../models/coin.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class PromotionPosterScreen extends StatefulWidget {

  @override
  State createState() => new _PromotionPosterScreenState();

}

class _PromotionPosterScreenState extends State<PromotionPosterScreen> with WidgetsBindingObserver {

  GlobalKey _globalKey = GlobalKey();

  @override
  void initState() {
    SystemUiOverlayStyle systemUiOverlayStyle = SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white
    );
    SystemChrome.setSystemUIOverlayStyle(systemUiOverlayStyle);
    super.initState();
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SystemUiOverlayStyle systemUiOverlayStyle = SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
        statusBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: ColorHolder.card
    );
    SystemChrome.setSystemUIOverlayStyle(systemUiOverlayStyle);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {

    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).invite_friend,
          textColor: Colors.white,
          iconColor: Colors.white,
          backgroundColor: ColorStyle.tbRed,
        ).init(context),
        resizeToAvoidBottomInset: false,
        backgroundColor: ColorStyle.tbRed,
        body: AnnotatedRegion(
          value: SystemUiOverlayStyle(
            statusBarColor: ColorStyle.tbRed,
            systemNavigationBarColor: Colors.white,
          ),
          child: Column(
            children: [
              Container(
                child: RepaintBoundary(
                  key: _globalKey,
                  child: Container(
                    color: ColorStyle.tbRed,
                    child: Column(
                      children: [
                        SizedBox(height: 30,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset('images/img_address_logo.png',width: 30,height: 30,),
                            SizedBox(width: 10,),
                            Text("TOKENBUFF",style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold,color: Colors.white),)
                          ],
                        ),
                        SizedBox(height: 20,),
                        // Container(
                        //   width: MediaQuery.of(context).size.width * 0.65,
                        //   height: 14,
                        //   decoration: BoxDecoration(
                        //     color: Color(0xff272E3B),
                        //     borderRadius: BorderRadius.only(topLeft: Radius.circular(25),topRight: Radius.circular(25))
                        //   ),
                        // ),
                        // Container(
                        //   width: MediaQuery.of(context).size.width * 0.75,
                        //   height: 18,
                        //   decoration: BoxDecoration(
                        //       color: Color(0xff4E5969),
                        //       borderRadius: BorderRadius.only(topLeft: Radius.circular(25),topRight: Radius.circular(25))
                        //   ),
                        // ),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.88,
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                              color: ColorStyle.white,
                              borderRadius: BorderRadius.all(Radius.circular(25))
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  AccountAvatar(Global.profile.currentAccount,width: 56,height: 56),
                                  SizedBox(width: 10,),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(Global.profile.currentAccount!.name.toString(),style: TextStyle(fontSize: 20),),
                                      Text("${LanguageLocalizations.of(context).invite_you_join} TOKENBUFF",maxLines: 1,style: TextStyle(color: ColorStyle.subTextColor,fontSize: 14,),),
                                    ],
                                  )
                                ],
                              ),
                              SizedBox(height: 15,),
                              Container(
                                height: MediaQuery.of(context).size.width * 0.5,
                                // width: MediaQuery.of(context).size.width * 0.4,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10)
                                ),
                                child: Stack(
                                  children: [
                                    Align(
                                      child: ClipRRect(
                                        child: Opacity(
                                          opacity: 1,
                                          child: QrImageView(
                                            errorCorrectionLevel: QrErrorCorrectLevel.H,
                                            foregroundColor: Colors.black.withOpacity(1),
                                            backgroundColor: ColorStyle.white,
                                            eyeStyle: QrEyeStyle(
                                              eyeShape: QrEyeShape.square,
                                            ),
                                            data: "https://airdrop.tokenbuff.com",
                                            version: QrVersions.auto,
                                            size: MediaQuery.of(context).size.width * 0.5,
                                          ),
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                    ),
                                    Align(
                                      child: Image.asset('images/img_address_logo.png',width: 50,height: 50,),
                                      alignment: Alignment.center,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 5,),
                              Text("扫码下载APP",style : TextStyle(fontSize: 20)),
                            ],
                          ),
                        ),
                        SizedBox(height: 20,),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.88,
                          child: Column(
                            children: [
                              SizedBox(height: 10,),
                              Text("TOKENBUFF",style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white,fontSize: 20),),
                              SizedBox(height: 10,),
                              Text(LanguageLocalizations.of(context).wallet_transaction_nft,style: TextStyle(fontSize: 14,color: ColorStyle.white),),
                              SizedBox(height: 5,),
                            ],
                          ),
                        ),
                        SizedBox(height: 15,)
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(child: Container()),
              ClipRRect(
                borderRadius: BorderRadius.only(topRight: Radius.circular(15),topLeft: Radius.circular(15)),
                child: Container(
                  color: ColorStyle.white,
                  height: 100,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                              child: GestureDetector(
                                // icon: Image.asset("images/icon_download.png",color: ColorStyle.white,),
                                // text: LanguageLocalizations.of(context).save,
                                child: Container(
                                  child: Column(
                                    children: [
                                      SizedBox(height: 10,),
                                      Image.asset('images/img_copy_url.png',width: 50,height: 50,),
                                      SizedBox(height: 10,),
                                      Text(LanguageLocalizations.of(context).copy_url,style: TextStyle(fontSize: 14,color: Colors.black),)
                                    ],
                                  ),
                                ),
                                onTap: (){
                                  copyText(context, "https://airdrop.tokenbuff.com/");
                                },
                              )
                          ),
                          Expanded(
                              child: GestureDetector(
                                // icon: Image.asset("images/icon_link.png",color: ColorStyle.white),
                                // text: LanguageLocalizations.of(context).copy_url,
                                child: Container(
                                  child: Column(
                                    children: [
                                      SizedBox(height: 10,),
                                      Image.asset('images/img_down_image.png',width: 50,height: 50,),
                                      SizedBox(height: 10,),
                                      Text(LanguageLocalizations.of(context).save_as_image,style: TextStyle(fontSize: 14,color: Colors.black),)
                                    ],
                                  ),
                                ),
                                onTap: (){
                                  savePicture();
                                },
                              )
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    );

  }


  Future<void> savePicture() async {
    BuildContext buildContext = _globalKey.currentContext!;
    Permission filePermission = Platform.isIOS ? Permission.photos : Permission.storage;
    PermissionStatus? status = await filePermission.status;

    if (!status.isGranted) {
      Map<Permission, PermissionStatus> statuses = await [filePermission].request();
      status = statuses[Platform.isIOS ? Permission.photos : Permission.storage];
    }

    if(status?.isGranted == true){
      if (null != buildContext){
        showLoading(context);
        RenderRepaintBoundary boundary = buildContext.findRenderObject() as RenderRepaintBoundary;
        var image = await boundary.toImage(pixelRatio: 3);
        ByteData? byteData = await image.toByteData(format: ImageByteFormat.png);
        final Directory tempDir = await getTemporaryDirectory();
        final imageFile = File(tempDir.path+"/promotion_poster.png"); // 保存在应用文件夹内
        // String path = await ImagePickers.saveByteDataImageToGallery(byteData.buffer.asUint8List(),);
        // print(path);
        final result = await ImageGallerySaverPlus.saveImage(byteData!.buffer.asUint8List(),quality: 100);
        await imageFile.writeAsBytes(byteData.buffer.asUint8List());
        Navigator.of(context).pop();
        if (result["isSuccess"]) {
          showSuccess(context, LanguageLocalizations.of(context).save_success);
        }
      }
    }

  }



}
