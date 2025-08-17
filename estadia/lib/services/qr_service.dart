import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/material.dart';

class QrService {
  static Widget generarQr(String data, {double size = 200}) {
    return QrImageView(
      data: data,
      size: size,
      backgroundColor: Colors.white,
    );
  }
}
