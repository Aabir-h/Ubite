import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cafe.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';

const _orange = Color(0xFFFF6B00);
const _orangeLight = Color(0xFFFF9A3D);
const _brown = Color(0xFF4E2A12);
const _bg = Color(0xFFFFF8F3);
const _peach = Color(0xFFFFE3CC);

class MenuScreen extends StatelessWidget {
  final Cafe cafe;
  const MenuScreen({super.key, required this.cafe});

  // Emoji picked from the item name.
  String _emoji(String name) {
    final n = name.toLowerCase();
    const map = <String, String>{
      'burger': '🍔', 'pizza': '🍕', 'fries': '🍟', 'wrap': '🌯', 'roll': '🌯',
      'paratha': '🥙', 'sandwich': '🥪', 'pasta': '🍝', 'noodle': '🍜',
      'chowmein': '🍜', 'soup': '🍲', 'biryani': '🍛', 'rice': '🍚',
      'daal': '🍲', 'karahi': '🍛', 'naan': '🫓', 'roti': '🫓', 'kabab': '🍢',
      'tikka': '🍗', 'boti': '🍢', 'chicken': '🍗', 'salad': '🥗',
      'cake': '🍰', 'cheesecake': '🍰', 'brownie': '🍫', 'donut': '🍩',
      'waffle': '🧇', 'ice cream': '🍨', 'shake': '🥤', 'cola': '🥤',
      'juice': '🧃', 'lassi': '🥛', 'chai': '🍵', 'coffee': '☕',
      'cappuccino': '☕', 'latte': '☕', 'chaat': '🍓', 'raita': '🥣',
      'spring': '🥟', 'manchurian': '🥘', 'bread': '🥖',
    };
    for (final e in map.entries) {
      if (n.contains(e.key)) return e.value;
    }
    return '🍽️';
  }

  int _qty(CartProvider cart, MenuItem item) {
    if (cart.cafe?.id != cafe.id) return 0;
    for (final l in cart.lines) {
      if (l.item.name == item.name) return l.qty;
    }
    return 0;
  }

  void _add(BuildContext context, MenuItem item) {
    final cleared = context.read<CartProvider>().add(cafe, item);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _brown,
        duration: const Duration(seconds: 2),
        content: Text(cleared
            ? 'Cart cleared (one café per order). Added ${item.name}.'
            : '${item.name} added to cart'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          _appBar(context, cart),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Row(children: [
                    Container(
                      width: 5,
                      height: 22,
                      decoration: BoxDecoration(
                          color: _orange, borderRadius: BorderRadius.circular(4)),
                    ),
                    const SizedBox(width: 10),
                    const Text('Menu',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold, color: _brown)),
                    const Spacer(),
                    const Icon(Icons.touch_app, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text('Tap Add to order',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  ]),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                    child: _itemCard(context, cart, cafe.menu[i]),
                  ),
                ),
              ),
              childCount: cafe.menu.length,
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: cart.isEmpty ? 32 : 110)),
        ],
      ),
      bottomNavigationBar: cart.isEmpty ? null : _cartBar(context, cart),
    );
  }

  // ------------------------------------------------------------ top banner
  Widget _appBar(BuildContext context, CartProvider cart) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 260,
      backgroundColor: _orange,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Badge(
            isLabelVisible: cart.count > 0,
            label: Text('${cart.count}'),
            backgroundColor: _brown,
            child: IconButton(
              tooltip: 'Cart',
              icon: const Icon(Icons.shopping_cart),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CartScreen())),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(start: 56, bottom: 16),
        title: Text(cafe.name,
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
        background: Stack(fit: StackFit.expand, children: [
          Image.network(
            cafe.image,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [_orange, _orangeLight])),
              child: const Icon(Icons.restaurant, size: 72, color: Colors.white54),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black38, Colors.transparent, Colors.black87],
                stops: [0.0, 0.4, 1.0],
              ),
            ),
          ),
          Positioned(
            left: 56,
            right: 16,
            bottom: 62,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(cafe.description,
                    style: const TextStyle(fontSize: 14, color: Colors.white70)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 6, children: [
                  _pill(Icons.shopping_bag_outlined, 'Takeaway only'),
                  _pill(Icons.restaurant_menu, '${cafe.menu.length} items'),
                  _pill(Icons.bolt, 'Skip the queue'),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 4),
        Text(text,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
      ]),
    );
  }

  // ------------------------------------------------------------- item card
  Widget _itemCard(BuildContext context, CartProvider cart, MenuItem item) {
    final qty = _qty(cart, item);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: qty > 0 ? _orange : Colors.transparent, width: 1.5),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Row(children: [
        Container(
          width: 66,
          height: 66,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_peach, Color(0xFFFFF1E4)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(_emoji(item.name), style: const TextStyle(fontSize: 34)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700, color: _brown)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: _peach,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Rs. ${item.price}',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w800, color: _orange)),
            ),
          ]),
        ),
        const SizedBox(width: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: qty == 0
              ? FilledButton.icon(
                  key: const ValueKey('add'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _orange,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                  onPressed: () => _add(context, item),
                )
              : Container(
                  key: const ValueKey('stepper'),
                  decoration: BoxDecoration(
                    color: _orange,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.remove, color: Colors.white, size: 20),
                      onPressed: () =>
                          context.read<CartProvider>().decrease(item.name),
                    ),
                    Text('$qty',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.add, color: Colors.white, size: 20),
                      onPressed: () =>
                          context.read<CartProvider>().increase(item.name),
                    ),
                  ]),
                ),
        ),
      ]),
    );
  }

  // ---------------------------------------------------------- bottom cart bar
  Widget _cartBar(BuildContext context, CartProvider cart) {
    return SafeArea(
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Material(
              color: _brown,
              elevation: 8,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CartScreen())),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Row(children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: _orange, borderRadius: BorderRadius.circular(14)),
                      child: Text('${cart.count}',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('View cart',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                    ),
                    Text('Rs. ${cart.total}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_ios,
                        color: Colors.white, size: 16),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}