import 'package:flutter/material.dart';
import 'package:which_port/services/port_monitor.dart';
import 'package:which_port/services/ports_service.dart';
import 'package:which_port/types.dart';

import '../models/process_data.dart';
import '../widgets/process_table.dart';

class HomeScreen extends StatefulWidget {
  final ValueNotifier<ThemeMode> themeNotifier;
  const HomeScreen({super.key, required this.themeNotifier});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final bool _isDarkMode = false;
  final PortMonitor monitor = PortMonitor();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Running Processes'),
        elevation: 0,
        actions: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: widget.themeNotifier,
            builder: (context, mode, child) {
              final isDark = mode == ThemeMode.dark;
              return IconButton(
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () {
                  widget.themeNotifier.value = isDark
                      ? ThemeMode.light
                      : ThemeMode.dark;
                },
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Active Connections',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: StreamBuilder<ProcList>(
                  stream: monitor.portsStream,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return Center(child: CircularProgressIndicator());
                    }

                    final ports = snapshot.data!;

                    return ProcessTable(
                      processes: ports,
                      onKill: _handleKillProcess,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    monitor.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    monitor.start();
  }

  void _handleKillProcess(ProcessData process) async {
    final messenger = ScaffoldMessenger.of(context);

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Killing ${process.process} on port ${process.port} (PID: ${process.pid})...',
        ),
        duration: const Duration(seconds: 1),
      ),
    );

    try {
      await PortsService.killProcess(process.pid, process.port);

      messenger.showSnackBar(
        SnackBar(
          content: Text('✅ Killed ${process.process} (port ${process.port})'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('❌ Failed to kill: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }
}
