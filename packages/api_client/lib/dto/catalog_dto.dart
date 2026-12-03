import 'problem_details.dart';

class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.code,
    this.engineStateCode,
    required this.locale,
    required this.displayName,
    this.description,
    required this.sortOrder,
    required this.version,
    required this.isActive,
  });

  final String id;
  final String code;
  final String? engineStateCode;
  final String locale;
  final String displayName;
  final String? description;
  final int sortOrder;
  final int version;
  final bool isActive;

  factory CatalogItem.fromJson(JsonMap json) => CatalogItem(
    id: requiredText(json, 'id'),
    code: requiredText(json, 'code'),
    engineStateCode: json['engineStateCode'] as String?,
    locale: requiredText(json, 'locale'),
    displayName: requiredText(json, 'displayName'),
    description: json['description'] as String?,
    sortOrder: json['sortOrder'] as int? ?? 0,
    version: requiredVersion(json, 'version'),
    isActive: json['isActive'] == true,
  );

  JsonMap toJson() => {
    'id': id,
    'code': code,
    if (engineStateCode != null) 'engineStateCode': engineStateCode,
    'locale': locale,
    'displayName': displayName,
    if (description != null) 'description': description,
    'sortOrder': sortOrder,
    'version': version,
    'isActive': isActive,
  };
}

class CatalogWrite {
  const CatalogWrite({
    required this.code,
    this.engineStateCode,
    required this.locale,
    required this.displayName,
    this.description,
    required this.sortOrder,
    this.expectedVersion,
    required this.isActive,
  });

  final String code;
  final String? engineStateCode;
  final String locale;
  final String displayName;
  final String? description;
  final int sortOrder;
  final int? expectedVersion;
  final bool isActive;

  JsonMap toJson() => {
    'code': code.trim(),
    if (engineStateCode != null) 'engineStateCode': engineStateCode,
    'locale': locale.trim(),
    'displayName': displayName.trim(),
    if (description != null) 'description': description!.trim(),
    'sortOrder': sortOrder,
    if (expectedVersion != null) 'expectedVersion': expectedVersion,
    'isActive': isActive,
  };
}

