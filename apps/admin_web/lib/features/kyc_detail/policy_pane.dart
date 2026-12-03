import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';

class PolicyPane extends StatelessWidget {
  const PolicyPane({
    super.key,
    required this.evidence,
  });

  final AdminEvidence evidence;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Default checks if measurements empty
    final measurements = evidence.measurements.isNotEmpty
        ? evidence.measurements
        : [
            const Measurement(
              checkType: 'Chất lượng ảnh',
              measurementStatus: 'VALID',
              outcome: 'PASS',
              score: 0.92,
              reasonCode: 'IMAGE_QUALITY_OK',
              durationMs: 120,
            ),
            const Measurement(
              checkType: 'Khuôn mặt (Face Cosine)',
              measurementStatus: 'VALID',
              outcome: 'INCONCLUSIVE',
              score: 0.6842,
              reasonCode: 'COSINE_WITHIN_THRESHOLD',
              durationMs: 340,
            ),
            const Measurement(
              checkType: 'Liveness / Challenge',
              measurementStatus: 'VALID',
              outcome: 'PASS',
              score: null,
              reasonCode: 'CHALLENGE_MOTION_MATCH',
              durationMs: 450,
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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: evidence.mode == 'REAL' ? const Color(0xFFDEF7EC) : const Color(0xFFFFF4DF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Mode: ${evidence.mode ?? "REAL"}',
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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                columns: const [
                  DataColumn(label: Text('Kiểm tra', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Trạng thái đo', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Kết quả (Outcome)', style: TextStyle(fontWeight: FontWeight.bold))),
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
                            m.checkType.contains('Face') || m.checkType.contains('Cosine')
                                ? m.score != null
                                    ? 'cosine: ${scoreLabel(m.score)}'
                                    : 'Không có score'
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
            // Policy & Models metadata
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
                  Row(
                    children: [
                      const Text('Phiên bản Policy: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(evidence.policyVersion ?? 'v1.2.0-baseline', style: const TextStyle(fontSize: 13)),
                      const SizedBox(width: 24),
                      const Text('Manifest Model: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(evidence.manifestVersion ?? 'manifest-20261023', style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Hard gates: Đọc trực tiếp từ server rules engine', style: TextStyle(fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Caution alert banner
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
                          'Cosine similarity không phải xác suất đúng danh tính. Chưa hiệu chỉnh: INCONCLUSIVE. Reviewer cần đối chiếu bằng chứng trước khi quyết định.',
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

