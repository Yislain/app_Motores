import 'package:flutter/material.dart';
import '../models/test_record.dart';

class TestProvider with ChangeNotifier {
  TestRecord? _testActual;

  TestRecord? get testActual => _testActual;

  void asignarTest(TestRecord test) {
    _testActual = test;
    notifyListeners();
  }

  void limpiarTest() {
    _testActual = null;
    notifyListeners();
  }
}
