import 'dart:async';

import 'package:flutter/material.dart';
import 'package:which_port/services/ports_service.dart';
import 'package:which_port/types.dart';

class PortMonitor {
  final controller = StreamController<ProcList>.broadcast();

  Timer? timer;
  bool _running = false;

  Stream<ProcList> get portsStream => controller.stream;

  void dispose() {
    timer?.cancel();
    timer = null;
    if (!controller.isClosed) controller.close();
  }

  void start() {
    timer ??= Timer.periodic(Duration(milliseconds: 2500), (_) async {
      if (_running) return;
      _running = true;
      try {
        final ports = await PortsService.fetchPorts();
        if (!controller.isClosed) controller.add(ports);
      } catch (e) {
        debugPrint("PortMonitor error: $e");
      } finally {
        _running = false;
      }
    });
  }
}
