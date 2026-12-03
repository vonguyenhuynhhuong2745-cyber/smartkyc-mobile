import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';
import '../../core/components/status_badge.dart';
import '../review/technical_retry_dialog.dart';

class CurrentRunTab extends StatelessWidget {
  const CurrentRunTab({
    super.key,
    required this.evidence,
    required this.onRetrySuccess,
  });

  final AdminEvidence evidence;
  final VoidCallback onRetrySuccess;

  @override
  Widget build(BuildContext context) {
    final isError = evidence.application.status == KycStatus.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lần xử lý hiện hành (Current Run)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                StatusBadge(status: evidence.application.status),
              ],
            ),
            const SizedBox(height: 16),
            // Current run info card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8FB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCBD8E3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Hồ sơ ID', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        SelectableText(evidence.application.id, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Run ID', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(evidence.currentRunId ?? 'Chưa tạo run', style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Chế độ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(evidence.mode ?? 'REAL', style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Checklist
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFCBD8E3)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kiểm tra trước khi chạy lại (F33 Retry Readiness)',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        const _ChecklistItem(text: 'Bằng chứng ảnh/video vẫn còn nguyên vẹn trên server'),
                        const _ChecklistItem(text: 'Tài khoản người dùng và consent còn đầy đủ hiệu lực'),
                        const _ChecklistItem(text: 'Hồ sơ không thuộc danh sách đang yêu cầu hủy/xóa dữ liệu'),
                        const _ChecklistItem(text: 'Nguyên nhân kỹ thuật phía AI worker đã được khắc phục'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                // Actions & Explanation
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4DF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFD591)),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nguyên tắc Retry kỹ thuật',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD46B08)),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Retry tạo run mới trên cùng snapshot dữ liệu. Không thay đổi ảnh, video hoặc giả lập kết quả AI.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF595959)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: isError
                            ? () {
                                showDialog(
                                  context: context,
                                  builder: (context) => TechnicalRetryDialog(
                                    evidence: evidence,
                                    onSuccess: onRetrySuccess,
                                  ),
                                );
                              }
                            : null,
                        child: Text(isError ? 'Thử xử lý lại kỹ thuật' : 'Chưa đủ điều kiện retry (Không phải ERROR)'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  const _ChecklistItem({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_box_outlined, size: 20, color: Color(0xFF2F5E7E)),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

