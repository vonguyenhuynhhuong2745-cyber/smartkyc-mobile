import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';
import '../../core/components/status_badge.dart';

class OverviewPane extends StatelessWidget {
  const OverviewPane({
    super.key,
    required this.evidence,
  });

  final AdminEvidence evidence;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;

    final declared = evidence.application.declared;
    final ocrNorm = evidence.ocrNormalized ?? const {};
    final ocrRaw = evidence.ocrRaw ?? const {};
    final reviewed = evidence.reviewedFields ?? const {};

    // Panel 1: Bằng chứng riêng tư
    final mediaCard = Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFCBD8E3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bằng chứng riêng tư',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8FB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFCBD8E3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.badge_outlined, size: 36, color: Color(0xFF2F5E7E)),
                  const SizedBox(height: 8),
                  const Text(
                    'Ảnh trước / ảnh sau',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Trước: ${evidence.frontMediaId ?? "Chưa có"} · Sau: ${evidence.backMediaId ?? "Chưa có"}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '[Media qua API có quyền]',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8FB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFCBD8E3)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.videocam_outlined, size: 36, color: Color(0xFF2F5E7E)),
                  const SizedBox(height: 8),
                  const Text(
                    'Video cùng challenge',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Video: ${evidence.videoMediaId ?? "Chưa có"} · Không URL công khai',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // Panel 2: Khai báo / OCR
    final ocrCard = Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFCBD8E3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Khai báo / OCR',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            _buildOcrItem(
              title: 'Khai báo: ${declared?.fullName ?? "[chưa có]"}',
              subtitle: 'Không ghi đè dữ liệu nguồn',
            ),
            const SizedBox(height: 12),
            _buildOcrItem(
              title: 'OCR gốc: ${ocrRaw['fullName'] ?? "[chưa đo]"}',
              subtitle: 'Không ghi đè dữ liệu nguồn',
            ),
            const SizedBox(height: 12),
            _buildOcrItem(
              title: 'Normalized: ${ocrNorm['fullName'] ?? "[chưa đo]"}',
              subtitle: 'Không ghi đè dữ liệu nguồn',
            ),
            const SizedBox(height: 12),
            _buildOcrItem(
              title: 'Reviewer xác nhận: ${reviewed['fullName'] ?? "[chưa có]"}',
              subtitle: 'Lưu tách riêng khỏi OCR gốc',
            ),
          ],
        ),
      ),
    );

    // Panel 3: AI / policy
    final faceMeasure = evidence.measurements.firstWhere(
      (m) => m.checkType.toLowerCase().contains('face') || m.checkType.contains('Khuôn mặt'),
      orElse: () => const Measurement(
        checkType: '',
        measurementStatus: '',
        outcome: '',
        score: null,
        reasonCode: '',
        durationMs: 0,
      ),
    );

    final motionMeasure = evidence.measurements.firstWhere(
      (m) => m.checkType.toLowerCase().contains('liveness') || m.checkType.toLowerCase().contains('motion'),
      orElse: () => const Measurement(
        checkType: '',
        measurementStatus: '',
        outcome: '',
        score: null,
        reasonCode: '',
        durationMs: 0,
      ),
    );

    final faceOutcome = faceMeasure.outcome.isNotEmpty ? ' (${faceMeasure.outcome})' : ' (chưa có phép đo)';
    final policyCard = Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFCBD8E3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI / policy',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            _buildPolicyRow('Mode: ${evidence.mode ?? "Chưa xác nhận"}'),
            const SizedBox(height: 10),
            _buildPolicyRow('Cosine: ${scoreLabel(faceMeasure.score)}$faceOutcome'),
            const SizedBox(height: 10),
            _buildPolicyRow('Motion: ${motionMeasure.outcome.isNotEmpty ? motionMeasure.outcome : "— (chưa có phép đo)"}'),
            const SizedBox(height: 10),
            _buildPolicyRow('Model / policy version: ${evidence.manifestVersion ?? "Chưa có"} / ${evidence.policyVersion ?? "Chưa có"}'),
            const SizedBox(height: 10),
            _buildPolicyRow('Hard gates: đọc từ server (${evidence.canApprove ? "Đạt điều kiện" : "Chưa đạt"})'),
            const SizedBox(height: 10),
            _buildPolicyRow('Auto-approve: OFF', isWarning: true),
          ],
        ),
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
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
                    'Chi tiết hồ sơ và bằng chứng',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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
          const SizedBox(height: 20),

          if (width >= 1000)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: mediaCard),
                const SizedBox(width: 16),
                Expanded(child: ocrCard),
                const SizedBox(width: 16),
                Expanded(child: policyCard),
              ],
            )
          else ...[
            mediaCard,
            const SizedBox(height: 16),
            ocrCard,
            const SizedBox(height: 16),
            policyCard,
          ],

          const SizedBox(height: 24),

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
                  'Quyết định chỉ khi đúng quyền, version, run và privacy',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F2937), fontSize: 14),
                ),
                SizedBox(height: 4),
                Text(
                  'Duyệt / Từ chối / Yêu cầu nộp lại · Reason bắt buộc · 409 phải đọc lại hồ sơ',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOcrItem({required String title, required String subtitle}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildPolicyRow(String text, {bool isWarning = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isWarning ? const Color(0xFFFFF4DF) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isWarning ? const Color(0xFFFFD591) : const Color(0xFFE5E7EB)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isWarning ? FontWeight.bold : FontWeight.w500,
          color: isWarning ? const Color(0xFFD46B08) : const Color(0xFF1F2937),
        ),
      ),
    );
  }
}
