import 'dart:io';

import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:video_player/video_player.dart';
import 'package:image/image.dart' as Img;




class SmartImageView extends StatefulWidget {

  final String? path;
  final String? url;
  final ValueChanged<String>? onSize;
  final double? uploadProgress;

  SmartImageView({
    Key? key,
    this.path,
    this.url,
    this.onSize,
    this.uploadProgress = 0,
  }) : super(key: key);

  @override
  State createState() => _SmartImageViewState();

}

class _SmartImageViewState extends State<SmartImageView>  {

  GlobalKey _key = GlobalKey();
  double _width = 200;
  double _height = 200;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
    );
  }




}
