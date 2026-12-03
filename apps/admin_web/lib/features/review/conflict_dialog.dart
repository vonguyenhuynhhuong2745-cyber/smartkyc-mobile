import 'package:flutter/material.dart';

class ConflictDialog extends StatelessWidget {
  const ConflictDialog({
    super.key,
    required this.onReload,
    this.detailMessage,
    this.draftNote,
  });

  final VoidCallback onReload;
  final String? detailMessage;
  final String? draftNote;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.sync_problem, color: colors.error),
          const SizedBox(width: 8),
          const Expanded(child: Text('Dữ liệu hồ sơ đã thay đổi')),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4DF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFD591)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Quyết định chưa được xác nhận lưu',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD46B08), fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detailMessage ??
                          'Phiên bản hồ sơ đã đổi, reviewer khác đã quyết định hoặc kết nối bị gián đoạn khi ghi nhận. Tải lại trước khi tiếp tục.',
                      style: const TextStyle(color: Color(0xFF595959), fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Giữ bản ghi chú tạm để người kiểm duyệt xem lại',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Hãy đọc thông tin mới trước khi đưa ra quyết định. Ghi chú hiện tại chỉ dùng để tham khảo (không tự lưu vào trình duyệt).',
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                    ),
                    if (draftNote != null && draftNote!.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD8E3)),
                        ),
                        child: SelectableText(
                          draftNote!.trim(),
                          style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            onReload();
          },
          child: const Text('Tải dữ liệu mới'),
        ),
      ],
    );
  }
}
