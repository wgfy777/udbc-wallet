import 'dart:typed_data';

extension Uint8ListExtension on Uint8List {
  String toHex() {
    return this.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }
}