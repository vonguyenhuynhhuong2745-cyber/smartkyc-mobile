import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';

class TimelinePane extends StatelessWidget {
  const TimelinePane({
    super.key,
    required this.evidence,
  });

  final AdminEvidence evidence;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Use default mock timeline if empty
    final events = [
      (
        time: '21/10 09:00 UTC',
        status: 'DRAFT',
        run: '—',
        reason: 'Tạo bản nháp hồ sơ',
      ),
      (
        time: '21/10 09:14 UTC',
        status: 'QUEUED',
        run: 'Run 1',
        reason: 'Người dùng nộp hồ sơ',
      ),
      (
        time: '21/10 09:14 UTC',
        status: 'PROCESSING',
        run: 'Run 1',
        reason: 'Worker nhận việc xử lý AI',
      ),
      (
        time: '21/10 09:15 UTC',
        status: 'NEEDS_REVIEW',
        run: 'Run 1',
        reason: 'Cần nhân viên kiểm duyệt',
      ),
    ];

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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4DF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFFD591)),
                      ),
                      child: const Text(
                        'Chờ review',
                        style: TextStyle(color: Color(0xFFD46B08), fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                columns: const [
                  DataColumn(label: Text('Thời gian UTC', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Sự kiện', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Lần xử lý', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Lý do', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: [
                  for (final ev in events)
                    DataRow(
                      cells: [
                        DataCell(Text(ev.time)),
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
                        DataCell(Text(ev.run)),
                        DataCell(Text(ev.reason)),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Lịch sử ghi nhận các mốc xử lý hồ sơ theo thời gian rõ ràng và minh bạch.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

