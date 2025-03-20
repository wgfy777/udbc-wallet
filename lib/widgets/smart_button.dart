import 'dart:convert';
import 'dart:typed_data';
import 'dart:async';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';

import '../common/func.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../models/account.dart';


class SmartButton extends StatefulWidget {

  final String? text;
  final Widget? icon;
  final Widget? child;
  final Color? backgroundColor;
  final Color? focusColor;
  final Color? textColor;
  final double? radius;
  final BorderRadius? borderRadius;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final double? fontSize;
  final bool? bold;
  final bool? enable;
  final Size? minimumSize;
  final EdgeInsetsGeometry? margin;
  final AlignmentGeometry? alignment;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final MaterialStateProperty<BorderSide?>? side;

  SmartButton({
    Key? key,
    this.icon,
    this.text,
    this.child,
    this.radius = 0,
    this.borderRadius,
    this.backgroundColor = ColorStyle.transparent,
    this.focusColor,
    this.textColor,
    this.bold = false,
    this.padding = EdgeInsets.zero,
    this.width,
    this.height = 50,
    this.fontSize = 14,
    this.onPressed,
    this.onLongPress,
    this.minimumSize,
    this.enable = true,
    this.margin = EdgeInsets.zero,
    this.alignment = Alignment.center,
    this.side,
  }) : super(key: key);

  @override
  State createState() => _SmartButtonState();

}

class _SmartButtonState extends State<SmartButton> {


  bool focus = false;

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
      width: widget.width,
      margin: widget.margin,
      height: widget.height,
      child: OutlinedButton(
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll<Color>(focus ? widget.focusColor! : widget.backgroundColor!),
          shadowColor: WidgetStatePropertyAll<Color>(widget.focusColor ?? ColorHolder.buttonWhiteOn),
          overlayColor: WidgetStatePropertyAll<Color>(widget.focusColor ?? ColorHolder.buttonWhiteOn),
          foregroundColor: WidgetStateProperty.resolveWith(
                (states) {
              if (states.contains(WidgetState.focused) &&
                  !states.contains(WidgetState.pressed)) {
                return widget.enable == true ? (widget.textColor ?? ColorHolder.text) : (widget.textColor ?? ColorHolder.text).withAlpha(100);
              } else if (states.contains(WidgetState.pressed)) {
                return widget.enable == true ? (widget.textColor ?? ColorHolder.text) : (widget.textColor ?? ColorHolder.text).withAlpha(100);
              }
              return widget.enable == true ? (widget.textColor ?? ColorHolder.text) : (widget.textColor ?? ColorHolder.text).withAlpha(100);
            },
          ),
          elevation: WidgetStatePropertyAll<double>(0),
          splashFactory: NoSplash.splashFactory,
          padding: WidgetStateProperty.all(EdgeInsets.zero),
          minimumSize: widget.minimumSize != null ? WidgetStateProperty.all(widget.minimumSize) : null,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: WidgetStatePropertyAll<TextStyle>(TextStyle(color: (widget.textColor ?? ColorHolder.text),fontFamily: Global.fontFamily)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.radius!),),
          ),
          alignment: widget.alignment,
          side: widget.side ?? WidgetStateProperty.all(BorderSide(color: Colors.transparent),),
        ),
        onPressed: widget.enable == true ? (){
          if(widget.onPressed != null){
            widget.onPressed!();
          }
        } : null,
        onLongPress: widget.enable == true ?  (){
          if(widget.onLongPress != null){
            widget.onLongPress!();
          }
        } : null,
        child: Container(
          height: widget.height,
          alignment: widget.alignment,
          padding: widget.padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius!),
          ),
          child: widget.child ?? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if(widget.icon != null) Container(child: widget.icon,margin: EdgeInsets.only(right: 10),),
              Container(
                alignment: Alignment.center,
                child: Text(widget.text ?? "",style: TextStyle(color: widget.enable == true ? (widget.textColor ?? ColorHolder.text) : (widget.textColor ?? ColorHolder.text).withAlpha(100),fontSize: widget.fontSize,fontWeight: widget.bold == true ? FontWeight.bold : FontWeight.normal,fontFamily: Global.fontFamily),),
              ),
            ],
          ),
        ),
      ),
    );

  }

}
