import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';

import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';
import '../models/network.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class BackupPrivateKeyScreen extends StatefulWidget {

  BackupPrivateKeyScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _BackupPrivateKeyScreenState();

}

class _BackupPrivateKeyScreenState extends State<BackupPrivateKeyScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  String? walletName;
  TextEditingController wordsController = TextEditingController();
  bool _checked1 = false;
  bool _checked2 = false;
  bool _checked3 = false;

  bool showQrCode = false;

  @override
  void initState() {
    super.initState();
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: widget.arguments?["export"] == true ? LanguageLocalizations.of(context).export_private : LanguageLocalizations.of(context).backup_private_key,
        ).init(context),
        backgroundColor: ColorStyle.white,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.all(Constant.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: ColorStyle.orange.withAlpha(30),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(width: 1,color: ColorStyle.orange)
                    ),
                    child: Row(
                      children: [
                        Image.asset("images/icon_warn.png"),
                        Container(width: 10,),
                        Expanded(
                            child: Text(LanguageLocalizations.of(context).private_careful_export,style: TextStyle(color: ColorStyle.orange,fontSize: 14),)
                        )
                      ],
                    ),
                  ),
                  
                  Container(
                    width: 200,
                    height: 200,
                    margin: EdgeInsets.only(top: 40,bottom: 40),
                    padding: EdgeInsets.all(5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if(!showQrCode) GestureDetector(
                          child: Container(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset("images/icon_close_eye.png"),
                                Container(height: 10,),
                                Text(LanguageLocalizations.of(context).click_show_qr,style: Constant.subText,textAlign: TextAlign.center,),
                              ],
                            ),
                            width: 190,
                            height: 190,
                            decoration: BoxDecoration(
                                color: ColorStyle.gray,
                                borderRadius: BorderRadius.circular(10)
                            ),
                          ),
                          onTap: (){
                            setState(() {
                              showQrCode = true;
                            });
                          },
                        ),
                        if(showQrCode) Container(
                          alignment: Alignment.center,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: QrImageView(
                              backgroundColor: ColorStyle.colorF5F5F5,
                              data: widget.arguments?["privateKey"],
                              version: QrVersions.auto,
                              size: 170.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    decoration: BoxDecoration(
                      color: ColorStyle.themeColor.withAlpha(50),
                      borderRadius: BorderRadius.circular(10)
                    ),
                  ),

                  Text(LanguageLocalizations.of(context).plaintext_private_key,style: Constant.subText,),


                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                        color: ColorStyle.gray.withAlpha(30),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(width: 1,color: ColorStyle.gray)
                    ),
                    margin: EdgeInsets.only(top: 20,bottom: 20),
                    child: Row(
                      children: [
                        Expanded(
                            child: Text(widget.arguments?["privateKey"],style: TextStyle(fontSize: 14),)
                        )
                      ],
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () {
                        _checked1 = false;
                        _checked2 = false;
                        _checked3 = false;
                        showCopyDialog();
                      },
                      style: ButtonStyle(
                          side: MaterialStateProperty.all(BorderSide(color: ColorStyle.themeColor)),
                          shape: MaterialStateProperty.all(const StadiumBorder()),
                          foregroundColor: MaterialStateProperty.resolveWith((states) {
                            return ColorStyle.white;
                          }),
                          backgroundColor: MaterialStateProperty.all(ColorStyle.themeColor)
                      ),
                      child: Text(LanguageLocalizations.of(context).copy_private_key),
                    ),
                  ),


                ],
              ),
            ),
          ),
        )
    );

  }


  void showCopyDialog(){
    showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) {
          return StatefulBuilder(builder: (context,state){
            return Material(
              color: ColorStyle.transparent,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                      color: ColorStyle.white,
                      borderRadius: BorderRadius.circular(10.0),
                      boxShadow: [
                        //阴影
                        BoxShadow(
                          color: Colors.black12,
                          //offset: Offset(2.0,2.0),
                          blurRadius: 10.0,
                        )
                      ]),
                  padding: EdgeInsets.all(15),
                  margin: EdgeInsets.all(40),
                  width: double.infinity,
                  child: Container(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(LanguageLocalizations.of(context).safety_reminder,style: Constant.titleText,),
                        Container(height: 20,),
                        Text(LanguageLocalizations.of(context).copy_private_key_after,style: Constant.subText,),
                        Container(height: 20,),

                        _createTabItem(
                            RichText(text: TextSpan(
                                text: LanguageLocalizations.of(context).copy_mnemonic_after1,
                                style: TextStyle(color: ColorStyle.mainTextColor),
                                children: [
                                  TextSpan(
                                      text: LanguageLocalizations.of(context).copy_mnemonic_after2,
                                      style: TextStyle(color: ColorStyle.red)
                                  ),
                                  TextSpan(
                                      text: LanguageLocalizations.of(context).copy_mnemonic_after3
                                  ),
                                ]
                            ),
                            )
                            , _checked1, () {
                          state(() {
                            _checked1 = !_checked1;
                          });
                        }),

                        Container(height: 10,),

                        _createTabItem(
                            RichText(text: TextSpan(
                                text: LanguageLocalizations.of(context).not_paste_mnemonic1,
                                style: TextStyle(color: ColorStyle.red),
                                children: [
                                  TextSpan(
                                      text: LanguageLocalizations.of(context).not_paste_mnemonic2,
                                      style: TextStyle(color: ColorStyle.mainTextColor)
                                  ),
                                  TextSpan(
                                      text: LanguageLocalizations.of(context).not_paste_mnemonic3
                                  ),
                                  TextSpan(
                                      text: LanguageLocalizations.of(context).not_paste_mnemonic4,
                                      style: TextStyle(color: ColorStyle.mainTextColor)
                                  ),
                                ]
                            ),
                            )
                            , _checked2, () {
                          state(() {
                            _checked2 = !_checked2;
                          });
                        }),


                        Container(height: 10,),

                        _createTabItem(
                            RichText(text: TextSpan(
                                text: LanguageLocalizations.of(context).not_share_mnemonic1,
                                style: TextStyle(color: ColorStyle.mainTextColor),
                                children: [
                                  TextSpan(
                                      text: LanguageLocalizations.of(context).not_share_mnemonic1,
                                      style: TextStyle(color: ColorStyle.red)
                                  ),

                                ]
                            ),
                            )
                            , _checked3, () {
                          state(() {
                            _checked3 = !_checked3;
                          });
                        }),

                        Container(height: 20,),

                        Container(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton(
                            onPressed: () {
                              if(_checked1 && _checked2 && _checked3){
                                Clipboard.setData(ClipboardData(text:widget.arguments?["privateKey"]));
                                showSuccess(context, LanguageLocalizations.of(context).copy_success);
                                Navigator.of(context).pop();
                              }
                            },
                            style: ButtonStyle(
                                side: MaterialStateProperty.all(BorderSide(color: ColorStyle.themeColor)),
                                foregroundColor: MaterialStateProperty.resolveWith((states) {
                                  return ColorStyle.white;
                                }),
                                backgroundColor: MaterialStateProperty.all(ColorStyle.themeColor)
                            ),
                            child: Text(LanguageLocalizations.of(context).confirm),
                          ),
                        ),


                      ],
                    ),
                  ),
                ),
              ),
            );
          });
        }
    );
  }


  Widget _createTabItem(RichText richText,final bool checked,GestureTapCallback onTap){
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
            color: ColorStyle.white,
        ),
        child: Row(
          children: [
            // Image.asset(checked ? "images/radio_button_checked.png" : "images/radio_button_unchecked.png"),
            Checkbox(value: checked, onChanged: (value){
              onTap();
            }),
            Expanded(
                child: richText
            ),
          ],
        ),
      ),
    );
  }


}
