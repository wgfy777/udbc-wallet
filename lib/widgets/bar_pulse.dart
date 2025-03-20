import 'package:flutter/material.dart';

import 'bar.dart';
import 'delay_tween.dart';


///
/// desc:
///

class BarPulseLoading extends StatefulWidget {
  final double width;
  final double height;
  final Color color;
  final BorderRadiusGeometry borderRadius;
  final Duration duration;
  final Curve curve;
  final bool playing;

  const BarPulseLoading(
      {Key? key,
        this.width = 2.0,
        this.height = 15.0,
        this.color = Colors.white,
        this.playing = false,
        this.borderRadius = const BorderRadius.all(Radius.circular(3)),
        this.duration = const Duration(milliseconds: 800),
        this.curve = Curves.linear})
      : super(key: key);

  @override
  _BarPulseLoadingState createState() => _BarPulseLoadingState();
}

class _BarPulseLoadingState extends State<BarPulseLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController(value: 0.15,vsync: this, duration: widget.duration);
    super.initState();
  }

  @override
  void didUpdateWidget(covariant BarPulseLoading oldWidget) {
    super.didUpdateWidget(oldWidget);
    if(widget.playing){
      _controller.repeat();
    }else{
      _controller.value = 0.15;
      _controller.stop(canceled: false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(10, (index) {
        return ScaleTransition(
          scale: DelayTween(begin: 1.0, end: 2.3, delay: index * .2).animate(
              CurvedAnimation(parent: _controller, curve: widget.curve)),
          child: Bar(
            color: widget.color,
            width: widget.width,
            borderRadius: widget.borderRadius,
            height: widget.height,
          ),
        );
      }),
    );
  }
}