import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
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

import '../common/style/common_style.dart';
import '../models/message.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_button.dart';
import '../widgets/smart_text_field.dart';


class SessionGroupQrcodeScreen extends StatefulWidget {

  SessionGroupQrcodeScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _SessionGroupQrcodeScreenState();

}

class _SessionGroupQrcodeScreenState extends State<SessionGroupQrcodeScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  GlobalKey _globalKey = GlobalKey();
  bool? refresh;
  Session? session;
  late String qrcode;

  bool isSaveImg = false;

  @override
  void initState() {
    session = widget.arguments?["session"];
    qrcode = "group=true&chatId=${session?.chatId}";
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
          title: LanguageLocalizations.of(context).group_qr_code,
          returnValue: refresh,
          textColor: Colors.white,
          iconColor: Colors.white,
          backgroundColor: ColorStyle.tbRed,
        ).init(context),
        backgroundColor: ColorStyle.tbRed,
        resizeToAvoidBottomInset: false,
        body: AnnotatedRegion(
          value: SystemUiOverlayStyle(
              statusBarColor: ColorStyle.tbRed,
              systemNavigationBarColor: ColorStyle.tbRed,
              systemNavigationBarIconBrightness: Brightness.light
          ),
          child:  GestureDetector(
            onTap: () {
              FocusScope.of(context).requestFocus(_blankNode);
            },
            behavior: HitTestBehavior.translucent,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    child: RepaintBoundary(
                      key: _globalKey,
                      child: Container(
                        width: MediaQuery.of(context).size.width * 1,
                        decoration: BoxDecoration(
                          color: ColorStyle.tbRed,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(height: 30,),
                            SessionAvatar(session,width: 80,height: 80,radius: 10),
                            Container(height: 10,),
                            Text(session!.name!,style: TextStyle(fontSize: 18,fontWeight: FontWeight.w500,color: Colors.white),),
                            Container(height: 30,),
                            Container(
                              width: MediaQuery.of(context).size.width * 0.5,
                              height: MediaQuery.of(context).size.width * 0.5,
                              child: Stack(
                                children: [
                                  Align(
                                    child: ClipRRect(
                                      child: QrImageView(
                                        errorCorrectionLevel: QrErrorCorrectLevel.H,
                                        padding: EdgeInsets.all(0),
                                        backgroundColor: ColorHolder.tbRed,
                                        foregroundColor: Colors.white.withOpacity(1),
                                        data: qrcode,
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
                              child: Text( LanguageLocalizations.of(context).qrcode_join_group,textAlign: TextAlign.center,style: TextStyle(color: Colors.white),),
                            ),
                            // if(isSaveImg) Container(
                            //   width: MediaQuery.of(context).size.width * 0.88,
                            //   child: Column(
                            //     children: [
                            //       SizedBox(height: 10,),
                            //       Text("TOKENBUFF",style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white,fontSize: 20),),
                            //       SizedBox(height: 10,),
                            //       Text(LanguageLocalizations.of(context).wallet_transaction_nft,style: TextStyle(fontSize: 14,color: ColorStyle.subTextColor),),
                            //       SizedBox(height: 5,),
                            //     ],
                            //   ),
                            // ),
                            Container(height: 20,),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: SizedBox(),),
                  SmartButton(
                    onPressed: (){
                      savePicture();
                    },
                    borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(LanguageLocalizations.of(context).save_as_image,style: TextStyle(fontFamily: Global.fontFamily,color: Colors.white))
                      ],
                    ),
                  ),
                  SizedBox(height: 20 ,),

                ],
              ),
            ),
          ),
        ),
    );

  }



  Future<void> savePicture() async {
    setState(() {
      isSaveImg = true;
    });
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
        final imageFile = File(tempDir.path+"/Tether_Group_${session?.chatId}.png"); // 保存在应用文件夹内
        // String path = await ImagePickers.saveByteDataImageToGallery(byteData.buffer.asUint8List(),);
        // print(path);
        final result = await ImageGallerySaverPlus.saveImage(byteData!.buffer.asUint8List(),quality: 100);
        await imageFile.writeAsBytes(byteData.buffer.asUint8List());
        setState(() {
          isSaveImg = false;
        });
        Navigator.of(context).pop();
        if (result["isSuccess"]) {
          showSuccess(context, LanguageLocalizations.of(context).save_success);
        }
      }
    }

  }

}




