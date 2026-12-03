import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';
import '../../core/components/status_badge.dart';

class OcrComparisonPane extends StatelessWidget {
  const OcrComparisonPane({
    super.key,
    required this.evidence,
  });

  final AdminEvidence evidence;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final declared = evidence.application.declared;
    final ocrRaw = evidence.ocrRaw ?? const {};
    final ocrNorm = evidence.ocrNormalized ?? const {};
    final reviewed = evidence.reviewedFields ?? const {};

    String valueOrPlaceholder(Object? rawVal, String fallback) {
      if (rawVal == null) return fallback;
      final str = rawVal.toString().trim();
      return str.isEmpty ? fallback : str;
    }

    ({String label, Color fg, Color bg}) matchBadge(
      String? declaredVal,
      String? normVal,
    ) {
      if (normVal == null || normVal.trim().isEmpty) {
        return (
          label: 'Thiếu dữ liệu',
          fg: const Color(0xFF6B7280),
          bg: const Color(0xFFF3F4F6),
        );
      }
      if (declaredVal != null &&
          declaredVal.trim().toLowerCase() == normVal.trim().toLowerCase()) {
        return (
          label: 'Đã đối chiếu',
          fg: const Color(0xFF03543F),
          bg: const Color(0xFFDEF7EC),
        );
      }
      return (
        label: 'Cần đối chiếu',
        fg: const Color(0xFFD46B08),
        bg: const Color(0xFFFFF4DF),
      );
    }

    final rows = [
      (
        field: 'Họ và tên',
        declaredVal: valueOrPlaceholder(declared?.fullName, 'Chưa khai báo'),
        rawVal: valueOrPlaceholder(ocrRaw['fullName'], 'Chưa đọc được'),
        normVal: valueOrPlaceholder(ocrNorm['fullName'], 'Chưa đo'),
        reviewedVal: valueOrPlaceholder(reviewed['fullName'], 'Chưa xác nhận'),
        badge: matchBadge(declared?.fullName, ocrNorm['fullName']?.toString()),
      ),
      (
        field: 'Ngày sinh',
        declaredVal: valueOrPlaceholder(declared?.dateOfBirth, 'Chưa khai báo'),
        rawVal: valueOrPlaceholder(ocrRaw['dateOfBirth'], 'Chưa đọc được'),
        normVal: valueOrPlaceholder(ocrNorm['dateOfBirth'], 'Chưa đo'),
        reviewedVal: valueOrPlaceholder(reviewed['dateOfBirth'], 'Chưa xác nhận'),
        badge: matchBadge(declared?.dateOfBirth, ocrNorm['dateOfBirth']?.toString()),
      ),
      (
        field: 'Số giấy tờ',
        declaredVal: valueOrPlaceholder(declared?.documentNumber, 'Chưa khai báo'),
        rawVal: valueOrPlaceholder(ocrRaw['documentNumber'], 'Chưa đọc được'),
        normVal: valueOrPlaceholder(ocrNorm['documentNumber'], 'Chưa đo'),
        reviewedVal: valueOrPlaceholder(reviewed['documentNumber'], 'Chưa xác nhận'),
        badge: matchBadge(declared?.documentNumber, ocrNorm['documentNumber']?.toString()),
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
                      'Đối chiếu OCR với khai báo',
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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(colors.primaryContainer.withValues(alpha: 0.4)),
                columns: const [
                  DataColumn(label: Text('Trường', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Khai báo', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('OCR gốc (Raw)', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('OCR chuẩn hóa', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Reviewer xác nhận', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Kết quả', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: [
                  for (final r in rows)
                    DataRow(
                      cells: [
                        DataCell(Text(r.field, style: const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(Text(r.declaredVal)),
                        DataCell(Text(r.rawVal, style: const TextStyle(fontFamily: 'monospace', fontSize: 12))),
                        DataCell(Text(r.normVal)),
                        DataCell(Text(r.reviewedVal)),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: r.badge.bg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              r.badge.label,
                              style: TextStyle(
                                color: r.badge.fg,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCBD8E3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 18, color: colors.primary),
                      const SizedBox(width: 8),
                      const Text(
                        'Đối chiếu trước khi quyết định',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Không sửa OCR gốc hoặc snapshot; reviewer xác nhận tách riêng và không làm ground truth tự động.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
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
