import 'package:flutter/material.dart';
import 'package:which_port/models/process_data.dart';

class ProcessTable extends StatelessWidget {
  final List<ProcessData> processes;
  final Function(ProcessData) onKill;

  const ProcessTable({
    super.key,
    required this.processes,
    required this.onKill,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Table Header
          Container(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF3F4F6),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildHeaderCell(context, 'Port', 0.15),
                _buildHeaderCell(context, 'Process', 0.25),
                _buildHeaderCell(context, 'PID', 0.15),
                _buildHeaderCell(context, 'Protocol', 0.2),
                _buildHeaderCell(context, 'Action', 0.25),
              ],
            ),
          ),
          // Table Rows
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: processes.length,
            itemBuilder: (context, index) {
              final process = processes[index];
              final isLast = index == processes.length - 1;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        _buildCell(context, process.port.toString(), 0.15),
                        _buildCell(context, process.process, 0.25),
                        _buildCell(context, process.pid.toString(), 0.15),
                        _buildCell(context, process.protocol, 0.2),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.25,
                          child: _buildKillButton(context, process),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(
                        height: 1,
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(BuildContext context, String text, double flex) {
    return Expanded(
      flex: (flex * 100).toInt(),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }

  Widget _buildCell(BuildContext context, String text, double flex) {
    return Expanded(
      flex: (flex * 100).toInt(),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildKillButton(BuildContext context, ProcessData process) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ElevatedButton(
      onPressed: () => onKill(process),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFEF4444),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      child: Text(
        'Kill (port ${process.port})',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}