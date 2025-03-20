import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/appbar.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:scan/scan.dart';

import '../common/style/common_style.dart';
import '../states/profile_change_notifier.dart';


class ScanScreen extends StatefulWidget {

  @override
  State createState() => _ScanScreenState();

}

class _ScanScreenState extends State with RouteAware, WidgetsBindingObserver  {


  bool _isOpen = false;
  bool _isTorchOn = false;
  String _qrcode = "";
  ScanController controller = ScanController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorStyle.pageBackgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            _isOpen ? Container(
              child: ScanView(
                controller: controller,
                scanAreaScale: .7,
                scanLineColor: ColorStyle.themeLightColor,
                onCapture: (data) {
                  print("onCapture:" + data);
                  _qrcode = data;
                  Navigator.of(context).pop(data);
                },
              ),
            ) : Container(),


            Positioned(
              top: 60,
              left: 20,
              right: 20,
              child: Row(
                children: [
                  GestureDetector(
                    child: Icon(Icons.arrow_back_ios, color: Colors.white,),
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  Expanded(child: Container(
                    alignment: Alignment.center,
                    child: Text(LanguageLocalizations.of(context).scan_qrcode,style: TextStyle(color: ColorHolder.textWhite,fontSize: 18)),
                  )),
                  GestureDetector(
                    child: Text(LanguageLocalizations.of(context).album,style: TextStyle(color: ColorHolder.textWhite),),
                    onTap: () async {
                      var image = await ImagePicker().pickImage(source: ImageSource.gallery);
                      if(image != null){
                        var result = await toScanImage(context, image.path,autoCheck: false);
                        if(result != null){
                          _qrcode = result;
                          Navigator.of(context).pop(_qrcode);
                        }
                      }else{
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: MediaQuery.of(context).size.height * 0.2,
              left: 0,
              right: 0,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(LanguageLocalizations.of(context).auto_scan_qrcode,style: TextStyle(color: ColorHolder.textWhite),)
                  // GestureDetector(
                  //   child: Container(
                  //     padding: EdgeInsets.all(10),
                  //     child: Icon(_isTorchOn ? Icons.flash_off : Icons.flash_on, size: 50, color: ColorStyle.white,),
                  //   ),
                  //   onTap: () {
                  //     controller.toggleTorchMode();
                  //     setState(() {
                  //       _isTorchOn = !_isTorchOn;
                  //     });
                  //   },
                  // ),
                ],
              ),
            ),

          ],
        ),

      ),
    );
  }



  Future _init() async {
    var status = await Permission.camera.request();
    if (status == PermissionStatus.permanentlyDenied) {
      showConfirmDialog(context, LanguageLocalizations.of(context).need_camera_permission,callback: (){
        openAppSettings();
      });
    } else if (status == PermissionStatus.granted) {
      setState(() {
        _isOpen = true;
      });
    } else {
      showConfirmDialog(context, LanguageLocalizations.of(context).need_camera_permission,callback: (){
        openAppSettings();
      });
    }
  }



  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    controller.pause();
    WidgetsBinding.instance.removeObserver(this);
    routeObserver.unsubscribe(this);
    super.dispose();
  }


}
