
import 'dart:io';

import 'package:FlutterProject/common/style/common_style.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Appbar{

  String title;
  Widget? titleWidget;
  Color? backgroundColor;
  Color? iconColor;
  Color? textColor;
  double elevation = 0;
  IconData? icon;
  List<Widget>? actions;
  VoidCallback? leadingPressed;
  final returnValue;


  Appbar({
    this.title = "",
    this.titleWidget,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
    this.elevation =0,
    this.icon,
    this.actions,
    this.returnValue,
    this.leadingPressed,
  });

  AppBar init(BuildContext context){
    return new AppBar(
      elevation: elevation,
      title: titleWidget != null? titleWidget : new Text(title, style: TextStyle(color: textColor ?? ColorHolder.text, fontSize: 16),),
      automaticallyImplyLeading: false,
      // leading: FlatButton(child: Image(image: AssetImage('images/nav_icon_comeback.png'),),onPressed: (){Navigator.of(context).pop(1);},),
      leading: IconButton(icon: Icon(icon != null ? icon : Icons.arrow_back, color: iconColor ?? ColorHolder.text,),  onPressed: leadingPressed ?? () {
        Navigator.of(context).pop(returnValue);
      },),
      backgroundColor: backgroundColor ?? ColorHolder.tab,
      actions: actions ?? [],
      centerTitle: true,
    );
  }


}