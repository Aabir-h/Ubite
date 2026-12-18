import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'payment_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Your cart')),
      body: cart.isEmpty
          ? const Center(child: Text('Your cart is empty'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('${cart.cafe!.name} • Takeaway',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      children: cart.lines.map((l) {
                        return ListTile(
                          title: Text(l.item.name),
                          subtitle: Text('Rs. ${l.item.price} each'),
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => cart.decrease(l.item.name),
                            ),
                            Text('${l.qty}', style: const TextStyle(fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => cart.increase(l.item.name),
                            ),
                            SizedBox(
                              width: 80,
                              child: Text('Rs. ${l.item.price * l.qty}',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                            ),
                          ]),
                        );
                      }).toList(),
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Total bill',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('Rs. ${cart.total}',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      ]),
                      const SizedBox(height: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const PaymentScreen())),
                        child: const Text('Checkout'),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
    );
  }
}
