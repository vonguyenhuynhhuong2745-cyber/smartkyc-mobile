import 'package:flutter/material.dart';
import 'package:api_client/api_client.dart';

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
              height: 140,
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8FB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFCBD8E3)),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.badge_outlined, size: 40, color: Color(0xFF2F5E7E)),
                  SizedBox(height: 8),
                  Text(
                    'Ảnh trước / ảnh sau',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '[Media qua API có quyền]',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 140,
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8FB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFCBD8E3)),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.videocam_outlined, size: 40, color: Color(0xFF2F5E7E)),
                  SizedBox(height: 8),
                  Text(
                    'Video cùng challenge',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Không URL công khai',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 12),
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
              title: 'Khai báo: [${declared?.fullName ?? 'giá trị mẫu'}]',
              subtitle: 'Không ghi đè dữ liệu nguồn',
            ),
            const SizedBox(height: 12),
            _buildOcrItem(
              title: 'OCR gốc: [${ocrRaw['fullName'] ?? 'chưa đo'}]',
              subtitle: 'Không ghi đè dữ liệu nguồn',
            ),
            const SizedBox(height: 12),
            _buildOcrItem(
              title: 'Normalized: [${ocrNorm['fullName'] ?? 'chưa đo'}]',
              subtitle: 'Không ghi đè dữ liệu nguồn',
            ),
            const SizedBox(height: 12),
            _buildOcrItem(
              title: 'Reviewer xác nhận: [chưa có]',
              subtitle: 'Không ghi đè dữ liệu nguồn',
            ),
          ],
        ),
      ),
    );

    // Panel 3: AI / policy
    final faceMeasure = evidence.measurements.firstWhere(
      (m) => m.checkType.contains('Face') || m.checkType.contains('Khuôn mặt'),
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
      (m) => m.checkType.contains('Liveness') || m.checkType.contains('Motion'),
      orElse: () => const Measurement(
        checkType: '',
        measurementStatus: '',
        outcome: '',
        score: null,
        reasonCode: '',
        durationMs: 0,
      ),
    );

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
            _buildPolicyRow('Mode: ${evidence.mode ?? 'REAL / MOCK theo run'}'),
            const SizedBox(height: 10),
            _buildPolicyRow('Cosine: ${scoreLabel(faceMeasure.score)} (chưa có phép đo)'),
            const SizedBox(height: 10),
            _buildPolicyRow('Motion: ${motionMeasure.outcome.isNotEmpty ? motionMeasure.outcome : "— (chưa có phép đo)"}'),
            const SizedBox(height: 10),
            _buildPolicyRow('Model / policy version: ${evidence.policyVersion ?? "v1.2.0-baseline"}'),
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
          // Banner tiêu đề A07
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
                  const Text(
                    'A07_detail · Dữ liệu mẫu · Không phải màn hình runtime',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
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
          const SizedBox(height: 20),

          // 3 Panels (Responsive Layout: Row on desktop >= 1000px, Column on narrower)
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

          // Banner Quyết định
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

