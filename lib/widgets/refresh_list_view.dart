import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/country_code.dart';
import 'package:FlutterProject/widgets/authorization/authorization.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:FlutterProject/states/profile_change_notifier.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';


typedef InitCallback = Future<void> Function(RefreshListView refreshListView);
typedef LoadMoreCallback = Future<void> Function(RefreshListView refreshListView);
typedef RefreshCallback<T> = Future<void> Function(RefreshListView refreshListView);

class RefreshListView extends StatefulWidget {

  InitCallback? onInit;
  RefreshCallback? onRefresh;
  LoadMoreCallback? onLoadMore;
  ScrollController? scrollController;
  Widget? loadingView;
  Widget? emptyDataView;
  Widget? loadMoreView;
  final IndexedWidgetBuilder? itemBuilder;
  final int? itemCount;

  RefreshListView({
    Key? key,
    @required this.itemCount,
    @required this.itemBuilder,
    this.onInit,
    this.onRefresh,
    this.onLoadMore,
    this.scrollController,
    this.loadingView,
    this.emptyDataView,
    this.loadMoreView,
  }) : super(key: key);

  _RefreshListViewState? _refreshListViewState;

  @override
  State createState() => _refreshListViewState = _RefreshListViewState(
      this.itemBuilder,
      this.onInit,
      this.onRefresh,
      this.onLoadMore,
      this.scrollController,
      this.loadingView,
      this.emptyDataView,
      this.loadMoreView);

  void setItemData(List? itemData){
    _refreshListViewState?.setItemData(itemData);
    _refreshListViewState?.loading = false;
  }


}

class _RefreshListViewState extends State<RefreshListView> {


  GlobalKey _globalKey = GlobalKey();

  _RefreshListViewState(
      this.itemBuilder,
      this.onInit,
      this.onRefresh,
      this.onLoadMore,
      this.controller,
      this.loadingView,
      this.emptyDataView,
      this.loadMoreView,);

  InitCallback? onInit;
  RefreshCallback? onRefresh;
  LoadMoreCallback? onLoadMore;
  ScrollController? controller;
  Widget? loadingView;
  Widget? emptyDataView;
  Widget? loadMoreView;
  bool loading = true;
  bool? isLoadMore;
  var textTip = "";
  var itemHeight = 0.0;
  IndexedWidgetBuilder? itemBuilder;

  @override
  void initState() {
    super.initState();
    if(controller == null){
      controller = ScrollController();
    }
    controller?.addListener(() async {
      if (controller?.position.pixels == controller?.position.maxScrollExtent && widget.itemCount! > 10) {
          if(onLoadMore != null){
            setState(() {
              isLoadMore = true;
              loading = true;
            });
            checkNetwork();
            await onLoadMore!(widget);
            setState(() {
              isLoadMore = false;
              loading = false;
            });
          }
      }
    });


    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      if(onInit != null){
        await onInit!(widget);
        setState(() {
          loading = false;
        });
        Future.delayed(Duration(milliseconds: 100),(){
          checkNetwork();
        });
      }
      var renderBox = _globalKey.currentContext?.findRenderObject() as RenderBox;
      if(renderBox != null){
        setState(() {
          itemHeight = renderBox.size.height;
        });
      }
    });
  }




  void checkNetwork() async {
    var text = LanguageLocalizations.of(getCurrentContext()).none_data;
    var result = await isNetworking();
    if(result == false){
      text = LanguageLocalizations.of(getCurrentContext()).network_error;
    }
    setState(() {
      textTip = text;
    });
  }


  @override
  void didUpdateWidget(covariant RefreshListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if(oldWidget.itemCount != widget.itemCount){
      setState(() {

      });
    }
  }


  @override
  void dispose() {
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      removeTop: true,
      context: context,
      child: RefreshIndicator(
        color: ColorStyle.themeLightColor,
        onRefresh: () async {
          if(onRefresh != null){
            setState(() {
              isLoadMore = false;
              // loading = true;
            });
            checkNetwork();
            await onRefresh!(widget);
            setState(() {
              isLoadMore = false;
              // loading = false;
            });
          }
        },
        key: _globalKey,
        child: widget.itemCount != null && widget.itemCount! > 0
            ? ListView.builder(
            padding: EdgeInsets.zero,
            controller: controller,
            itemCount: (widget.itemCount ?? 0) + 1,
            physics: AlwaysScrollableScrollPhysics(),
            itemBuilder: (BuildContext context, int index) {
              if (index == widget.itemCount) {
                return loadMoreView ?? createLoadMoreView();
              } else {
                return itemBuilder!(context,index);
              }
            })
            : loading == true ? (loadingView ?? createLoadingView()) :
        ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: 1,
            physics: AlwaysScrollableScrollPhysics(),
            itemBuilder: (BuildContext context, int index) {
              return Container(
                width: double.infinity,
                height: itemHeight,
                child: (emptyDataView ?? createEmptyDataView()),
              );
            }),
      ),
    );

  }



  Widget createLoadMoreView(){
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: isLoadMore != null && isLoadMore == true ? Container(
        alignment: Alignment.center,
        height: 20,
        child: Container(
          width: 14,
          height: 14,
          alignment: Alignment.center,
          child: CircularProgressIndicator(color: ColorStyle.themeColor,strokeWidth: 2,),
        ),
      ) : Container(height: 20,),
    );
  }

  Widget createLoadingView(){
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: new Center(
          child: Opacity(
            opacity: loading == true ? 1.0 : 0.0,
            child: new CircularProgressIndicator(color: ColorStyle.themeLightColor,),
          )
      ),
    );
  }

  Widget createEmptyDataView(){
    return Center(
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(top: 50),
            child: Image.asset('images/img_no_data.png',width: 100,height: 100,),
          ),
          SizedBox(height: 30,),
          Text(textTip,style: TextStyle(color: ColorStyle.subTextColor),)
        ],
      ),
    );
  }

  void setItemData(List? itemData){
    setState(() {
      // this.widget.data = itemData;
    });
  }

}
