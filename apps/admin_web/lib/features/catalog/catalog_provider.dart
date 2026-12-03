import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';

typedef CatalogQuery = ({int page, int pageSize});

final statusCatalogsProvider =
    FutureProvider.autoDispose.family<PagedResult<CatalogItem>, CatalogQuery>(
  (ref, q) async {
    ref.watch(webSessionProvider.select((s) => s.sessionGeneration));
    final cancel = CancelToken();
    ref.onDispose(() => cancel.cancel('catalog-disposed'));

    final api = ref.watch(adminApiProvider);
    return api.getStatusCatalogs(
      page: q.page,
      pageSize: q.pageSize,
      cancel: cancel,
    );
  },
  retry: (_, __) => null,
);
