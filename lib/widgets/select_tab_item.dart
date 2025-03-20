import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/country_code.dart';
import 'package:FlutterProject/widgets/authorization/authorization.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:FlutterProject/states/profile_change_notifier.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';


class SelectTabItem extends StatefulWidget {

  final String? title;
  final String? value;
  final String? rightSubTitle;
  bool? selected;
  final ValueChanged<String?>? onValue;


  SelectTabItem({
    Key? key,
    @required this.title,
    @required this.value,
    @required this.onValue,
    @required this.selected,
    this.rightSubTitle,
  }) : super(key: key);


  @override
  State createState() => _SelectTabItemState();



}

class _SelectTabItemState extends State<SelectTabItem> {

  TextEditingController? _controller;

  @override
  void initState() {
    super.initState();
  }


  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        height: 48,
        color: ColorStyle.white,
        padding: EdgeInsets.only(left: Constant.pagePadding,right: Constant.pagePadding),
        child: Row(
          children: [
            Expanded(
                child: Text(widget.title ?? "")
            ),
            if(widget.rightSubTitle != null )Text(widget.rightSubTitle!,style: Constant.subText,),
            if(widget.selected ?? false) Icon(Icons.done,size: 20,color: ColorStyle.black.withAlpha(150),)
          ],
        ),
      ),
      onTap: (){
        setState(() {
          widget.selected = true;
        });
        if(widget.selected != null){
          widget.onValue!(widget.value);
        }
      },
    );

  }





}
