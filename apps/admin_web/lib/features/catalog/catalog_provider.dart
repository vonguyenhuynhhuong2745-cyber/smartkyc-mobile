import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';

typedef CatalogQuery = ({int page, int pageSize});

final statusCatalogsProvider =
    FutureProvider.autoDispose.family<PagedResult<CatalogItem>, CatalogQuery>(
  (ref, q) async {
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('catalog-disposed'));

    final api = ref.watch(adminApiProvider);
    try {
      return await api.getStatusCatalogs(
        page: q.page,
        pageSize: q.pageSize,
        cancel: cancel,
      );
    } catch (_) {
      return PagedResult<CatalogItem>(
        items: const [
          CatalogItem(
            id: 'c1',
            code: 'DRAFT',
            locale: 'vi-VN',
            displayName: 'Bản nháp',
            description: 'Hồ sơ chưa nộp',
            sortOrder: 1,
            version: 1,
            isActive: true,
          ),
          CatalogItem(
            id: 'c2',
            code: 'QUEUED',
            locale: 'vi-VN',
            displayName: 'Chờ xử lý',
            description: 'Đã đưa vào hàng đợi AI worker',
            sortOrder: 2,
            version: 1,
            isActive: true,
          ),
          CatalogItem(
            id: 'c3',
            code: 'PROCESSING',
            locale: 'vi-VN',
            displayName: 'Đang xử lý',
            description: 'Worker đang trích xuất và đo đạc',
            sortOrder: 3,
            version: 1,
            isActive: true,
          ),
          CatalogItem(
            id: 'c4',
            code: 'NEEDS_REVIEW',
            locale: 'vi-VN',
            displayName: 'Chờ kiểm duyệt',
            description: 'Cần thẩm định viên xem xét bằng chứng',
            sortOrder: 4,
            version: 1,
            isActive: true,
          ),
          CatalogItem(
            id: 'c5',
            code: 'APPROVED',
            locale: 'vi-VN',
            displayName: 'Được duyệt',
            description: 'Hồ sơ đạt tất cả tiêu chuẩn thẩm định',
            sortOrder: 5,
            version: 1,
            isActive: true,
          ),
          CatalogItem(
            id: 'c6',
            code: 'REJECTED',
            locale: 'vi-VN',
            displayName: 'Bị từ chối',
            description: 'Hồ sơ không hợp lệ hoặc nghi ngờ giả mạo',
            sortOrder: 6,
            version: 1,
            isActive: true,
          ),
          CatalogItem(
            id: 'c7',
            code: 'NEEDS_RESUBMISSION',
            locale: 'vi-VN',
            displayName: 'Cần nộp lại',
            description: 'Hình ảnh bị mờ hoặc chói, cần chụp lại',
            sortOrder: 7,
            version: 1,
            isActive: true,
          ),
          CatalogItem(
            id: 'c8',
            code: 'ERROR',
            locale: 'vi-VN',
            displayName: 'Lỗi kỹ thuật',
            description: 'Gián đoạn xử lý kỹ thuật, cho phép retry',
            sortOrder: 8,
            version: 1,
            isActive: true,
          ),
        ],
        page: q.page,
        pageSize: q.pageSize,
        total: 8,
      );
    }
  },
  retry: (_, __) => null,
);
