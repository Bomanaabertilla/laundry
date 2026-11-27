import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final p = store.currentProvider!;
    final services = p.services;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Services & Pricing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showForm(context, store),
          ),
        ],
      ),
      body: services.isEmpty
          ? EmptyState(
              icon: Icons.local_laundry_service_outlined,
              message: 'No services yet.\nAdd your first service.',
              actionLabel: 'Add Service',
              onAction: () => _showForm(context, store),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: services.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final s = services[i];
                final cat = p.categories
                    .where((c) => c.id == s.categoryId)
                    .firstOrNull;
                return Card(
                  child: ListTile(
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: s.isActive
                            ? AppTheme.primary.withOpacity(0.1)
                            : AppTheme.border,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.local_laundry_service_outlined,
                          color: s.isActive
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                          size: 18),
                    ),
                    title: Text(s.name,
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: s.isActive
                                ? AppTheme.textPrimary
                                : AppTheme.textSecondary)),
                    subtitle: Text(
                        cat != null ? cat.name : 'No category',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(formatAmount(s.price),
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary)),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () =>
                              _showForm(context, store, service: s),
                        ),
                        IconButton(
                          icon: Icon(
                              s.isActive
                                  ? Icons.toggle_on_outlined
                                  : Icons.toggle_off_outlined,
                              size: 20,
                              color: s.isActive
                                  ? AppTheme.success
                                  : AppTheme.textSecondary),
                          onPressed: () => store.toggleService(s.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showForm(BuildContext context, AppStore store,
      {LaundryService? service}) {
    final nameCtrl = TextEditingController(text: service?.name ?? '');
    final priceCtrl = TextEditingController(
        text: service != null ? service.price.toStringAsFixed(2) : '');
    String? selectedCategoryId = service?.categoryId;
    final formKey = GlobalKey<FormState>();
    final categories = store.currentProvider!.categories
        .where((c) => c.isActive)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(service == null ? 'Add Service' : 'Edit Service',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Service Name'),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Name is required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: priceCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Price', prefixText: '₵ '),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Price is required';
                    final n = double.tryParse(v);
                    if (n == null || n <= 0) return 'Enter a valid price';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                if (categories.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: selectedCategoryId,
                    decoration:
                        const InputDecoration(labelText: 'Category (optional)'),
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text('None')),
                      ...categories.map((c) =>
                          DropdownMenuItem(value: c.id, child: Text(c.name))),
                    ],
                    onChanged: (v) =>
                        setModalState(() => selectedCategoryId = v),
                  ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    final price = double.parse(priceCtrl.text);
                    if (service == null) {
                      store.addService(
                          name: nameCtrl.text.trim(),
                          price: price,
                          categoryId: selectedCategoryId);
                    } else {
                      store.updateService(service.id, nameCtrl.text.trim(),
                          price, selectedCategoryId);
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(service == null ? 'Add' : 'Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
