import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CountdownTimerProvider extends ChangeNotifier {
  Duration timeRemaining;
  final String uniqueKey;
  Timer? _timer;

  //static const String _keyEndTime = 'end_time_countdown';

  CountdownTimerProvider({
    required this.uniqueKey,
    required this.timeRemaining,
  }) {
    _initializeTimer();
  }

  Future<void> _initializeTimer() async {
    final prefs = await SharedPreferences.getInstance();
    //final int? endTimeMillis = prefs.getInt(_keyEndTime);
    //final now = DateTime.now();
    final key = 'end_time_$uniqueKey';
    final int? endTimeMillis = prefs.getInt(key);
    final now = DateTime.now();

    if (endTimeMillis == null) {
      final endTime = now.add(timeRemaining);
      await prefs.setInt(key, endTime.millisecondsSinceEpoch);
      timeRemaining = endTime.difference(now);
    } else {
      final endTime = DateTime.fromMillisecondsSinceEpoch(endTimeMillis);
      timeRemaining = endTime.difference(now);
      if (timeRemaining.isNegative) {
        timeRemaining = Duration.zero;
      }
    }
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (timeRemaining.inSeconds > 0) {
        timeRemaining -= const Duration(seconds: 1);
        notifyListeners();
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}