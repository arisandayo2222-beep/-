import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/category.dart';
import '../../providers/category_providers.dart';
import '../../providers/database_provider.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/confirm_dialog.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoryListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('カテゴリ管理')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: categoriesAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => Center(child: Text('エラー: $e')),
        data: (categories) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (ctx, i) {
            final cat = categories[i];
            final color = Color(cat.colorValue);
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.withOpacity(0.15),
                  child: Icon(
                    IconData(cat.iconCodePoint, fontFamily: 'MaterialIcons'),
                    color: color,
                  ),
                ),
                title: Text(cat.name),
                subtitle: cat.isDefault ? const Text('デフォルト') : null,
                trailing: !cat.isDefault
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () =>
                                _showCategoryForm(context, ref, cat: cat),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            color: Theme.of(context).colorScheme.error,
                            onPressed: () async {
                              final ok = await showConfirmDialog(
                                context,
                                title: 'カテゴリを削除',
                                content: '${cat.name} を削除しますか？',
                              );
                              if (ok) {
                                await ref
                                    .read(categoryRepositoryProvider)
                                    .delete(cat.id);
                              }
                            },
                          ),
                        ],
                      )
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }

  void _showCategoryForm(BuildContext context, WidgetRef ref,
      {Category? cat}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _CategoryFormSheet(
        category: cat,
        onSave: (name, color, icon) async {
          final repo = ref.read(categoryRepositoryProvider);
          if (cat != null) {
            await repo.save(cat.copyWith(
              name: name,
              colorValue: color.value,
              iconCodePoint: icon.codePoint,
            ));
          } else {
            await repo.save(repo.createNew(
              name: name,
              colorValue: color.value,
              iconCodePoint: icon.codePoint,
            ));
          }
          if (ctx.mounted) Navigator.pop(ctx);
        },
      ),
    );
  }
}

class _CategoryFormSheet extends StatefulWidget {
  final Category? category;
  final Future<void> Function(String name, Color color, IconData icon) onSave;

  const _CategoryFormSheet({this.category, required this.onSave});

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final _nameController = TextEditingController();
  Color _selectedColor = const Color(0xFF38BDF8);
  IconData _selectedIcon = Icons.category;
  bool _isSaving = false;

  static const _iconOptions = [
    Icons.restaurant, Icons.train, Icons.home, Icons.local_hospital,
    Icons.school, Icons.sports_esports, Icons.checkroom, Icons.bolt,
    Icons.smartphone, Icons.more_horiz, Icons.shopping_bag, Icons.fitness_center,
    Icons.local_cafe, Icons.directions_car, Icons.flight, Icons.pets,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameController.text = widget.category!.name;
      _selectedColor = Color(widget.category!.colorValue);
      _selectedIcon = IconData(
        widget.category!.iconCodePoint,
        fontFamily: 'MaterialIcons',
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.category != null ? 'カテゴリを編集' : 'カテゴリを追加',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'カテゴリ名'),
            autofocus: true,
          ),
          const SizedBox(height: 16),
          Text('カラー', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('カラーを選択'),
                content: BlockPicker(
                  pickerColor: _selectedColor,
                  onColorChanged: (c) => setState(() => _selectedColor = c),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('OK'),
                  ),
                ],
              ),
            ),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _selectedColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('アイコン', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _iconOptions.map((icon) {
              final isSelected = _selectedIcon == icon;
              return GestureDetector(
                onTap: () => setState(() => _selectedIcon = icon),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _selectedColor
                        : _selectedColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? Colors.white : _selectedColor,
                    size: 24,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : () async {
                      final name = _nameController.text.trim();
                      if (name.isEmpty) return;
                      setState(() => _isSaving = true);
                      await widget.onSave(name, _selectedColor, _selectedIcon);
                      setState(() => _isSaving = false);
                    },
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.category != null ? '更新する' : '追加する'),
            ),
          ),
        ],
      ),
    );
  }
}
