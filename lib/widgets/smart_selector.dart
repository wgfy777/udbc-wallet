import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';


typedef OnClick = Future<void> Function(SmartSelector selector);

class SmartSelector extends StatefulWidget {

  final String? hintText;
  final String? value;
  final OnClick? onClick;


  SmartSelector({
    Key? key,
    @required this.onClick,
    this.hintText,
    this.value,
  }) : super(key: key);


  @override
  State createState() => _SmartSelectorState();



}

class _SmartSelectorState extends State<SmartSelector>{


  @override
  void initState() {
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        height: 48,
        padding: EdgeInsets.only(left: Constant.pagePadding,right: Constant.pagePadding),
        decoration: BoxDecoration(
            color: ColorStyle.white,
            border: Border.all(color: ColorStyle.lineColor,width: 1),
            borderRadius: BorderRadius.circular(5)
        ),
        child: Row(
          children: [
            Expanded(
                child: widget.value != null && widget.value != "" ? Text(widget.value??"") : (widget.hintText != null ? Text(widget.hintText!,style: TextStyle(color: ColorStyle.hintTextColor),) : Container())
            ),
            Icon(Icons.arrow_drop_down,size: 30,color: ColorStyle.black.withAlpha(150),)
          ],
        ),
      ),
      onTap: (){
        if(widget.onClick != null){
          widget.onClick!(widget);
        }
      },
    );

  }

}
