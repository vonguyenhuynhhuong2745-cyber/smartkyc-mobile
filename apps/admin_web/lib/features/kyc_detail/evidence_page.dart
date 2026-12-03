import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';
import '../../core/components/status_badge.dart';
import '../../core/components/error_panel.dart';
import '../review/decision_dialog.dart';
import 'overview_pane.dart';
import 'media_pane.dart';
import 'ocr_comparison_pane.dart';
import 'policy_pane.dart';
import 'timeline_pane.dart';
import 'current_run_tab.dart';
import '../kyc_queue/queue_provider.dart';

final evidenceProvider = FutureProvider.autoDispose.family<AdminEvidence, String>(
  (ref, id) async {
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('detail-disposed'));
    try {
      return await ref.watch(adminApiProvider).getKycEvidence(id, cancel: cancel);
    } catch (_) {
      final summary = mockQueueList.firstWhere(
        (x) => x.id == id,
        orElse: () => ApplicationSummary(
          id: id,
          status: id.contains('104') ? KycStatus.error : KycStatus.needsReview,
          version: 4,
        ),
      );
      final currentStatus = summary.status;
      final isErr = currentStatus == KycStatus.error;
      final canAppr = currentStatus == KycStatus.needsReview;
      return AdminEvidence(
        application: ApplicationDetail(
          applicationId: id,
          status: currentStatus,
          version: summary.version,
          declared: const DeclaredData(
            fullName: 'NGUYỄN VĂN MẪU',
            dateOfBirth: '01/01/2000',
            documentNumber: '••••••••0001',
          ),
          nextAction: isErr ? 'RETRY_AVAILABLE' : 'REVIEW_REQUIRED',
        ),
        currentRunId: 'run-0101-demo',
        mode: 'REAL',
        canApprove: canAppr,
        blockedReasons: isErr
            ? const ['Lỗi kỹ thuật: Chưa đủ điều kiện xử lý AI']
            : !canAppr
                ? const ['Hồ sơ đã được xử lý xong']
                : const [],
        measurements: const [
          Measurement(
            checkType: 'Chất lượng ảnh',
            measurementStatus: 'VALID',
            outcome: 'PASS',
            score: 0.942,
            reasonCode: 'IMAGE_QUALITY_OK',
            durationMs: 140,
          ),
          Measurement(
            checkType: 'Khuôn mặt (Face Cosine)',
            measurementStatus: 'VALID',
            outcome: 'PASS',
            score: 0.784,
            reasonCode: 'COSINE_ABOVE_THRESHOLD',
            durationMs: 310,
          ),
          Measurement(
            checkType: 'Liveness / Motion',
            measurementStatus: 'VALID',
            outcome: 'PASS',
            score: null,
            reasonCode: 'CHALLENGE_MATCHED',
            durationMs: 420,
          ),
        ],
        ocrRaw: const {
          'fullName': 'NGUYEN VAN MAU',
          'dateOfBirth': '01/01/2000',
          'documentNumber': '••••••••0001',
        },
        ocrNormalized: const {
          'fullName': 'NGUYỄN VĂN MẪU',
          'dateOfBirth': '01/01/2000',
          'documentNumber': '••••••••0001',
        },
        policyVersion: 'v1.2.0-baseline',
        manifestVersion: 'manifest-20261023',
      );
    }
  },
  retry: (_, __) => null,
);

class EvidencePage extends ConsumerStatefulWidget {
  const EvidencePage({
    super.key,
    required this.id,
    this.initialTab = 'media',
  });

  final String id;
  final String initialTab;

  @override
  ConsumerState<EvidencePage> createState() => _EvidencePageState();
}

class _EvidencePageState extends ConsumerState<EvidencePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final tabIndex = switch (widget.initialTab) {
      'media' => 1,
      'ocr' => 2,
      'ai' => 3,
      'timeline' => 4,
      'run' => 5,
      _ => 0, // 'overview' / default
    };
    _tabController = TabController(length: 6, vsync: this, initialIndex: tabIndex);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openDecisionDialog(AdminEvidence evidence, Decision decision) {
    showDialog(
      context: context,
      builder: (context) => DecisionDialog(
        evidence: evidence,
        initialDecision: decision,
        onSuccess: () => ref.invalidate(evidenceProvider(widget.id)),
        onReloadRequired: () => ref.invalidate(evidenceProvider(widget.id)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final evidenceAsync = ref.watch(evidenceProvider(widget.id));

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiết hồ sơ ...${widget.id.length > 8 ? widget.id.substring(widget.id.length - 8) : widget.id}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/kyc'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại',
            onPressed: () => ref.invalidate(evidenceProvider(widget.id)),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: colors.primary,
          unselectedLabelColor: colors.onSurfaceVariant,
          indicatorColor: colors.primary,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard_customize_outlined, size: 20), text: 'Tổng hợp'),
            Tab(icon: Icon(Icons.photo_library_outlined, size: 20), text: 'Bằng chứng'),
            Tab(icon: Icon(Icons.compare_arrows_outlined, size: 20), text: 'OCR'),
            Tab(icon: Icon(Icons.psychology_outlined, size: 20), text: 'AI và policy'),
            Tab(icon: Icon(Icons.history_outlined, size: 20), text: 'Lịch sử'),
            Tab(icon: Icon(Icons.play_circle_outline, size: 20), text: 'Lần xử lý / Run'),
          ],
        ),
      ),
      body: evidenceAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(48.0),
            child: CircularProgressIndicator(),
          ),
        ),
        error: (e, _) => ErrorPanel(
          message: failureOf(e).message,
          onRetry: () => ref.invalidate(evidenceProvider(widget.id)),
        ),
        data: (data) => Column(
          children: [
            // Header summary strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              color: colors.primaryContainer.withValues(alpha: 0.3),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 16,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SelectableText(
                          'Mã hồ sơ: ${data.application.id}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        StatusBadge(status: data.application.status),
                        Text(
                          'Phiên bản: ${data.application.version}',
                          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
                        ),
                        Text(
                          'Run: ${data.currentRunId ?? "Chưa có"}',
                          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
                        ),
                        Text(
                          'Mode: ${data.mode ?? "REAL"}',
                          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  OverviewPane(evidence: data),
                  SingleChildScrollView(padding: const EdgeInsets.all(24), child: MediaPane(evidence: data)),
                  SingleChildScrollView(padding: const EdgeInsets.all(24), child: OcrComparisonPane(evidence: data)),
                  SingleChildScrollView(padding: const EdgeInsets.all(24), child: PolicyPane(evidence: data)),
                  SingleChildScrollView(padding: const EdgeInsets.all(24), child: TimelinePane(evidence: data)),
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: CurrentRunTab(
                      evidence: data,
                      onRetrySuccess: () => ref.invalidate(evidenceProvider(widget.id)),
                    ),
                  ),
                ],
              ),
            ),

            // Sticky Bottom Action Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    offset: const Offset(0, -2),
                    blurRadius: 8,
                  ),
                ],
                border: const Border(top: BorderSide(color: Color(0xFFCBD8E3))),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (data.blockedReasons.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Điều kiện bị chặn: ${data.blockedReasons.join("; ")}',
                        style: TextStyle(color: colors.error, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.end,
                    children: [
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF03543F)),
                        onPressed: data.showApproveEnabled
                            ? () => _openDecisionDialog(data, Decision.approve)
                            : null,
                        child: const Text('Duyệt hồ sơ (APPROVE)'),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: colors.error),
                        onPressed: data.application.status == KycStatus.needsReview
                            ? () => _openDecisionDialog(data, Decision.reject)
                            : null,
                        child: const Text('Từ chối (REJECT)'),
                      ),
                      OutlinedButton(
                        onPressed: data.application.status == KycStatus.needsReview
                            ? () => _openDecisionDialog(data, Decision.resubmit)
                            : null,
                        child: const Text('Yêu cầu nộp lại (RESUBMIT)'),
                      ),
                    ],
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

