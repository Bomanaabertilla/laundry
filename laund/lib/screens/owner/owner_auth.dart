import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/app_store.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

class OwnerLoginScreen extends StatefulWidget {
  const OwnerLoginScreen({super.key});

  @override
  State<OwnerLoginScreen> createState() => _OwnerLoginScreenState();
}

class _OwnerLoginScreenState extends State<OwnerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedId;
  final _pinCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    final ok =
        context.read<AppStore>().loginOwner(_selectedId!, _pinCtrl.text);
    if (ok) {
      context.go('/owner/dashboard');
    } else {
      showSnack(context, 'Incorrect PIN. Try again.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final providers = context.watch<AppStore>().providers;

    return Scaffold(
      appBar: AppBar(title: const Text('Owner Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              const Text('Welcome back',
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Sign in to manage your laundry business.',
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 14)),
              const SizedBox(height: 32),
              if (providers.isEmpty)
                const Text(
                    'No providers registered yet.',
                    style: TextStyle(color: AppTheme.textSecondary))
              else
                DropdownButtonFormField<String>(
                  value: _selectedId,
                  decoration: const InputDecoration(labelText: 'Select Business'),
                  items: providers
                      .map((p) => DropdownMenuItem(
                          value: p.id, child: Text(p.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedId = v),
                  validator: (v) => v == null ? 'Select a business' : null,
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pinCtrl,
                decoration: InputDecoration(
                  labelText: 'PIN',
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                        size: 20),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                obscureText: _obscure,
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || v.isEmpty ? 'PIN is required' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                  onPressed: providers.isEmpty ? null : _login,
                  child: const Text('Sign In')),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? ",
                      style: TextStyle(color: AppTheme.textSecondary)),
                  TextButton(
                    onPressed: () => context.push('/owner/register'),
                    child: const Text('Register'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Registration ──────────────────────────────────────────────────────────────

class OwnerRegisterScreen extends StatefulWidget {
  const OwnerRegisterScreen({super.key});

  @override
  State<OwnerRegisterScreen> createState() => _OwnerRegisterScreenState();
}

class _OwnerRegisterScreenState extends State<OwnerRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _confirmPinCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _phoneCtrl, _addressCtrl, _descCtrl, _pinCtrl, _confirmPinCtrl
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AppStore>().registerProvider(
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          description: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          pin: _pinCtrl.text,
        );
    context.go('/owner/dashboard');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Register Business')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text('Create your business profile',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Customers will see this information.',
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 14)),
              const SizedBox(height: 28),
              _field(_nameCtrl, 'Business Name',
                  required: true,
                  cap: TextCapitalization.words),
              const SizedBox(height: 12),
              _field(_phoneCtrl, 'Phone Number',
                  required: true,
                  type: TextInputType.phone),
              const SizedBox(height: 12),
              _field(_addressCtrl, 'Address',
                  required: true,
                  cap: TextCapitalization.sentences),
              const SizedBox(height: 12),
              _field(_descCtrl, 'Description (optional)',
                  cap: TextCapitalization.sentences, maxLines: 3),
              const SizedBox(height: 20),
              const Divider(),
              const SectionHeader(title: 'SET YOUR PIN'),
              TextFormField(
                controller: _pinCtrl,
                decoration: InputDecoration(
                  labelText: 'PIN',
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                        size: 20),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                obscureText: _obscure,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'PIN is required';
                  if (v.length < 4) return 'PIN must be at least 4 digits';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmPinCtrl,
                decoration: const InputDecoration(labelText: 'Confirm PIN'),
                obscureText: _obscure,
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v != _pinCtrl.text ? 'PINs do not match' : null,
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                  onPressed: _register,
                  child: const Text('Create Account')),
              const SizedBox(height: 24),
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
