import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:popup_menu/popup_menu.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:uuid/uuid.dart';

import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/websocket_manager.dart';
import '../models/network.dart';
import '../models/session.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class AddressBookScreen extends StatefulWidget {

  @override
  State createState() => new _AddressBookScreenState();

}

class _AddressBookScreenState extends State<AddressBookScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();
  String imageUrl = "";
  String? searchText;
  List<dynamic>? _addressList;
  int groupIndex = 0;

  PopupMenu? menu;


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
          title: LanguageLocalizations.of(context).address_book,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,

          child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    child: RefreshListView(
                      itemCount: _addressList == null ? 0 : _addressList?.length,
                      onInit: (widget) async {
                        getAddressList();
                      },
                      onRefresh: (widget) async {
                        getAddressList();
                      },
                      emptyDataView: Expanded(
                        child: Container(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(LanguageLocalizations.of(context).no_address),
                              Container(height: 5,),
                              Text(LanguageLocalizations.of(context).add_address_transfer,style: TextStyle(fontSize: 12,),),
                            ],
                          ),
                        ),
                      ),
                      itemBuilder: (context,index){
                        var item = _addressList?[index];
                        GlobalKey key = GlobalKey();
                        return SmartButton(
                          key: key,
                          height: 60,
                          onPressed: (){
                            Navigator.of(context).pop(item["address"]);
                          },
                          onLongPress: (){
                            showAddressMenu(item,key);
                          },
                          child: Container(
                            margin: EdgeInsets.only(left: 15,right: 15),
                            child: Row(
                              children: [
                                RandomAvatar(item["address"], height: 40 , width: 40),
                                Container(width: 10,),
                                Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(item["name"]),
                                        Container(height: 2,),
                                        Text(item["address"],style: Constant.subText,)
                                      ],
                                    )
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    )
                ),


                Container(
                  child: MainButton(LanguageLocalizations.of(context).add_address,
                      height: 50,
                      borderRadius: BorderRadius.circular(50),
                      onTap: () async {
                        var result = await Navigator.of(context).pushNamed("address_book_add");
                        if(result == true){
                          getAddressList();
                        }
                      }

                  ),
                  margin: EdgeInsets.all(15),
                ),

              ],
            ),
          ),
        )
    );

  }

  void getAddressList(){
    setState(() {
      _addressList = Global.profile.currentNetwork?.addressBook;
    });
  }



  void showAddressMenu(dynamic address,GlobalKey? key){
    menu = PopupMenu(
        config: MenuConfig(
          itemHeight: 50,
          itemWidth: 90,
          type: MenuType.grid,
          backgroundColor: ColorStyle.cardBackgroundColor,
          lineColor: ColorStyle.lineColor,
        ),
        items: [
          MenuItem(title: LanguageLocalizations.of(context).delete,textStyle: TextStyle(fontSize: 14)),
        ],
        onClickMenu: (item) async {
          if(item.menuTitle == LanguageLocalizations.of(context).delete){
            Global.profile.currentNetwork?.removeAddress(address["address"]);
            getAddressList();
          }
        },
        onDismiss: (){

        },
        context: context);

    menu?.show(widgetKey: key);
  }
}
