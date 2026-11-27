import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/app_store.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final providers =
        store.providers.where((p) => p.isProfileComplete).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laundry Services'),
        actions: [
          TextButton(
            onPressed: () => context.push('/owner/login'),
            child: const Text('Owner Login'),
          ),
        ],
      ),
      body: providers.isEmpty
          ? const EmptyState(
              icon: Icons.local_laundry_service_outlined,
              message: 'No laundry providers available yet.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: providers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final p = providers[i];
                final publishedDays =
                    p.availability.where((d) => d.isPublished).length;
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.push('/provider/${p.id}'),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                                Icons.local_laundry_service_outlined,
                                color: AppTheme.primary),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15)),
                                const SizedBox(height: 2),
                                Text(p.address,
                                    style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 13)),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    _pill(
                                        '${p.services.where((s) => s.isActive).length} services'),
                                    const SizedBox(width: 6),
                                    _pill('$publishedDays days available'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              color: AppTheme.textSecondary),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _pill(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppTheme.border),
        ),
        child: Text(text,
            style:
                const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      );
}
