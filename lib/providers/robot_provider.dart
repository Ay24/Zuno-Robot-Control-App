import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class RobotProvider extends ChangeNotifier {
  final DatabaseReference _robotsRef = FirebaseDatabase.instance.ref('robots');
  List<String> _robotIds = [];
  String? _selectedRobot;
  Map<String, dynamic> _robotStatus = {};

  RobotProvider() {
    _robotsRef.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        _robotIds = data.keys.map((e) => e.toString()).toList();
        _robotStatus = {
          for (final id in _robotIds)
            id: (data[id]['status'] ?? {}) as Map<dynamic, dynamic>
        };
        _selectedRobot ??= _robotIds.isNotEmpty ? _robotIds.first : null;
        notifyListeners();
      }
    });
  }

  List<String> get robotIds => _robotIds;
  String? get selectedRobot => _selectedRobot;
  Map<String, dynamic> get robotStatus => _robotStatus;

  void selectRobot(String id) {
    _selectedRobot = id;
    notifyListeners();
  }
} 