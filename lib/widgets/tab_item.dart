
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';

import '../common/global.dart';
import '../common/style/common_style.dart';


class TabItem extends StatefulWidget {

  final Widget? icon;
  final String? title;
  final String? rightSubTitle;
  final Widget? rightSubWidget;
  final Widget? leftSubWidget;
  final String? leftBottomSubTitle;
  final GestureTapCallback? onTap;
  final Color? backgroundColor;
  final bool? showRedDot;
  final bool? showNext;
  final double? height;

  TabItem({
    Key? key,
    this.icon,
    @required this.title,
    @required this.onTap,
    this.rightSubTitle,
    this.rightSubWidget,
    this.leftSubWidget,
    this.leftBottomSubTitle,
    this.backgroundColor,
    this.showRedDot,
    this.showNext = true,
    this.height = 60,
  }) : super(key: key);

  @override
  State createState() => _TabItemState();

}

class _TabItemState extends State<TabItem>{


  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      width: double.infinity,
      child: SmartButton(
        backgroundColor: ColorHolder.buttonWhite,
        focusColor: ColorHolder.buttonWhiteOn,
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Container(width: Constant.pagePadding,),
            if(widget.icon != null) Container(
              margin: EdgeInsets.only(right: Constant.pagePadding),
              child: widget.icon,
            ),
            Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment : MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(widget.title ?? "",overflow: TextOverflow.ellipsis,maxLines: 1,style: TextStyle(fontSize: 15,fontFamily: Global.fontFamily),),
                        if(widget.showRedDot == true) Container(width: 6,height: 6,decoration: BoxDecoration(color: ColorStyle.red,borderRadius: BorderRadius.circular(10)),margin: EdgeInsets.only(left: 10),),
                        if(widget.leftSubWidget != null ) Container(
                          child: widget.leftSubWidget!,
                          margin: EdgeInsets.only(left: 15),
                        ),
                      ],
                    ),
                    if(widget.leftBottomSubTitle != null )Container(height: 4,),
                    if(widget.leftBottomSubTitle != null )Text(widget.leftBottomSubTitle!,style: Constant.subText,),
                  ],
                )
            ),
            if(widget.rightSubTitle != null )Text(widget.rightSubTitle!,style: Constant.subText,),
            if(widget.rightSubWidget != null ) widget.rightSubWidget!,
            if(widget.showNext == true) Container(width: 10,),
            if(widget.showNext == true) Image.asset("icon_arrow_right.png".getAsset()),
            Container(width: Constant.pagePadding,),
          ],
        ),
        onPressed:  (){
          if(widget.onTap != null){
            widget.onTap!();
          }
        } ,
      ),
    );

  }





}
