import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/backend.dart';

enum PayMethod { easypaisa, jazzcash, bank }

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _form = GlobalKey<FormState>();
  PayMethod _method = PayMethod.easypaisa;
  String _bank = 'HBL';
  final _mobile = TextEditingController();
  final _cardName = TextEditingController();
  final _cardNo = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  bool _paying = false;

  static const _banks = ['HBL', 'UBL', 'MCB', 'Meezan Bank', 'Allied Bank', 'Bank Alfalah', 'Other'];

  String get _methodLabel {
    switch (_method) {
      case PayMethod.easypaisa:
        return 'EasyPaisa';
      case PayMethod.jazzcash:
        return 'JazzCash';
      case PayMethod.bank:
        return 'Card - $_bank';
    }
  }

  Future<void> _pay() async {
    if (!_form.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    setState(() => _paying = true);
    try {
      // NOTE: the charge is simulated. To take real money, call your payment
      // gateway (EasyPaisa / JazzCash / bank API) here from a backend.
      await Future.delayed(const Duration(seconds: 2));

      String ref;
      if (_method == PayMethod.bank) {
        final n = _cardNo.text.replaceAll(' ', '');
        ref = '**** ${n.substring(n.length - 4)}'; // never store full card data
      } else {
        ref = _mobile.text.trim();
      }
      final orderId = await backend.placeOrder(
        cart: cart,
        paymentMethod: _methodLabel,
        paymentReference: ref,
      );
      cart.clear();
      if (!mounted) return;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 56),
          title: const Text('Payment successful'),
          content: Text('Your takeaway order is placed.\nOrder ID: $orderId'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).popUntil((r) => r.isFirst),
              child: const Text('Back to home'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Payment failed: ${errText(e)}')));
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isWallet = _method != PayMethod.bank;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Amount to pay: Rs. ${cart.total}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                RadioGroup<PayMethod>(
                  groupValue: _method,
                  onChanged: (v) => setState(() => _method = v!),
                  child: const Column(children: [
                    RadioListTile<PayMethod>(
                        value: PayMethod.easypaisa, title: Text('EasyPaisa')),
                    RadioListTile<PayMethod>(
                        value: PayMethod.jazzcash, title: Text('JazzCash')),
                    RadioListTile<PayMethod>(
                        value: PayMethod.bank,
                        title: Text('Other banks (Debit / Credit card)')),
                  ]),
                ),
                const SizedBox(height: 12),
                if (isWallet)
                  TextFormField(
                    controller: _mobile,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 11,
                    validator: (v) => (v == null || v.length != 11) ? 'Enter 11-digit account number' : null,
                    decoration: InputDecoration(labelText: '$_methodLabel account number (03XXXXXXXXX)'),
                  )
                else ...[
                  DropdownButtonFormField<String>(
                    initialValue: _bank,
                    decoration: const InputDecoration(labelText: 'Bank'),
                    items: _banks.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                    onChanged: (v) => setState(() => _bank = v!),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _cardName,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                    decoration: const InputDecoration(labelText: 'Card holder name'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _cardNo,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)],
                    validator: (v) => (v == null || v.length != 16) ? 'Enter 16-digit card number' : null,
                    decoration: const InputDecoration(labelText: 'Card number'),
                  ),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                      child: TextFormField(
                        controller: _expiry,
                        keyboardType: TextInputType.datetime,
                        validator: (v) => RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(v ?? '') ? null : 'MM/YY',
                        decoration: const InputDecoration(labelText: 'Expiry (MM/YY)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _cvv,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                        validator: (v) => (v == null || v.length < 3) ? 'CVV' : null,
                        decoration: const InputDecoration(labelText: 'CVV'),
                      ),
                    ),
                  ]),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: FilledButton(
                    onPressed: _paying ? null : _pay,
                    child: _paying
                        ? const SizedBox(width: 22, height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text('Pay Rs. ${cart.total}'),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}