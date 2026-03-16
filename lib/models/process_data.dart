import 'package:flutter/foundation.dart';

class ProcessData {
  final int port;
  final String process;
  final int pid;
  final String protocol;

  ProcessData({
    required this.port,
    required this.process,
    required this.pid,
    required this.protocol,
  });

  factory ProcessData.fromOutputList(List<String> parts) {
    // 1. PORT (works for 127.0.0.1:xxxx, *:3000, [::]:3306 etc.)
    int port = 0;
    for (var p in parts) {
      if (p.contains(':')) {
        final last = p.split(':').last;
        port = int.tryParse(last) ?? 0;
        if (port > 0) break;
      }
    }

    // 2. Reconstruct users field (handles split lines like Next.js)
    String usersField = '';
    for (int i = 0; i < parts.length; i++) {
      if (parts[i].startsWith('users:(')) {
        usersField = parts[i];
        // Append next part(s) if they contain pid= (Next.js case)
        if (i + 1 < parts.length && parts[i + 1].contains('pid=')) {
          usersField += parts[i + 1];
        }
        break;
      }
    }

    final processRegex = RegExp(r'"([^"]+)"');
    final pidRegex = RegExp(r'pid=(\d+)');

    final processMatch = processRegex.firstMatch(usersField);
    final pidMatch = pidRegex.firstMatch(usersField);

    String processName = processMatch?.group(1) ?? 'unknown';
    int pid = int.tryParse(pidMatch?.group(1) ?? '0') ?? 0;

    // Clean ugly names (Next.js, Electron, etc.)
    if (processName.contains(',')) {
      processName = processName.split(',').first.trim();
    }
    if (processName.contains('(')) {
      processName = processName.split('(').first.trim();
    }

    final protocol = parts.isNotEmpty ? parts[0] : 'unknown';

    // Debug (remove after testing)
    debugPrint('Parsed → Port: $port | Process: $processName | PID: $pid | Raw users: $usersField');

    return ProcessData(
      port: port,
      process: processName,
      pid: pid,
      protocol: protocol,
    );
  }
}