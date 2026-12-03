import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';
import '../../core/components/status_badge.dart';

class PolicyPane extends StatelessWidget {
  const PolicyPane({
    super.key,
    required this.evidence,
  });

  final AdminEvidence evidence;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final measurements = evidence.measurements;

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
                      'Phép đo AI và policy',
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusBadge(status: evidence.application.status),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: evidence.mode == 'REAL' ? const Color(0xFFDEF7EC) : const Color(0xFFFFF4DF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Mode: ${evidence.mode ?? "Chưa xác nhận"}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: evidence.mode == 'REAL' ? const Color(0xFF03543F) : const Color(0xFFD46B08),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Auto-approve: OFF',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (measurements.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F8FB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCBD8E3)),
                ),
                child: const Text(
                  'Chưa có phép đo AI cho run hiện tại (Không tự tạo điểm 0% hoặc 100%).',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                  columns: const [
                    DataColumn(label: Text('Kiểm tra', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Trạng thái đo', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Kết quả (Outcome)', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Passed', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Giá trị đo', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Lý do (ReasonCode)', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: [
                    for (final m in measurements)
                      DataRow(
                        cells: [
                          DataCell(Text(m.checkType, style: const TextStyle(fontWeight: FontWeight.w600))),
                          DataCell(Text(m.measurementStatus)),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: m.outcome == 'PASS'
                                    ? const Color(0xFFDEF7EC)
                                    : m.outcome == 'FAIL'
                                        ? colors.errorContainer
                                        : const Color(0xFFFFF4DF),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                m.outcome,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: m.outcome == 'PASS'
                                      ? const Color(0xFF03543F)
                                      : m.outcome == 'FAIL'
                                          ? colors.error
                                          : const Color(0xFFD46B08),
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              m.passed == null
                                  ? '—'
                                  : (m.passed! ? 'PASS' : 'FAIL'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          DataCell(
                            Text(
                              m.checkType.toLowerCase().contains('face') ||
                                      m.checkType.toLowerCase().contains('cosine') ||
                                      m.checkType.contains('Khuôn mặt')
                                  ? (m.score != null ? 'cosine: ${scoreLabel(m.score)}' : 'Chưa đo')
                                  : scoreLabel(m.score),
                              style: const TextStyle(fontFamily: 'monospace'),
                            ),
                          ),
                          DataCell(Text(m.reasonCode, style: const TextStyle(fontSize: 12))),
                        ],
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8FB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCBD8E3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Phiên bản Policy: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            TextSpan(text: evidence.policyVersion ?? 'Chưa có', style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Manifest Model: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            TextSpan(text: evidence.manifestVersion ?? 'Chưa có', style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hard gates: Đọc trực tiếp từ server (${evidence.canApprove ? "Đạt điều kiện" : "Chưa đạt"})',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4DF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD591)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Color(0xFFD46B08)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tự duyệt đang tắt',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD46B08)),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Cosine similarity [-1, 1] không phải xác suất đúng danh tính. Chưa hiệu chỉnh: INCONCLUSIVE. Reviewer cần đối chiếu bằng chứng trước khi quyết định.',
                          style: TextStyle(fontSize: 13, color: Color(0xFF595959)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
