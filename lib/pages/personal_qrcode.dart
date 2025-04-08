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
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/widget.dart';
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
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../models/coin.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class PersonalQrcodeScreen extends StatefulWidget {

  @override
  State createState() => new _PersonalQrcodeScreenState();

}

class _PersonalQrcodeScreenState extends State<PersonalQrcodeScreen> with WidgetsBindingObserver {

  GlobalKey _globalKey = GlobalKey();

  @override
  void initState() {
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
          title: LanguageLocalizations.of(context).my_qrcode,
          textColor: Colors.black,
          iconColor: Colors.black,
          backgroundColor: ColorStyle.white,
        ).init(context),
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: AnnotatedRegion(
          value: SystemUiOverlayStyle(
            statusBarColor: ColorStyle.white,
            systemNavigationBarColor: ColorStyle.white,
            systemNavigationBarIconBrightness: Brightness.light
          ),
          child: Container(
            width: double.infinity,
            // margin: EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                RepaintBoundary(
                  key: _globalKey,
                  child: Container(
                    width: double.infinity,
                    color: Colors.white,
                    child: Column(
                      children: [
                        SizedBox(height: 20,),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.88,
                          decoration: BoxDecoration(
                              color: ColorStyle.white,
                              borderRadius: BorderRadius.all(Radius.circular(25)),
                              border: Border.all(width: 1.5,color: Color(0xffF2E4E4))
                          ),
                          child: Column(
                            children: [
                              Container(height: 38,),
                              Column(
                                children: [
                                  AccountAvatar(Global.profile.currentAccount,width: 56,height: 56,radius: 5),
                                  SizedBox(height: 10,),
                                  Text(Global.profile.currentAccount!.name.toString(),style: TextStyle(fontSize: 20),),
                                ],
                              ),
                              Container(height: 30,),
                              Container(
                                width: MediaQuery.of(context).size.width * 0.5,
                                height: MediaQuery.of(context).size.width * 0.5,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(width: 6,color: Color(0x0A000000))
                                ),
                                child: Stack(
                                  children: [
                                    Align(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(15),
                                        child: QrImageView(
                                          errorCorrectionLevel: QrErrorCorrectLevel.H,
                                          padding: EdgeInsets.all(10),
                                          backgroundColor: ColorStyle.white,
                                          foregroundColor: Colors.black.withOpacity(1),
                                          data: Global.profile.currentAccount!.address! +"&friend=true",
                                          version: QrVersions.auto,
                                          size: MediaQuery.of(context).size.width * 0.5,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                    ),
                                    Align(
                                      child: Container(
                                        decoration: BoxDecoration(
                                            border: Border.all(width: 2,color: Colors.white),
                                            borderRadius: BorderRadius.circular(10)
                                        ),
                                        child: Image.asset('images/img_address_logo.png',width: 50,height: 50,),
                                      ),
                                      alignment: Alignment.center,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.all(15),
                                margin: EdgeInsets.all(15),
                                alignment: Alignment.center,
                                child: Text( LanguageLocalizations.of(context).qr_code_add_friend,textAlign: TextAlign.center,style: TextStyle(color: Colors.black),),
                              ),

                            ],
                          ),
                        ),
                        SizedBox(height: 20,),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.88,
                          child: Column(
                            children: [
                              SizedBox(height: 10,),
                              Text("TOKENBUFF",style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black,fontSize: 20),),
                              SizedBox(height: 10,),
                              Text(LanguageLocalizations.of(context).one_web3_app,style: TextStyle(fontSize: 14,color: ColorStyle.black),),
                              SizedBox(height: 5,),
                            ],
                          ),
                        ),
                        SizedBox(height: 20,),
                      ],
                    ),
                  )
                ),
                Expanded(
                  child: Container(),
                ),
                Row(
                  children: [
                    Expanded(
                        child: SmartButton(
                          onPressed: (){
                            Clipboard.setData(ClipboardData(text:Global.profile.currentAccount!.address!));
                            showSuccess(context, LanguageLocalizations.of(context).copy_success);
                          },
                          borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10)),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(LanguageLocalizations.of(context).copy_address,style: TextStyle(fontFamily: Global.fontFamily,color: Colors.black))
                            ],
                          ),
                        )
                    ),
                    Container(padding: EdgeInsets.symmetric(horizontal: 8),child: Text(' | ',style: TextStyle(fontSize: 10,color: Color(0x50000000)),),),
                    Expanded(
                        child: SmartButton(
                          onPressed: (){
                            savePicture();
                          },
                          borderRadius: BorderRadius.only(bottomRight: Radius.circular(10)),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(LanguageLocalizations.of(context).save_as_image,style: TextStyle(fontFamily: Global.fontFamily,color: Colors.black),)
                            ],
                          ),
                        )
                    ),
                  ],
                ),


              ],
            ),
          ),
        ),
    );

  }


  Future<void> savePicture() async {
    BuildContext buildContext = _globalKey.currentContext!;
    Permission filePermission =
    Platform.isIOS ? Permission.photos : Permission.storage;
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
        final imageFile = File(tempDir.path+"/my_qrcode.png"); // 保存在应用文件夹内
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
