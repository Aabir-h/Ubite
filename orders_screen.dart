import 'package:flutter/material.dart';
import '../services/backend.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  String _date(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year}  ${d.hour}:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: backend.myOrders(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final orders = snap.data!;
          if (orders.isEmpty) return const Center(child: Text('No orders yet'));
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                itemBuilder: (_, i) {
                  final o = orders[i];
                  final items = (o['items'] as List)
                      .map((e) => '${e['qty']} x ${e['name']}')
                      .join(', ');
                  return Card(
                    child: ListTile(
                      isThreeLine: true,
                      title: Text('${o['cafeName']}  •  Rs. ${o['total']}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          '$items\n${_date(o['createdAtMs'] as int)}  •  ${o['paymentMethod']}'),
                      trailing: Chip(label: Text('${o['status']}')),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
