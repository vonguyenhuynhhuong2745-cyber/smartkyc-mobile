import 'problem_details.dart';

class PagedResult<T> {
  const PagedResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;

  bool get hasNext => (page * pageSize) < total;
  bool get hasPrevious => page > 1;
  int get totalPages => (total / pageSize).ceil();

  factory PagedResult.fromJson(
    JsonMap json,
    T Function(JsonMap item) fromItem,
  ) {
    final list = json['items'] as List? ?? [];
    return PagedResult(
      items: list.map((e) => fromItem(jsonObject(e))).toList(),
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 10,
      total: json['total'] as int? ?? 0,
    );
  }
}

