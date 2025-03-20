

import 'package:flutter/material.dart';

import 'dart:async';
import 'package:flutter/cupertino.dart';

// 上下滚动的消息轮播
class MarqueePortraitView extends StatefulWidget {
  /// 子视图数量
  final int? count;
  ///子视图构建器
  final IndexedWidgetBuilder? itemBuilder;
  ///轮播的时间间隔
  final int loopSeconds;

  const MarqueePortraitView({
    Key? key,
    @required this.count,
    @required this.itemBuilder,
    this.loopSeconds = 5,
  }) : super(key: key);

  @override
  State createState() => _MarqueePortraitViewState();
}

class _MarqueePortraitViewState extends State<MarqueePortraitView> {
  PageController? _controller;
  Timer? _timer;
  double _boxWidth = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _timer = Timer.periodic(Duration(seconds: widget.loopSeconds), (timer) {
      if (_controller?.page != null && (widget.count ?? 0) > 0) {
        // 如果当前位于最后一页，则直接跳转到第一页，两者内容相同，跳转时视觉上无感知
        if (_controller!.page!.round() >= widget.count!) {
          _controller?.jumpToPage(0);
        }
        _controller?.nextPage( duration: const Duration(seconds: 1), curve: Curves.linear);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (BuildContext context, BoxConstraints constraints){
      _boxWidth = constraints.maxWidth;
      return PageView.builder(
        scrollDirection: Axis.vertical,
        controller: _controller,
        itemBuilder: (buildContext, index) {
          if (index < widget.count!) {
            return widget.itemBuilder!(buildContext, index);
          } else {
            return widget.itemBuilder!(buildContext, 0);
          }
        },
        itemCount: widget.count! + 1,
      );
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    _timer?.cancel();
    super.dispose();
  }
}

