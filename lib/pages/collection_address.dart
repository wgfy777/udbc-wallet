import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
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
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/coin.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class CollectionAddressScreen extends StatefulWidget {

  @override
  State createState() => new _CollectionAddressScreenState();

}

class _CollectionAddressScreenState extends State<CollectionAddressScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  GlobalKey _globalKey = GlobalKey();

  bool isSaveImage = false;

  @override
  void initState() {
    super.initState();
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
          title: LanguageLocalizations.of(context).receive,
          // textColor: ColorHolder.text,
          // iconColor: ColorHolder.icon,
          // backgroundColor: ColorStyle.transparent,
        ).init(context),
        backgroundColor: ColorStyle.cardBackgroundColor,
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Stack(
              children: [
                ClipPath(
                  clipper: OvalBottomBorderClipper(),
                  child: Container(
                    height: 250,
                    decoration: BoxDecoration(
                      // gradient: LinearGradient(
                      //   colors: ColorStyle.buttonBackgroundColors ,
                      //   begin: Alignment.centerLeft,
                      //   end: Alignment.centerRight,
                      // ),
                    ),
                  ),
                ),

                Column(
                  children: [
                    Container(
                      margin: EdgeInsets.fromLTRB(20, 120, 20, 20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: RepaintBoundary(
                          key: _globalKey,
                          child:ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                  color: ColorStyle.pageBackgroundColor,
                                  borderRadius: isSaveImage ? BorderRadius.circular(0) :  BorderRadius.circular(20)
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [


                                  Container(
                                    child: Column(
                                      children: [
                                        Container(height: 20,),
                                        Text(LanguageLocalizations.of(context).payment_network,style: TextStyle(fontWeight: FontWeight.w300,fontSize: 18),),
                                        Container(height: 10,),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              padding: EdgeInsets.all(5),
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(50),
                                                border: Border.all(color: ColorStyle.lineColor,width: 1),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  NetworkIcon(Global.profile.currentNetwork,width: 24,height: 24),
                                                  Container(width: 5,),
                                                  Text(Global.profile.currentNetwork?.name ?? "",style: TextStyle(fontSize: 14),),
                                                  Container(width: 2,),
                                                ],
                                              ),
                                              alignment: Alignment.center,
                                            )
                                          ],
                                        ),
                                        Container(height: 0,),

                                        Container(
                                          width: MediaQuery.of(context).size.width * 0.6,
                                          height: MediaQuery.of(context).size.width * 0.6,
                                          padding: EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                          ),
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              // Image.asset("images/img_qrcode_frame.png"),
                                              Align(
                                                child: ClipRRect(
                                                  child: QrImageView(
                                                    errorCorrectionLevel: QrErrorCorrectLevel.H,
                                                    data: Global.profile.currentAccount!.getAddress()!,
                                                    version: QrVersions.auto,
                                                    size: MediaQuery.of(context).size.width * 0.6,
                                                    backgroundColor: ColorStyle.white,
                                                  ),
                                                ),
                                              ),
                                              Align(
                                                child: Image.asset('images/img_address_logo.png',width: 50,height: 50,),
                                                alignment: Alignment.center,
                                              ),
                                            ],
                                          ),
                                        ),

                                        Container(height: 5,),

                                        // Image.asset("images/img_qrcode_line.png"),
                                        //
                                        // Container(height: 20,),

                                        // Text(LanguageLocalizations.of(context).receive_address,style: TextStyle(fontWeight: FontWeight.w300,fontSize: 18,color: ColorHolder.text),),


                                        GestureDetector(
                                          child: Container(
                                            padding: EdgeInsets.all(15),
                                            margin: EdgeInsets.all(15),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(color: ColorHolder.line,width: Constant.lineHeight)
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  // child: Text(Global.profile.currentAccount!.getAddress() ?? "")
                                                  child: RichText(
                                                    textAlign: TextAlign.center,
                                                    text: TextSpan(
                                                        style: TextStyle(fontSize: 16,color: ColorStyle.hintTextColor),
                                                        children: [
                                                          TextSpan(
                                                              style: TextStyle(fontWeight: FontWeight.normal,color: Colors.black),
                                                              text: Global.profile.currentAccount!.getAddress()?.substring(0,6)
                                                          ),
                                                          TextSpan(
                                                              text: Global.profile.currentAccount!.getAddress()?.substring(6,18)
                                                          ),
                                                          TextSpan(
                                                              text: '\n'
                                                          ),
                                                          TextSpan(
                                                              style: TextStyle(fontWeight: FontWeight.normal,color: Colors.black),
                                                              text: Global.profile.currentAccount!.getAddress()?.substring(18,24)
                                                          ),
                                                          TextSpan(
                                                              text: Global.profile.currentAccount!.getAddress()?.substring(24,Global.profile.currentAccount!.getAddress()!.length! - 6)
                                                          ),
                                                          TextSpan(
                                                              style: TextStyle(fontWeight: FontWeight.normal,color: Colors.black),
                                                              text: Global.profile.currentAccount!.getAddress()?.substring(Global.profile.currentAccount!.getAddress()!.length!-6,Global.profile.currentAccount!.getAddress()!.length)
                                                          ),
                                                        ]
                                                    ),
                                                  ),
                                                ),
                                                // SmartButton(
                                                //   child: Image.asset("images/icon_copy.png",color: ColorHolder.icon,),
                                                //   backgroundColor: ColorHolder.buttonGray,
                                                //   focusColor: ColorHolder.buttonGrayOn,
                                                //   radius: 50,
                                                //   height: 30,
                                                //   margin: EdgeInsets.only(left: 15),
                                                //   onPressed: (){
                                                //     Clipboard.setData(ClipboardData(text:Global.profile.currentAccount!.getAddress()!));
                                                //     showSuccessTop(context, LanguageLocalizations.of(context).copy_success,Global.profile.currentAccount!.getAddress());
                                                //   },
                                                // )
                                              ],
                                            ),
                                          ),
                                          onTap: (){
                                            Clipboard.setData(ClipboardData(text:Global.profile.currentAccount!.getAddress()!));
                                            showSuccessTop(context, LanguageLocalizations.of(context).copy_success,Global.profile.currentAccount!.getAddress());

                                          },
                                        ),

                                        Container(
                                          child: Text('TOKENBUFF',style: TextStyle(fontWeight: FontWeight.w900,color: Colors.black,fontSize: 20),),
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(LanguageLocalizations.of(context).wallet,style: TextStyle(color: Color(0xff443E3E),fontSize: 14),),
                                            Container(
                                              padding: EdgeInsets.all(4),
                                              child: Text('·'),
                                            ),
                                            Text('社交',style: TextStyle(color: Color(0xff443E3E),fontSize: 14),),
                                            Container(
                                              padding: EdgeInsets.all(4),
                                              child: Text('·'),
                                            ),
                                            Text('NFT',style: TextStyle(color: Color(0xff443E3E),fontSize: 14),),
                                            Container(
                                              padding: EdgeInsets.all(4),
                                              child: Text('·'),
                                            ),
                                            Text('DEFI',style: TextStyle(color: Color(0xff443E3E),fontSize: 14),),
                                            Container(
                                              padding: EdgeInsets.all(4),
                                              child: Text('·'),
                                            ),
                                            Text('DAPP',style: TextStyle(color: Color(0xff443E3E),fontSize: 14),),
                                          ],
                                        )


                                        // Container(
                                        //   child: Row(
                                        //     mainAxisSize: MainAxisSize.min,
                                        //     children: [
                                        //       Icon(Icons.error_outline,color: ColorStyle.orange,),
                                        //       Container(width: 5,),
                                        //       Expanded(
                                        //           child:Text(sprintf(LanguageLocalizations.of(context).transfer_in_property,[Global.profile.currentNetwork?.name]),style: TextStyle(color: ColorStyle.orange),)
                                        //       )
                                        //     ],
                                        //   ),
                                        //   padding: EdgeInsets.fromLTRB(20, 5, 20, 5),
                                        //   margin: EdgeInsets.fromLTRB(15, 0, 15, 0),
                                        //   decoration: BoxDecoration(
                                        //
                                        //   ),
                                        // ),

                                      ],
                                    ),
                                    decoration: BoxDecoration(

                                    ),
                                  ),

                                  Container(height: 30,),



                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),


                    Container(
                      width: double.infinity,
                      height: 50,
                      margin: EdgeInsets.all(Constant.pagePadding),
                      child: MainButton(LanguageLocalizations.of(context).save_qrcode,onTap: () async {
                        savePicture();
                      },borderRadius: BorderRadius.circular(50)),
                    ),

                  ],
                ),




              ],
            ),
          ),
        )
    );

  }



  Future<void> savePicture() async {
    setState(() {
      isSaveImage = true;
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
        final imageFile = File(tempDir.path+"/share.png"); // 保存在应用文件夹内
        // String path = await ImagePickers.saveByteDataImageToGallery(byteData.buffer.asUint8List(),);
        // print(path);
        final result = await ImageGallerySaverPlus.saveImage(byteData!.buffer.asUint8List(),quality: 100);
        await imageFile.writeAsBytes(byteData.buffer.asUint8List());
        Navigator.of(context).pop();
        if (result["isSuccess"]) {
          setState(() {
            isSaveImage = false;
          });
          showSuccess(context, LanguageLocalizations.of(context).save_success);
        }
      }
    }

  }

}
