import 'package:flutter/material.dart';

class ConflictDialog extends StatelessWidget {
  const ConflictDialog({
    super.key,
    required this.onReload,
  });

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.sync_problem, color: colors.error),
          const SizedBox(width: 8),
          const Text('Dữ liệu hồ sơ đã thay đổi'),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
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
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quyết định chưa được lưu',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD46B08), fontSize: 14),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Phiên bản hồ sơ đã đổi hoặc reviewer khác đã quyết định. Tải lại trước khi tiếp tục.',
                    style: TextStyle(color: Color(0xFF595959), fontSize: 13),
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
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Giữ bản ghi chú để người kiểm duyệt xem lại',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Hãy đọc thông tin mới trước khi đưa ra quyết định. Ghi chú hiện tại chỉ dùng để tham khảo.',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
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

