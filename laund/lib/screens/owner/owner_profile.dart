import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/app_store.dart';
import '../../widgets/common.dart';

class OwnerProfileScreen extends StatefulWidget {
  const OwnerProfileScreen({super.key});

  @override
  State<OwnerProfileScreen> createState() => _OwnerProfileScreenState();
}

class _OwnerProfileScreenState extends State<OwnerProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _descCtrl;

  @override
  void initState() {
    super.initState();
    final p = context.read<AppStore>().currentProvider!;
    _nameCtrl = TextEditingController(text: p.name);
    _phoneCtrl = TextEditingController(text: p.phone);
    _addressCtrl = TextEditingController(text: p.address);
    _descCtrl = TextEditingController(text: p.description ?? '');
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl, _phoneCtrl, _addressCtrl, _descCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AppStore>().updateProviderProfile(
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          description: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
        );
    showSnack(context, 'Profile updated.');
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Business Profile')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _field(_nameCtrl, 'Business Name',
                  required: true, cap: TextCapitalization.words),
              const SizedBox(height: 12),
              _field(_phoneCtrl, 'Phone Number',
                  required: true, type: TextInputType.phone),
              const SizedBox(height: 12),
              _field(_addressCtrl, 'Address',
                  required: true, cap: TextCapitalization.sentences),
              const SizedBox(height: 12),
              _field(_descCtrl, 'Description (optional)',
                  cap: TextCapitalization.sentences, maxLines: 3),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      );

  Widget _field(
    TextEditingController ctrl,
    String label, {
    bool required = false,
    TextInputType type = TextInputType.text,
    TextCapitalization cap = TextCapitalization.none,
    int maxLines = 1,
  }) =>
      TextFormField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label),
        keyboardType: type,
        textCapitalization: cap,
        maxLines: maxLines,
        validator: required
            ? (v) => v == null || v.trim().isEmpty ? '$label is required' : null
            : null,
      );
}
