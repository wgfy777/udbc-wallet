import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/custom_cache_manager.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:photo_view/photo_view.dart';

import '../common/image_utils.dart';



class PhotoViewScreen extends StatefulWidget {

  PhotoViewScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _PhotoViewScreenState();

}

class _PhotoViewScreenState extends State<PhotoViewScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  List<dynamic> images = [];
  List<ImageProvider?> imageProviders = [];
  int? currentIndex = 0;
  PageController? _pageController;


  @override
  void initState() {
    images.addAll(widget.arguments?["url"]);
    currentIndex = widget.arguments?["index"];
    if(currentIndex == null){
      currentIndex = 0;
    }
    initImages();
    _pageController = new PageController(
      //用来配置PageView中默认显示的页面 从0开始
      initialPage: currentIndex!,
      keepPage: true,
    );
    super.initState();
  }


  @override
  void dispose() {
    imageProviders = [];
    WidgetsBinding.instance.removeObserver(this);
    _pageController?.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorStyle.black,
      // appBar: UIUtil.createAppBar(context, "",ColorStyle.colorTransparent,ColorStyle.colorTransparent),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        margin: EdgeInsets.only(top: 40),
        child: Stack(
          children: [
            PageView(
              controller: _pageController,
              children: imageProviders.map((element){
                if(element == null){
                  return Stack(
                    children: [
                      Align(
                        child: Container(
                          width: 40,
                          height: 40,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(ColorStyle.themeColor),
                          ),
                        ),
                        alignment: Alignment.center,
                      )
                    ],
                  );
                }
                return GestureDetector(
                  child: PhotoView(
                    imageProvider: element,
                  ),
                  onLongPress: () async {
                    showSelectItem(context,"",items: [LanguageLocalizations.of(context).save_to_album],callback: (value) async {
                      if(value == LanguageLocalizations.of(context).save_to_album){
                        Navigator.of(context).pop();
                        var path = images[imageProviders.indexOf(element)];
                        if(path?.startsWith("http") == true){
                          var file = await CustomCacheManager.instance.getSingleFile(path);
                          if(await file.exists()){
                            var result = await ImageUtils.saveImage(context, file.path);
                          }
                        }else{
                          var result = await ImageUtils.saveImage(context, path);
                        }
                      }
                    });


                  },
                );
              }).toList(),
            ),
            // PageView(
            //   children: images.map((element) {
            //     return SingleChildScrollView(
            //       child: element?.startsWith("http") == true ? CachedNetworkImage(
            //         fit: BoxFit.fitWidth,
            //         imageUrl:element!,
            //       ) : Image.file(File(element!)),
            //     );
            //   }).toList(),
            // ),
            Positioned(
              top: 20,
              right: 20,
              child: GestureDetector(
                child: Icon(Icons.clear,color: ColorStyle.white,),
                onTap: (){
                  Navigator.of(context).pop();
                },
              ),
            )
          ],
        ),
      ),
    );

  }


  void initImages() async {
    images.forEach((element) {
      imageProviders.add(null);
    });
    for(int i =0;i<images.length;i++){
      var element = images[i];
      if(element?.startsWith("http") == true){
        var file = await CustomCacheManager.instance.getSingleFile(element!);
        if(await file.exists()){
          imageProviders[i] = Image.file(file).image;
        }
        setState(() {});
      }else{
        if(!TextUtils.isEmpty(element)){
          imageProviders[i] = Image.file(File(element!)).image;
        }
        setState(() {});
      }
    }
  }

}
