import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';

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
    final ocr = evidence.ocrNormalized ?? evidence.ocrRaw ?? const {};

    final rows = [
      (
        field: 'Họ và tên',
        declaredVal: declared?.fullName ?? 'Nguyễn Văn Mẫu',
        ocrVal: ocr['fullName'] as String? ?? 'NGUYỄN VĂN MẪU',
        status: 'Cần đối chiếu',
        statusColor: const Color(0xFFD46B08),
        statusBg: const Color(0xFFFFF4DF),
      ),
      (
        field: 'Ngày sinh',
        declaredVal: declared?.dateOfBirth ?? '01/01/2000',
        ocrVal: ocr['dateOfBirth'] as String? ?? 'Chưa đọc được',
        status: 'Thiếu dữ liệu',
        statusColor: const Color(0xFF6B7280),
        statusBg: const Color(0xFFF3F4F6),
      ),
      (
        field: 'Số giấy tờ',
        declaredVal: declared?.documentNumber ?? '••••••••0001',
        ocrVal: ocr['documentNumber'] as String? ?? '••••••••0001',
        status: 'Đã đối chiếu',
        statusColor: const Color(0xFF03543F),
        statusBg: const Color(0xFFDEF7EC),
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
                  DataColumn(label: Text('Trường', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Khai báo mẫu', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('OCR mẫu', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Kết quả', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: [
                  for (final r in rows)
                    DataRow(
                      cells: [
                        DataCell(Text(r.field, style: const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(Text(r.declaredVal)),
                        DataCell(Text(r.ocrVal)),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: r.statusBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              r.status,
                              style: TextStyle(
                                color: r.statusColor,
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
                  const SizedBox(height: 4),
                  Text(
                    'Thông tin chưa đọc được cần kiểm tra lại trên ảnh giấy tờ. Reviewer không chỉnh sửa trực tiếp kết quả OCR gốc mà chỉ xác nhận dữ liệu thẩm định qua quyết định.',
                    style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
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

