import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';
import '../../core/components/status_badge.dart';

class TimelinePane extends StatelessWidget {
  const TimelinePane({
    super.key,
    required this.evidence,
  });

  final AdminEvidence evidence;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final events = evidence.application.timeline;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lịch sử hồ sơ và lần xử lý',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.primary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hồ sơ ...${evidence.application.id.length > 8 ? evidence.application.id.substring(evidence.application.id.length - 8) : evidence.application.id} · Phiên bản ${evidence.application.version}',
                      style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                    ),
                  ],
                ),
                StatusBadge(status: evidence.application.status),
              ],
            ),
            const SizedBox(height: 16),
            if (events.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F8FB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCBD8E3)),
                ),
                child: const Text(
                  'Chưa có sự kiện lịch sử từ máy chủ.',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                  columns: const [
                    DataColumn(label: Text('Thời gian (UTC)', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Sự kiện', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Lần xử lý', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Tác nhân', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Lý do', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: [
                    for (final ev in events)
                      DataRow(
                        cells: [
                          DataCell(Text(ev.occurredAt.isEmpty ? '—' : ev.occurredAt)),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                ev.status,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ),
                          DataCell(Text(ev.runId ?? '—')),
                          DataCell(Text(ev.actor ?? '—')),
                          DataCell(Text(ev.reason ?? '—')),
                        ],
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Text(
              'Lịch sử ghi nhận các mốc xử lý hồ sơ theo thời gian rõ ràng và minh bạch. Không trộn kết quả run cũ vào run hiện hành.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
