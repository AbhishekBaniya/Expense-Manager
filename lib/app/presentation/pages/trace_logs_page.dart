import 'package:expense_manager/app/core/utils/app_logger.dart';
import 'package:expense_manager/app/core/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

class TraceLogsPage extends StatelessWidget {
  const TraceLogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final logger = Get.find<IAppLogger>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('System Traces & Logs'),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Export Logs',
              onPressed: () {
                final dump = logger.exportLogsAsText();
                if (dump.isNotEmpty) {
                  SharePlus.instance.share(
                    ShareParams(text: dump, subject: 'Expense Manager Logs'),
                  );
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Clear Logs',
              onPressed: logger.clearAll,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.timeline), text: 'Traces'),
              Tab(icon: Icon(Icons.terminal), text: 'Logs'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: Execution Traces & Latencies
            Obx(() {
              if (logger.traces.isEmpty) {
                return const Center(child: Text('No traces recorded yet.'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: logger.traces.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final span = logger.traces[index];
                  return ListTile(
                    leading: Icon(
                      span.isSuccess ? Icons.check_circle : Icons.error,
                      color: span.isSuccess ? Colors.green : Colors.red,
                    ),
                    title: Text(
                      span.operationName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      'Layer: ${span.layer.name} • ID: ${span.traceId.substring(0, 8)}\n${span.attributes}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: Chip(
                      label: Text(
                        span.durationMs != null
                            ? '${span.durationMs} ms'
                            : 'Running...',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),

            // TAB 2: Structured Console Logs
            Obx(() {
              if (logger.logs.isEmpty) {
                return const Center(child: Text('No logs recorded yet.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: logger.logs.length,
                itemBuilder: (context, index) {
                  final entry = logger.logs[index];
                  final color = switch (entry.level) {
                    LogLevel.error => Colors.red,
                    LogLevel.warn => Colors.orange,
                    LogLevel.info => Colors.teal,
                    LogLevel.debug => Colors.grey,
                  };
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SelectableText(
                      entry.formattedLine,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: color,
                      ),
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
