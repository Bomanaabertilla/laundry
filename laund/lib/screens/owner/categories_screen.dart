import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final categories = store.currentProvider!.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showForm(context, store),
          ),
        ],
      ),
      body: categories.isEmpty
          ? EmptyState(
              icon: Icons.category_outlined,
              message: 'No categories yet.\nAdd one to get started.',
              actionLabel: 'Add Category',
              onAction: () => _showForm(context, store),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final c = categories[i];
                return Card(
                  child: ListTile(
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c.isActive
                            ? AppTheme.primary.withOpacity(0.1)
                            : AppTheme.border,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.label_outline,
                          color: c.isActive
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                          size: 18),
                    ),
                    title: Text(c.name,
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: c.isActive
                                ? AppTheme.textPrimary
                                : AppTheme.textSecondary)),
                    subtitle: Text(c.isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                            fontSize: 12,
                            color: c.isActive
                                ? AppTheme.success
                                : AppTheme.textSecondary)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () => _showForm(context, store, cat: c),
                        ),
                        IconButton(
                          icon: Icon(
                              c.isActive
                                  ? Icons.toggle_on_outlined
                                  : Icons.toggle_off_outlined,
                              size: 20,
                              color: c.isActive
                                  ? AppTheme.success
                                  : AppTheme.textSecondary),
                          onPressed: () => store.toggleCategory(c.id),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              size: 18, color: AppTheme.danger),
                          onPressed: () => _delete(context, store, c),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showForm(BuildContext context, AppStore store, {Category? cat}) {
    final ctrl = TextEditingController(text: cat?.name ?? '');
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(cat == null ? 'Add Category' : 'Edit Category',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              TextFormField(
                controller: ctrl,
                decoration: const InputDecoration(
                    labelText: 'Category Name',
                    hintText: 'e.g. Bedsheets, Jeans, White Shirts'),
                textCapitalization: TextCapitalization.words,
                autofocus: true,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  try {
                    if (cat == null) {
                      store.addCategory(ctrl.text.trim());
                    } else {
                      store.updateCategory(cat.id, ctrl.text.trim());
                    }
                    Navigator.pop(ctx);
                  } catch (e) {
                    showSnack(context, e.toString(), error: true);
                  }
                },
                child: Text(cat == null ? 'Add' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _delete(
      BuildContext context, AppStore store, Category cat) async {
    final ok = await confirmDialog(context,
        title: 'Delete Category',
        message: 'Delete "${cat.name}"? This cannot be undone.');
    if (!ok) return;
    try {
      store.deleteCategory(cat.id);
    } catch (e) {
      if (context.mounted) showSnack(context, e.toString(), error: true);
    }
  }
}
