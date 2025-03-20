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
          textColor: Colors.white,
          iconColor: Colors.white,
          backgroundColor: ColorHolder.tbRed,
        ).init(context),
        backgroundColor: ColorHolder.tbRed,
        resizeToAvoidBottomInset: true,
        body: AnnotatedRegion(
          value: SystemUiOverlayStyle(
            statusBarColor: ColorStyle.tbRed,
            systemNavigationBarColor: ColorStyle.tbRed,
            systemNavigationBarIconBrightness: Brightness.light
          ),
          child: Container(
            width: double.infinity,
            margin: EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: ColorHolder.tbRed,
                borderRadius: BorderRadius.circular(10)
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                RepaintBoundary(
                    key: _globalKey,
                    child: Container(
                      color: ColorHolder.tbRed,
                      width: MediaQuery.of(context).size.width * 1,
                      child: Column(
                        children: [
                          Container(height: 38,),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.66,
                            child: Row(
                              children: [
                                AccountAvatar(Global.profile.currentAccount,width: 56,height: 56),
                                SizedBox(width: 10,),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(Global.profile.currentAccount!.name.toString(),style: TextStyle(fontSize: 20,color: Colors.white),),
                                    Text(TextUtils.simplifyAddress(Global.profile.currentAccount?.getAddress()),maxLines: 1,style: TextStyle(color: Colors.white,fontSize: 14,),),
                                  ],
                                )
                              ],
                            ),
                          ),
                          Container(height: 40,),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.5,
                            height: MediaQuery.of(context).size.width * 0.5,
                            decoration: BoxDecoration(
                              // color: ColorStyle.themeColor.withAlpha(20),
                                borderRadius: BorderRadius.circular(10)
                            ),
                            child: Stack(
                              children: [
                                Align(
                                  child: ClipRRect(
                                    child: QrImageView(
                                      errorCorrectionLevel: QrErrorCorrectLevel.H,
                                      padding: EdgeInsets.all(10),
                                      backgroundColor: ColorHolder.tbRed,
                                      foregroundColor: Colors.white.withOpacity(1),
                                      data: Global.profile.currentAccount!.address! +"&friend=true",
                                      version: QrVersions.auto,
                                      size: MediaQuery.of(context).size.width * 0.5,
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
                          Container(
                            padding: EdgeInsets.all(15),
                            margin: EdgeInsets.all(15),
                            alignment: Alignment.center,
                            child: Text( LanguageLocalizations.of(context).qr_code_add_friend,textAlign: TextAlign.center,style: TextStyle(color: Colors.white),),
                          ),
                          // Container(height: 20,),
                          // Container(
                          //   child: Row(
                          //     mainAxisSize: MainAxisSize.min,
                          //     mainAxisAlignment: MainAxisAlignment.center,
                          //     children: [
                          //       // Icon(Icons.error_outline,color: ColorStyle.white,),
                          //       // Container(width: 10,),
                          //       Expanded(
                          //           child:Text(sprintf(LanguageLocalizations.of(context).scan_add_friend,[Global.profile.currentNetwork?.name]),style: TextStyle(color: ColorStyle.white),textAlign: TextAlign.center,)
                          //       )
                          //     ],
                          //   ),
                          //   padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                          //   margin: EdgeInsets.fromLTRB(15, 0, 15, 0),
                          //   decoration: BoxDecoration(
                          //       color: ColorStyle.themeColor,
                          //       borderRadius: BorderRadius.circular(10)
                          //   ),
                          // ),

                          Container(height: 20,),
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
                              Text(LanguageLocalizations.of(context).copy_address,style: TextStyle(fontFamily: Global.fontFamily,color: Colors.white))
                            ],
                          ),
                        )
                    ),
                    Container(padding: EdgeInsets.symmetric(horizontal: 8),child: Text(' | ',style: TextStyle(fontSize: 10,color: Color(0xffBEDAFF)),),),
                    Expanded(
                        child: SmartButton(
                          onPressed: (){
                            savePicture();
                          },
                          borderRadius: BorderRadius.only(bottomRight: Radius.circular(10)),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(LanguageLocalizations.of(context).save_as_image,style: TextStyle(fontFamily: Global.fontFamily,color: Colors.white),)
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
