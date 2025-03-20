import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';

import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class BackupMnemonicScreen extends StatefulWidget {

  BackupMnemonicScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _BackupMnemonicScreenState();

}

class _BackupMnemonicScreenState extends State<BackupMnemonicScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  String? walletName;
  TextEditingController wordsController = TextEditingController();
  bool _checked1 = false;
  bool _checked2 = false;
  bool _checked3 = false;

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
          title: widget.arguments?["export"] == true ? LanguageLocalizations.of(context).export_mnemonic : LanguageLocalizations.of(context).backup_mnemonic,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.all(Constant.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(LanguageLocalizations.of(context).mnemonic_stash,),

                  Container(height: 20,),

                  _createTabItem(
                      RichText(text: TextSpan(
                          text: LanguageLocalizations.of(context).copy_mnemonic_after1,
                          style: TextStyle(color: ColorHolder.text),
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
                    setState(() {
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
                                style: TextStyle(color: ColorHolder.text),
                            ),
                            TextSpan(
                                text: LanguageLocalizations.of(context).not_paste_mnemonic3,
                            ),
                            TextSpan(
                                text: LanguageLocalizations.of(context).not_paste_mnemonic4,
                                style: TextStyle(color: ColorHolder.text),
                            ),
                          ]
                      ),
                      )
                      , _checked2, () {
                    setState(() {
                      _checked2 = !_checked2;
                    });
                  }),


                  Container(height: 10,),

                  _createTabItem(
                      RichText(text: TextSpan(
                          text: LanguageLocalizations.of(context).not_share_mnemonic1,
                          style: TextStyle(color: ColorHolder.text),
                          children: [
                            TextSpan(
                                text: LanguageLocalizations.of(context).not_share_mnemonic2,
                                style: TextStyle(color: ColorStyle.red)
                            ),

                          ]
                      ),
                      )
                  , _checked3, () {
                        setState(() {
                          _checked3 = !_checked3;
                        });
                  }),

                  Container(height: 40,),


                  Container(
                    width: double.infinity,
                    height: 50,
                    child: Opacity(
                      opacity: _checked1 && _checked2 && _checked3 ? 1 : 0.5,
                      child: MainButton(LanguageLocalizations.of(context).import_wallet,onTap: _checked1 && _checked2 && _checked3 ? () async {
                        var result = await Navigator.of(context).pushNamed("create_mnemonic",arguments: widget.arguments);
                        if(result == true){
                          Navigator.of(context).pop(true);
                        }
                      } : null,borderRadius: BorderRadius.circular(50)),
                    ),
                  ),



                ],
              ),
            ),
          ),
        )
    );

  }

  Widget _createTabItem(RichText richText,bool checked,GestureTapCallback onTap){
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: ColorStyle.pageBackgroundColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: ColorStyle.themeLightColor,width: 1)
        ),
        child: Row(
          children: [
            Expanded(
                child: richText
            ),
            Image.asset(checked ? "images/icon_selected.png" : "images/icon_select.png")
          ],
        ),
      ),
    );
  }


}
