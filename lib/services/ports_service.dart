import 'dart:io';

import 'package:flutter/material.dart';
import 'package:which_port/types.dart';

import '../models/process_data.dart';

class PortsService {
  static Future<ProcList> fetchPorts() async {
    ProcList ports = [];
    ProcessResult processResult;
    try {
      processResult = await Process.run("ss", ['-tulpn', "state", "listening"]);

      var lines = (processResult.stdout as String)
          .split("\n")
          .toList()
          .skip(1); // skip irrelevant first output

      for (var line in lines) {
        var parts = line.split(" ").where((String r) => r.isNotEmpty).toList();
        debugPrint("parts: $parts ");

        // avoid adding empty line (or lines with too few columns in general.)
        if (parts.length >= 4) {
          ports.add(ProcessData.fromOutputList(parts));
        }
      }
    } catch (e) {
      return [];
    }

    return ports;
  }

  static Future<void> killProcess(int pid, int port) async {
    if (pid > 0) {
      // First try direct PID kill (fastest)
      final pidResult = await Process.run("kill", ["-9", pid.toString()]);
      if (pidResult.exitCode == 0) {
        debugPrint("Killed by PID $pid");
        return;
      }
      debugPrint("PID kill failed, falling back to fuser...");
    }

    // Fallback: kill by port (works even if PID is a child or npm wrapper)
    final fuserResult = await Process.run('fuser', [
      '-k',
      '-n',
      'tcp',
      port.toString(),
    ]);

    if (fuserResult.exitCode != 0) {
      throw Exception(
        fuserResult.stderr.isNotEmpty
            ? fuserResult.stderr.trim()
            : "Failed to kill port $port (PID $pid)",
      );
    }
    debugPrint("Killed by port $port via fuser");
  }
}
