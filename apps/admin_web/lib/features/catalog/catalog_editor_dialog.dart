import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:api_client/api_client.dart';
import '../../app/session_provider.dart';
import '../../core/components/primary_action.dart';

class CatalogEditorDialog extends ConsumerStatefulWidget {
  const CatalogEditorDialog({
    super.key,
    this.item,
    required this.onSuccess,
  });

  final CatalogItem? item;
  final VoidCallback onSuccess;

  @override
  ConsumerState<CatalogEditorDialog> createState() => _CatalogEditorDialogState();
}

class _CatalogEditorDialogState extends ConsumerState<CatalogEditorDialog> {
  final _codeController = TextEditingController();
  final _localeController = TextEditingController(text: 'vi-VN');
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _sortOrderController = TextEditingController(text: '0');
  String? _engineStateCode;
  bool _isActive = true;
  bool _isSaving = false;
  bool _reloadRequired = false;
  String? _error;

  static const _supportedEngineStates = [
    'DRAFT',
    'QUEUED',
    'PROCESSING',
    'NEEDS_REVIEW',
    'NEEDS_RESUBMISSION',
    'APPROVED',
    'REJECTED',
    'ERROR',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _codeController.text = widget.item!.code;
      _localeController.text = widget.item!.locale;
      _nameController.text = widget.item!.displayName;
      _descController.text = widget.item!.description ?? '';
      _sortOrderController.text = widget.item!.sortOrder.toString();
      _engineStateCode = _supportedEngineStates.contains(widget.item!.engineStateCode)
          ? widget.item!.engineStateCode
          : null;
      _isActive = widget.item!.isActive;
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _localeController.dispose();
    _nameController.dispose();
    _descController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving || _reloadRequired) return;

    final code = _codeController.text.trim();
    final locale = _localeController.text.trim();
    final name = _nameController.text.trim();
    final sort = int.tryParse(_sortOrderController.text.trim());

    if (code.isEmpty || name.isEmpty || locale.isEmpty) {
      setState(() => _error = 'Mã, locale và nhãn hiển thị là bắt buộc.');
      return;
    }
    if (sort == null || sort < 0) {
      setState(() => _error = 'Thứ tự sắp xếp phải là số nguyên >= 0.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final api = ref.read(adminApiProvider);
      final write = CatalogWrite(
        code: code,
        engineStateCode: _engineStateCode,
        locale: locale,
        displayName: name,
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        sortOrder: sort,
        isActive: _isActive,
        expectedVersion: widget.item?.version,
      );

      if (widget.item == null) {
        await api.createStatusCatalog(write);
      } else {
        await api.patchStatusCatalog(widget.item!.id, write);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onSuccess();
    } on DioException catch (e) {
      if (!mounted) return;
      if (e.response?.statusCode == 409 || mayHaveCommitted(e)) {
        setState(() {
          _reloadRequired = true;
          _error = 'Phiên bản danh mục đã thay đổi hoặc mã đã tồn tại. Hãy tải lại danh sách.';
        });
      } else {
        setState(() => _error = failureOf(e).message);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = failureOf(e).message);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.item == null;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(isNew ? 'Thêm nhãn trạng thái mới' : 'Chỉnh sửa nhãn trạng thái'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Mã nhãn (Code)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              TextField(
                controller: _codeController,
                readOnly: !isNew,
                decoration: InputDecoration(
                  hintText: 'VD: NEEDS_REVIEW',
                  filled: !isNew,
                ),
              ),
              const SizedBox(height: 16),
              const Text('Engine state hỗ trợ (Tùy chọn)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String?>(
                initialValue: _engineStateCode,
                isExpanded: true,
                items: [
                  const DropdownMenuItem(value: null, child: Text('Không ánh xạ (Hiển thị thuần)')),
                  for (final s in _supportedEngineStates)
                    DropdownMenuItem(value: s, child: Text(s)),
                ],
                onChanged: _reloadRequired ? null : (val) => setState(() => _engineStateCode = val),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tên hiển thị', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameController,
                          enabled: !_reloadRequired,
                          decoration: const InputDecoration(hintText: 'VD: Chờ xét duyệt'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Locale', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _localeController,
                          enabled: !_reloadRequired,
                          decoration: const InputDecoration(hintText: 'vi-VN'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Mô tả', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 8),
              TextField(
                controller: _descController,
                enabled: !_reloadRequired,
                maxLines: 2,
                decoration: const InputDecoration(hintText: 'Mô tả ý nghĩa nhãn trạng thái...'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Thứ tự sắp xếp', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _sortOrderController,
                          enabled: !_reloadRequired,
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Kích hoạt', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 4),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(_isActive ? 'Hoạt động' : 'Tạm ẩn', style: const TextStyle(fontSize: 13)),
                          value: _isActive,
                          onChanged: _reloadRequired ? null : (v) => setState(() => _isActive = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Color(0xFFA52B32), fontSize: 13)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        if (_reloadRequired)
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onSuccess();
            },
            child: const Text('Tải lại danh sách'),
          )
        else
          PrimaryActionButton(
            label: 'Lưu nhãn',
            isLoading: _isSaving,
            onPressed: _handleSave,
          ),
      ],
    );
  }
}
