import 'dart:math';

import 'package:flutter/material.dart';

class BlockchainPixelAvatar extends StatelessWidget{

  final String address;
  final int size;

  BlockchainPixelAvatar({required this.address, required this.size});


  @override
  Widget build(BuildContext context) {
    final pixels = _generatePixels();
    return Container(
      width: size.toDouble(),
      height: size.toDouble(),
      child: GridView.count(
        crossAxisCount: 8,
        children: List.generate(64, (index) {
          final color = pixels[index];
          return _Pixel(color: color);
        }),
      ),
    );
  }

  List<Color> _generatePixels() {
    final random = Random(address.hashCode);
    final pixels = List<Color>.generate(64, (index) {
      final red = random.nextInt(256);
      final green = random.nextInt(256);
      final blue = random.nextInt(256);
      return Color.fromARGB(255, red, green, blue);
    });
    return pixels;
  }

}

class _Pixel extends StatelessWidget {
  final Color color;

  _Pixel({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
    );
  }
}
