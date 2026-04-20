import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:clover_payments/clover_payments.dart';

// TODO: Replace with your RAID from https://sandbox.dev.clover.com
const String kRemoteApplicationId = 'YOUR_RAID_HERE';

void main() => runApp(const CloverPaymentsExampleApp());

class CloverPaymentsExampleApp extends StatelessWidget {
  const CloverPaymentsExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clover Payments Example',
      theme: ThemeData(colorSchemeSeed: Colors.green),
      home: const SplashPage(),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Splash — bootstrap before login
// ---------------------------------------------------------------------------

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    BootstrapInfo? info;
    try {
      info = await CloverPayments.instance.getBootstrapInfo();
    } on CloverException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bootstrap failed: ${e.message}')),
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Platform error: ${e.message}')),
      );
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LoginPage(bootstrapInfo: info),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading merchant info…'),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Login — shows CNPJ from bootstrap for transparent auth
// ---------------------------------------------------------------------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.bootstrapInfo});

  final BootstrapInfo? bootstrapInfo;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _loading = false;

  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      await CloverPayments.instance
          .initialize(remoteApplicationId: kRemoteApplicationId);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const PaymentPage()),
      );
    } on CloverException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Init failed: ${e.message}')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.bootstrapInfo;
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (info != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.merchant?.name ?? '—',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text('CNPJ: ${info.cnpj ?? '—'}'),
                      Text('Terminal: ${info.device?.serial ?? '—'}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
            FilledButton(
              onPressed: _loading ? null : _login,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Connect to Clover'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Payment page
// ---------------------------------------------------------------------------

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _amountController = TextEditingController(text: '10,00');
  bool _loading = false;
  DeviceEventType? _deviceStatus;

  @override
  void initState() {
    super.initState();
    CloverPayments.instance.deviceEvents.listen((event) {
      if (mounted) setState(() => _deviceStatus = event.type);
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  int get _amountCents {
    final raw = _amountController.text.replaceAll(',', '').replaceAll('.', '');
    return int.tryParse(raw) ?? 0;
  }

  Future<void> _pay(PaymentType type) async {
    if (_amountCents <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount.')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final result = await CloverPayments.instance.sale(
        PaymentRequest(
          type: type,
          amountCents: _amountCents,
          externalId: DateTime.now().millisecondsSinceEpoch.toString(),
        ),
      );
      if (!mounted) return;
      _showResult(result);
    } on CloverException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error (${e.code}): ${e.message}')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showResult(PaymentResult result) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(result.success ? 'Approved' : 'Declined'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reason: ${result.reason ?? '—'}'),
            Text(
              'Amount: R\$ ${((result.amountCents ?? 0) / 100).toStringAsFixed(2)}',
            ),
            if (result.cardTransaction != null) ...[
              Text('Card: ${result.cardTransaction!.cardType ?? '—'} ****${result.cardTransaction!.last4 ?? ''}'),
              Text('Auth: ${result.cardTransaction!.authCode ?? '—'}'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Process Payment'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _DeviceStatusChip(status: _deviceStatus),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (centavos)',
                hintText: '1000 = R\$10,00',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _loading ? null : () => _pay(PaymentType.credit),
              icon: const Icon(Icons.credit_card),
              label: const Text('Credit'),
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: _loading ? null : () => _pay(PaymentType.debit),
              child: const Text('Debit'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _loading ? null : () => _pay(PaymentType.pix),
              child: const Text('PIX'),
            ),
            if (_loading) ...[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }
}

class _DeviceStatusChip extends StatelessWidget {
  const _DeviceStatusChip({this.status});

  final DeviceEventType? status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      DeviceEventType.ready => ('Ready', Colors.green),
      DeviceEventType.connected => ('Connecting', Colors.orange),
      DeviceEventType.disconnected => ('Disconnected', Colors.red),
      DeviceEventType.error => ('Error', Colors.red),
      null => ('Initializing', Colors.grey),
    };
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: color.withValues(alpha: 0.15),
      side: BorderSide(color: color),
    );
  }
}
