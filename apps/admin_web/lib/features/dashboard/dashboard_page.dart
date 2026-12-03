import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import 'dashboard_provider.dart';
import '../../core/components/error_panel.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  DateTime _fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _toDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;

    final query = (
      from: _fromDate.toUtc().toIso8601String(),
      to: _toDate.toUtc().toIso8601String(),
    );

    final dashboardAsync = ref.watch(dashboardProvider(query));

    Widget buildMetricCard({
      required String title,
      required String value,
      required IconData icon,
      Color? iconColor,
    }) {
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
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Icon(icon, size: 24, color: iconColor ?? colors.primary),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Số liệu từ API, không hardcode',
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant.withValues(alpha: 0.8)),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tổng quan vận hành SmartKYC'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
            onPressed: () => ref.invalidate(dashboardProvider(query)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date Filter Bar
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    const Icon(Icons.date_range, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      'Khoảng thời gian: ${_fromDate.day}/${_fromDate.month}/${_fromDate.year} - ${_toDate.day}/${_toDate.month}/${_toDate.year}',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                          initialDateRange: DateTimeRange(start: _fromDate, end: _toDate),
                        );
                        if (picked != null) {
                          setState(() {
                            _fromDate = picked.start;
                            _toDate = picked.end;
                          });
                        }
                      },
                      child: const Text('Chọn khoảng ngày'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            dashboardAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(48.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => ErrorPanel(
                message: failureOf(e).message,
                onRetry: () => ref.invalidate(dashboardProvider(query)),
              ),
              data: (data) {
                final pendingReviewCount = data.countsByStatus['NEEDS_REVIEW'] ?? 0;
                final errorCount = data.countsByStatus['ERROR'] ?? 0;
                final approvedCount = data.countsByStatus['APPROVED'] ?? 0;
                final rejectedCount = data.countsByStatus['REJECTED'] ?? 0;

                final rateStr = data.approvalRate != null
                    ? '${(data.approvalRate! * 100).toStringAsFixed(1)}%'
                    : '—';

                final cards = [
                  buildMetricCard(
                    title: 'Tài khoản',
                    value: data.totalAccounts?.toString() ?? '—',
                    icon: Icons.people_outline,
                  ),
                  buildMetricCard(
                    title: 'Hồ sơ chờ review',
                    value: pendingReviewCount.toString(),
                    icon: Icons.hourglass_empty,
                    iconColor: const Color(0xFFD46B08),
                  ),
                  buildMetricCard(
                    title: 'Lỗi kỹ thuật (ERROR)',
                    value: errorCount.toString(),
                    icon: Icons.error_outline,
                    iconColor: colors.error,
                  ),
                ];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Metric cards row
                    if (width >= 900)
                      Row(
                        children: [
                          for (final card in cards) ...[
                            Expanded(child: card),
                            if (card != cards.last) const SizedBox(width: 16),
                          ],
                        ],
                      )
                    else
                      Column(
                        children: [
                          for (final card in cards) ...[
                            card,
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    const SizedBox(height: 24),

                    // Cohort Table Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cohort hồ sơ đã submit (${_fromDate.toLocal().toString().split(" ")[0]} đến ${_toDate.toLocal().toString().split(" ")[0]})',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 32,
                              runSpacing: 16,
                              children: [
                                _CohortStat(
                                  label: 'Mẫu số cohort (Đã submit)',
                                  value: data.submittedCohortCount.toString(),
                                ),
                                if (data.draftCount != null)
                                  _CohortStat(
                                    label: 'Bản nháp (Draft theo createdAt)',
                                    value: data.draftCount.toString(),
                                  ),
                                _CohortStat(
                                  label: 'Đã duyệt (APPROVED)',
                                  value: approvedCount.toString(),
                                ),
                                _CohortStat(
                                  label: 'Bị từ chối (REJECTED)',
                                  value: rejectedCount.toString(),
                                ),
                                _CohortStat(
                                  label: 'Tỷ lệ duyệt trên cohort',
                                  value: rateStr,
                                  isHighlight: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Thời điểm tổng hợp: ${data.generatedAt}',
                              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
                            ),
                            if (data.submittedCohortCount == 0) ...[
                              const SizedBox(height: 12),
                              Text(
                                'Empty: Chưa có hồ sơ đã submit trong khoảng thời gian được chọn.',
                                style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant, fontStyle: FontStyle.italic),
                              ),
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
                                    'Quy tắc phân tích số liệu',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFD46B08),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Không đồng nhất tỷ lệ APPROVED với độ chính xác AI. Mẫu số bằng 0 hiển thị dấu gạch ngang (—), không sinh NaN hoặc 0% giả.',
                                    style: TextStyle(fontSize: 13, color: Color(0xFF595959)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CohortStat extends StatelessWidget {
  const _CohortStat({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  final String label;
  final String value;
  final bool isHighlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: isHighlight ? const Color(0xFF2F5E7E) : Colors.black87,
          ),
        ),
      ],
    );
  }
}

