
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';

import '../common/style/common_style.dart';


class SwitchTabItem extends StatefulWidget {

  final Widget? icon;
  final String? title;
  final String? rightSubTitle;
  final String? leftBottomSubTitle;
  final bool? switchValue;
  ValueChanged<bool>? onCharged;

  SwitchTabItem({
    Key? key,
    @required this.title,
    @required this.onCharged,
    this.icon,
    this.rightSubTitle,
    this.leftBottomSubTitle,
    this.switchValue,
  }) : super(key: key);

  @override
  State createState() => _SwitchTabItemState();

}

class _SwitchTabItemState extends State<SwitchTabItem>{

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
    return Container(
      height: 56,
      color: ColorStyle.pageBackgroundColor,
      padding: EdgeInsets.only(left: Constant.pagePadding,right: Constant.pagePadding),
      child: Row(
        children: [
          if(widget.icon != null) Container(
            margin: EdgeInsets.only(right: Constant.pagePadding),
            child: widget.icon,
          ),
          Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment : MainAxisAlignment.center,
                children: [
                  Text(widget.title??"",overflow: TextOverflow.ellipsis,maxLines: 1,style: TextStyle(color: ColorHolder.text),),
                  if(widget.leftBottomSubTitle != null )Container(height: 4,),
                  if(widget.leftBottomSubTitle != null )Text(widget.leftBottomSubTitle!,style: Constant.subText,),
                ],
              )
          ),
          if(widget.rightSubTitle != null )Text(widget.rightSubTitle!,style: Constant.subText,),
          Transform.scale(
            scale: 0.8,
            child: Switch(
                inactiveTrackColor: Colors.white,
                activeColor: ColorStyle.tbRed,
                inactiveThumbColor: ColorStyle.black,
                value: widget.switchValue ?? false, onChanged: (value){  setState(() {
              if(widget.onCharged != null){
                widget.onCharged!(value);
              }
            }); }
            ),
          ),
        ],
      ),
    );

  }





}
