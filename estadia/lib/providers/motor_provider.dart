import 'package:flutter/material.dart';
import '../models/motor.dart';

class MotorProvider with ChangeNotifier {
  Motor? _motorSeleccionado;

  Motor? get motorSeleccionado => _motorSeleccionado;

  void seleccionarMotor(Motor motor) {
    _motorSeleccionado = motor;
    notifyListeners();
  }

  void limpiarMotor() {
    _motorSeleccionado = null;
    notifyListeners();
  }
}