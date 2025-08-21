import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:ezwalletflutter/common/style/common_style.dart';
import 'package:ezwalletflutter/common/text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../i10n/localization_intl.dart';
import 'global.dart';



Widget EmptyDataView(BuildContext context,{String? text}){
  return Center(
    child: Column(
      children: [
        Container(
          padding: EdgeInsets.only(top: 50),
          child: Image.asset('images/img_no_data.png',width: 100,height: 100,),
        ),
        SizedBox(height: 30,),
        Text(text ?? LanguageLocalizations.of(context).none_data,style: TextStyle(color: ColorStyle.subTextColor),)
      ],
    ),
  );
}

Widget FileIcon(BuildContext context,{String? fileName}){
  if(fileName == null) return Image.asset("images/icon_file_unknown.png");
  List<String> pathComponents = fileName.split('.');
  switch(pathComponents.last.toLowerCase()){
    case "pdf" :
      return Image.asset("images/icon_file_pdf.png");
    case "xlsx" :
      return Image.asset("images/icon_file_xlsx.png");
    case "ppt" :
      return Image.asset("images/icon_file_ppt.png");
    default:
      return Image.asset("images/icon_file_unknown.png");
  }
}

Widget MainButton(String? text,{Function()? onTap,BorderRadius? borderRadius,double? opacity,Widget? child,double? height = 50,double? fontSize,EdgeInsetsGeometry? padding}){
  return Material(
    color: ColorStyle.transparent,
    borderRadius: borderRadius,
    child: InkWell(
      borderRadius: borderRadius,
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: LinearGradient(
            colors: onTap != null ? ColorStyle.buttonBackgroundColors : ColorStyle.buttonBackgroundCancelColors,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Container(
          height: height ?? double.infinity,
          alignment: Alignment.center,
          padding: padding ?? EdgeInsets.fromLTRB(15, 5, 15, 5),
          child: child ?? Text(text ?? "",style: TextStyle(color: onTap != null ? ColorStyle.white : ColorStyle.subTextColor,fontFamily: Global.fontFamily),),
        ),
      ),
    ),
  );
}

Widget SubButton(String? text,{Function()? onTap,BorderRadius? borderRadius,double? height,Widget? child,EdgeInsetsGeometry? padding,Color? borderColor,Color? backColor}){
  return Material(
    color: ColorStyle.transparent,
    borderRadius: borderRadius,
    child: InkWell(
      borderRadius: borderRadius,
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          color: backColor ?? Colors.transparent,
          border: Border.all(color: borderColor ?? ColorStyle.themeColor,width: Constant.lineHeight)
        ),
        child: Container(
          height: height ?? double.infinity,
          alignment: Alignment.center,
          margin: EdgeInsets.all(1),
          padding: padding ?? EdgeInsets.zero,
          child:child ?? ShaderMask(
            child:  Text(text ?? "",style: TextStyle(color: borderColor ?? ColorStyle.themeColor,fontFamily: Global.fontFamily),),
            shaderCallback: (Rect bounds) {
              return LinearGradient(
                // colors: ColorStyle.buttonBackgroundColors,
                colors: [borderColor ?? ColorStyle.themeColor,borderColor ?? ColorStyle.themeColor],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ).createShader(bounds);
            },
            blendMode: BlendMode.srcIn,
          ),
        ),
      ),
    ),
  );
}


Widget RadioButton(bool selected){
  return Container(
    width: 24,
    height: 24,
    padding: EdgeInsets.all(2),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(50),
      gradient: LinearGradient(
        colors: ColorStyle.buttonBackgroundColors,
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    ),
    child: Container(
      padding: EdgeInsets.all(2),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          color: ColorStyle.cardBackgroundColor
      ),
      child: selected ? Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          gradient: LinearGradient(
            colors: ColorStyle.cardBackgroundColors,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
      ) : Container(),
    ),
  );
}

class GradientText extends StatelessWidget {
  GradientText(
      this.text, {
        required this.gradient,
        this.style,
      });

  final String text;
  final TextStyle? style;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) {
        return gradient.createShader(
          Rect.fromLTWH(0, 0, bounds.width, bounds.height),
        );
      },
      child: Text(
        text,
        maxLines: 1,
        style: style?.copyWith(color: Colors.grey),
      ),
    );
  }
}