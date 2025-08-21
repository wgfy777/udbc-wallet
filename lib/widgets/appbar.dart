
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/style/common_style.dart';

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
  bool? showLeading = true;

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
    this.showLeading,
  });

  AppBar init(BuildContext context){
    return new AppBar(
      elevation: elevation,
      title: titleWidget != null? titleWidget : new Text(title, style: TextStyle(color: textColor ?? ColorStyle.text, fontSize: 16,fontWeight: FontWeight.bold),),
      automaticallyImplyLeading: false,
      // leading: FlatButton(child: Image(image: AssetImage('images/nav_icon_comeback.png'),),onPressed: (){Navigator.of(context).pop(1);},),
      leading: showLeading == true ? IconButton(icon: Image.asset("images/arrow-left.png",width: 22,height: 22,color: iconColor,),  onPressed: leadingPressed ?? () {
        Navigator.of(context).pop(returnValue);
      },) : null,
      backgroundColor: backgroundColor ?? ColorStyle.white,
      actions: actions ?? [],
      centerTitle: true,
    );
  }


}