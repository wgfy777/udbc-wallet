import 'dart:math';

import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/models/account.dart';
import 'package:FlutterProject/models/contact.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:FlutterProject/widgets/chat_group_avatar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:random_avatar/random_avatar.dart';

import '../i10n/localization_intl.dart';
import '../models/coin.dart';
import '../models/message.dart';
import '../models/moment.dart';
import '../models/nft.dart';
import '../models/session.dart';

Widget AccountAvatar(final Account? account,{double width = 40,double height = 40,double radius = 50}){

  if(TextUtils.isNumber(account?.getAvatar()) == true) return ClipRRect(
    child: Image.asset(
      "images/avatar/Number=${account?.getAvatar()}.png",
      width: width,
      height: height,
      fit: BoxFit.cover,
    ),
    borderRadius: BorderRadius.circular(radius),
  );

  return Container(
    width: width,
    height: height,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [

        if(TextUtils.isEmpty(account?.avatar) == false) ClipRRect(
          child: CachedNetworkImage(
            width: width,
            height: height,
            imageUrl: "${account?.avatar}",
            placeholder: (context, url) => Icon(Icons.image),
            errorWidget: (context, url, error) => Icon(Icons.image),
            fit: BoxFit.cover,
          ),
          borderRadius: BorderRadius.circular(radius),
        ),

        if(TextUtils.isEmpty(account?.avatar) == true) ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: RandomAvatar(account!.getTagAddress()!, height: width, width: height),
        )


      ],
    ),
  );
}


Widget SessionAvatar (final Session? session,{double width = 50,double height = 50,double radius = 50,double fontSize = 22}){

  if(session?.type == 1){
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if(session?.avatar?.startsWith("http") == true) ClipRRect(
          child: CachedNetworkImage(
            width: width,
            height: height,
            imageUrl: "${session?.avatar}",
            fit: BoxFit.cover,
            fadeInDuration: Duration(milliseconds: 250),
            fadeOutDuration: Duration(milliseconds: 250),
            placeholder: (context, url) => Container(color: ColorStyle.gray,),
            errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
          ),
          borderRadius: BorderRadius.circular(radius),
        ),

        if(TextUtils.isEmpty(session?.avatar) || session?.avatar?.startsWith("http") == false) ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          // child: ChatGroupAvatar(session: session,width: width,height: height,),
          child: Image.asset("images/img_group_image.png",width: width,height: height,),
        ),
      ],
    );
  }else if(session?.type == 2){

    if(TextUtils.isNumber(session?.avatar) == true) return ClipRRect(
      child: Image.asset(
        "images/avatar/Number=${session?.avatar}.png",
        width: width,
        height: height,
        fit: BoxFit.cover,
      ),
      borderRadius: BorderRadius.circular(radius),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [



        if(session?.avatar?.startsWith("http") == true) ClipRRect(
          child: CachedNetworkImage(
            width: width,
            height: height,
            imageUrl: "${session?.avatar}",
            fit: BoxFit.cover,
            fadeInDuration: Duration(milliseconds: 250),
            fadeOutDuration: Duration(milliseconds: 250),
            placeholder: (context, url) => Container(color: ColorStyle.gray,),
            errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
          ),
          borderRadius: BorderRadius.circular(radius),
        ),

        if(TextUtils.isEmpty(session?.avatar) || session?.avatar?.startsWith("http") == false) ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: RandomAvatar(session!.contact ?? session.getNickname()!, height: width, width: height),
        ),

        if(session?.avatar?.startsWith("http") == false && TextUtils.isEmpty(session?.contact)) Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
              color: session!.color != null ? Color(session.color!) : ColorStyle.themeColor,
              borderRadius: BorderRadius.circular(radius)
          ),
          alignment: Alignment.center,
          child: Text("${session?.name?.substring(0,1)}",style: TextStyle(color: ColorStyle.white,fontSize: fontSize,fontWeight: FontWeight.bold),),
        ),

      ],
    );
  }else if(session?.type == 20){
    return Image.asset("images/img_logo_2.png",width: width,height: height,);
  }else if(session?.type == 21){
    return Image.asset("images/icon_session_group_apply.png",width: width,height: height,);
  }else if(session?.type == 22){
    return Image.asset("images/icon_session_wallet.png",width: width,height: height,);
  }else{
    return Container(width: width,height: width,decoration: BoxDecoration(
      color: ColorStyle.lineColor,
      borderRadius: BorderRadius.circular(radius)
    ),);
  }
}

Widget MessageAvatar (final Message? message,{double width = 40,double height = 40,double radius = 50}){


  if(TextUtils.isNumber(message?.extras["userAvatar"]) == true) return ClipRRect(
    child: Image.asset(
      "images/avatar/Number=${message?.extras["userAvatar"]}.png",
      width: width,
      height: height,
      fit: BoxFit.cover,
    ),
    borderRadius: BorderRadius.circular(radius),
  );

  if(TextUtils.isNumber(message?.avatar) == true) return ClipRRect(
    child: Image.asset(
      "images/avatar/Number=${message?.avatar}.png",
      width: width,
      height: height,
      fit: BoxFit.cover,
    ),
    borderRadius: BorderRadius.circular(radius),
  );

  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [


      if(message?.avatar?.startsWith("http") == true) ClipRRect(
        child: CachedNetworkImage(
          width: width,
          height: height,
          imageUrl: "${message?.avatar}",
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(color: ColorStyle.gray,),
          errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
        ),
        borderRadius: BorderRadius.circular(radius),
      ),

      if(TextUtils.isEmpty(message?.avatar) || message?.avatar?.startsWith("http") == false) ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: RandomAvatar(message!.from!, height: width, width: height),
      ),

      // if(message?.avatar?.startsWith("http") != true && message?.avatarBytes == null) Container(
      //   width: width,
      //   height: height,
      //   decoration: BoxDecoration(
      //     color: ColorStyle.themeColor,
      //     borderRadius: BorderRadius.circular(radius)
      //   ),
      //   alignment: Alignment.center,
      //   child: Text("${message?.from?.substring(0,1)}",style: TextStyle(color: ColorStyle.white,fontSize: 22,fontWeight: FontWeight.bold),),
      // ),

    ],
  );
}

Widget MomentAvatar (final Moment? moment,{double width = 50,double height = 50,double radius = 50}){
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if(moment?.avatar?.startsWith("http") == true) ClipRRect(
        child: CachedNetworkImage(
          width: width,
          height: height,
          imageUrl: "${moment?.avatar}",
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(color: ColorStyle.gray,),
          errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
        ),
        borderRadius: BorderRadius.circular(radius),
      ),

      if(TextUtils.isEmpty(moment?.avatar) || moment?.avatar?.startsWith("http") == false) ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: RandomAvatar(moment!.address!, height: width, width: height),
      ),

      // if(message?.avatar?.startsWith("http") != true && message?.avatarBytes == null) Container(
      //   width: width,
      //   height: height,
      //   decoration: BoxDecoration(
      //     color: ColorStyle.themeColor,
      //     borderRadius: BorderRadius.circular(radius)
      //   ),
      //   alignment: Alignment.center,
      //   child: Text("${message?.from?.substring(0,1)}",style: TextStyle(color: ColorStyle.white,fontSize: 22,fontWeight: FontWeight.bold),),
      // ),

    ],
  );
}

Widget ContactAvatar (final Contact? contact,{double width = 50,double height = 50,double radius = 50}){
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if(contact?.avatar?.startsWith("http") == true) ClipRRect(
        child: CachedNetworkImage(
          width: width,
          height: height,
          imageUrl: "${contact?.avatar}",
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(color: ColorStyle.gray,),
          errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
        ),
        borderRadius: BorderRadius.circular(radius),
      ),

      if(TextUtils.isEmpty(contact?.avatar) || contact?.avatar?.startsWith("http") == false) ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: RandomAvatar(contact!.address!, height: width, width: height),
      ),

      // if(message?.avatar?.startsWith("http") != true && message?.avatarBytes == null) Container(
      //   width: width,
      //   height: height,
      //   decoration: BoxDecoration(
      //     color: ColorStyle.themeColor,
      //     borderRadius: BorderRadius.circular(radius)
      //   ),
      //   alignment: Alignment.center,
      //   child: Text("${message?.from?.substring(0,1)}",style: TextStyle(color: ColorStyle.white,fontSize: 22,fontWeight: FontWeight.bold),),
      // ),

    ],
  );
}

Widget NetworkIcon(final Network? network,{double width = 34,double height = 34,double radius = 20}){
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if(network != null && !TextUtils.isEmpty(network.img)) ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CachedNetworkImage(
          width: width,
          height: height,
          imageUrl: "${network.img}",
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(color: ColorStyle.gray,),
          errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
        ),
      ),
      if(network != null && TextUtils.isEmpty(network.img) && !TextUtils.isEmpty(network.name)) Container(
          child: Text("${network.name?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 14,color: ColorStyle.white,fontWeight: FontWeight.bold),),
          width: width,
          height: width,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: network?.color != null ? Color(network!.color!) : ColorStyle.themeColor,
              borderRadius: BorderRadius.circular(radius)
          )
      ),

    ],
  );
}

Widget CoinIcon(final Coin? coin,{double width = 40,double height = 40,double radius = 30,String imgUrl = '',String coinName = ''}){
  if(imgUrl != ''){
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if(!TextUtils.isEmpty(imgUrl)) ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: CachedNetworkImage(
            width: width,
            height: height,
            imageUrl: "${imgUrl}",
            placeholder: (context, url) => Container(color: ColorStyle.gray,),
            errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
          ),
        ),
      ],
    );
  }

  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if(!TextUtils.isEmpty(coin?.img)) ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CachedNetworkImage(
          width: width,
          height: height,
          imageUrl: "${coin?.img}",
          placeholder: (context, url) => Container(color: ColorStyle.gray,),
          errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
        ),
      ),
      if(TextUtils.isEmpty(coin?.img))  Container(
          child: Center(
            child: Text("${ coinName != '' ? coinName.substring(0,1).toUpperCase() : coin?.coin?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 14,color: Colors.blue,fontWeight: FontWeight.bold),textAlign: TextAlign.center,)
          ),
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              // color: coin?.color != null ? Color(coin!.color!) : ColorStyle.cardBackgroundColor,
              color: ColorStyle.cardBackgroundColor,
              borderRadius: BorderRadius.circular(radius)
          )
      ),
    ],
  );
}

Widget NftIcon(final Nft? nft,{double width = 40,double height = 40,double radius = 30}){
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if(!TextUtils.isEmpty(nft?.img)) ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CachedNetworkImage(
          width: width,
          height: height,
          imageUrl: "${nft?.img}",
          placeholder: (context, url) => Container(color: ColorStyle.gray,),
          errorWidget: (context, url, error) => Container(color: ColorStyle.gray,),
        ),
      ),
      if(TextUtils.isEmpty(nft?.img))  Container(
          child: Text("${nft?.coin?.substring(0,1).toUpperCase()}",style: TextStyle(fontSize: 20,color: ColorStyle.white,fontWeight: FontWeight.bold),),
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: nft?.color != null ? Color(nft!.color!) : ColorStyle.themeColor,
              borderRadius: BorderRadius.circular(radius)
          )
      ),

    ],
  );
}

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
            colors: onTap != null ? ColorStyle.buttonBackgroundColors : [ColorStyle.themeLightColor.withAlpha(150),ColorStyle.themeDarkColor.withAlpha(150)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Container(
          height: height ?? double.infinity,
          alignment: Alignment.center,
          padding: padding ?? EdgeInsets.fromLTRB(15, 5, 15, 5),
          child: child ?? Text(text ?? "",style: TextStyle(color: onTap != null ? ColorStyle.white : ColorStyle.white,fontFamily: Global.fontFamily),),
        ),
      ),
    ),
  );
}

Widget SubButton(String? text,{Function()? onTap,BorderRadius? borderRadius,double? height,Widget? child,EdgeInsetsGeometry? padding,Color? borderColor}){
  return Material(
    color: ColorStyle.transparent,
    borderRadius: borderRadius,
    child: InkWell(
      borderRadius: borderRadius,
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(color: borderColor ?? ColorStyle.tbRed,width: Constant.lineHeight)
        ),
        child: Container(
          height: height ?? double.infinity,
          alignment: Alignment.center,
          margin: EdgeInsets.all(1),
          padding: padding ?? EdgeInsets.zero,
          child:child ?? ShaderMask(
            child:  Text(text ?? "",style: TextStyle(color: borderColor ?? ColorStyle.tbRed,fontFamily: Global.fontFamily),),
            shaderCallback: (Rect bounds) {
              return LinearGradient(
                // colors: ColorStyle.buttonBackgroundColors,
                colors: [borderColor ?? ColorStyle.tbRed,borderColor ?? ColorStyle.tbRed],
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

Widget Line({double? height}){
  return Container(width: double.infinity,height: height ?? Constant.lineHeight,color: ColorHolder.line,);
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