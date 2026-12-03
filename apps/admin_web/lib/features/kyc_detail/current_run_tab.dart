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
    final width = MediaQuery.sizeOf(context).width;

    final checklistBox = Container(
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
          const _ChecklistItem(text: 'Bằng chứng vẫn tồn tại trên server'),
          const _ChecklistItem(text: 'Tài khoản và consent còn hiệu lực'),
          const _ChecklistItem(text: 'Không có yêu cầu xóa dữ liệu'),
          const _ChecklistItem(text: 'Nguyên nhân kỹ thuật đã được xử lý'),
          if (evidence.blockedReasons.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Lý do đang chặn: ${evidence.blockedReasons.join("; ")}',
              style: const TextStyle(fontSize: 12, color: Color(0xFFA52B32), fontWeight: FontWeight.w500),
            ),
          ],
        ],
      ),
    );

    final actionBox = Column(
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
                'Retry tạo run mới trên cùng snapshot. Không thay ảnh, video hoặc giả lập kết quả AI.',
                style: TextStyle(fontSize: 12, color: Color(0xFF595959)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: onRetrySuccess,
          child: const Text('Tải lại hồ sơ'),
        ),
        const SizedBox(height: 10),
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
          child: Text(isError ? 'Thử xử lý lại' : 'Chưa đủ điều kiện retry (Không phải ERROR)'),
        ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Lần xử lý hiện hành',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                StatusBadge(status: evidence.application.status),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Chỉ đọc bằng chứng theo hồ sơ; không có API tự ý sửa job.',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8FB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCBD8E3)),
              ),
              child: Wrap(
                spacing: 32,
                runSpacing: 12,
                children: [
                  _RunField(label: 'Hồ sơ', value: evidence.application.id),
                  _RunField(label: 'Phiên bản', value: evidence.application.version.toString()),
                  _RunField(label: 'Run hiện hành', value: evidence.currentRunId ?? 'Chưa có'),
                  _RunField(label: 'Chế độ', value: evidence.mode ?? 'Chưa xác nhận'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (width >= 900)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: checklistBox),
                  const SizedBox(width: 20),
                  Expanded(flex: 2, child: actionBox),
                ],
              )
            else ...[
              checklistBox,
              const SizedBox(height: 16),
              actionBox,
            ],
          ],
        ),
      ),
    );
  }
}

class _RunField extends StatelessWidget {
  const _RunField({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF6B7280))),
        const SizedBox(height: 4),
        SelectableText(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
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
