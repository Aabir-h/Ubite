import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cafe.dart';
import '../providers/cart_provider.dart';
import '../services/backend.dart';
import 'cart_screen.dart';
import 'menu_screen.dart';
import 'orders_screen.dart';

const _orange = Color(0xFFFF6B00);
const _orangeLight = Color(0xFFFF9A3D);
const _brown = Color(0xFF4E2A12);
const _bg = Color(0xFFFFF8F3);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Created once so the stream is not restarted on every rebuild.
  late final Stream<List<Cafe>> _cafes = backend.cafes();
  final _search = TextEditingController();
  String _query = '';

  static const _chips = ['All', 'Burgers', 'Pizza', 'Coffee', 'Desi', 'Desserts', 'BBQ'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setQuery(String q) {
    _search.text = q;
    _search.selection = TextSelection.collapsed(offset: q.length);
    setState(() => _query = q);
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      backgroundColor: _bg,
      body: StreamBuilder<List<Cafe>>(
        stream: _cafes,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load cafes: ${snap.error}'),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final q = _query.trim().toLowerCase();
          final cafes = snap.data!
              .where((c) =>
                  q.isEmpty ||
                  q == 'all' ||
                  c.name.toLowerCase().contains(q) ||
                  c.description.toLowerCase().contains(q))
              .toList();

          return LayoutBuilder(builder: (context, c) {
            final width = c.maxWidth;
            final hPad = width > 1232 ? (width - 1200) / 2 : 16.0;
            final cols = width > 1100 ? 3 : (width > 650 ? 2 : 1);

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _header(context, hPad, cart)),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 8),
                  sliver: SliverToBoxAdapter(
                    child: Row(children: [
                      Container(
                        width: 5,
                        height: 22,
                        decoration: BoxDecoration(
                          color: _orange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text('Campus Cafés',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold, color: _brown)),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE3CC),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('${cafes.length}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: _orange)),
                      ),
                    ]),
                  ),
                ),
                if (cafes.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.search_off, size: 56, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('No cafés found', style: TextStyle(fontSize: 16)),
                        ]),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 32),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 18,
                        mainAxisSpacing: 18,
                        childAspectRatio: 1.35,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => _CafeCard(cafe: cafes[i]),
                        childCount: cafes.length,
                      ),
                    ),
                  ),
              ],
            );
          });
        },
      ),
    );
  }

  // ---------------------------------------------------------------- header
  Widget _header(BuildContext context, double hPad, CartProvider cart) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_orange, _orangeLight],
          ),
        ),
        child: Stack(children: [
          // decorative circles
          Positioned(
            right: -50,
            top: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: const BoxDecoration(color: Colors.white12, shape: BoxShape.circle),
            ),
          ),
          Positioned(
            left: -40,
            bottom: -60,
            child: Container(
              width: 160,
              height: 160,
              decoration: const BoxDecoration(color: Colors.white10, shape: BoxShape.circle),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // top row: logo + actions
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.fastfood, color: _orange, size: 22),
                  ),
                  const SizedBox(width: 10),
                  const Text('UBite',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5)),
                  const Spacer(),
                  _action(
                    icon: Icons.receipt_long,
                    tooltip: 'My orders',
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const OrdersScreen())),
                  ),
                  const SizedBox(width: 8),
                  Badge(
                    isLabelVisible: cart.count > 0,
                    label: Text('${cart.count}'),
                    backgroundColor: _brown,
                    child: _action(
                      icon: Icons.shopping_cart,
                      tooltip: 'Cart',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const CartScreen())),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _action(
                    icon: Icons.logout,
                    tooltip: 'Logout',
                    onTap: () {
                      context.read<CartProvider>().clear();
                      backend.logout();
                    },
                  ),
                ]),
                const SizedBox(height: 28),
                const Text('Hungry? 😋',
                    style: TextStyle(
                        fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 4),
                const Text('Order takeaway from your campus cafés\nand skip the queue.',
                    style: TextStyle(fontSize: 16, color: Colors.white, height: 1.4)),
                const SizedBox(height: 20),
                // search bar
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Material(
                    elevation: 4,
                    shadowColor: Colors.black26,
                    borderRadius: BorderRadius.circular(30),
                    child: TextField(
                      controller: _search,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Search cafés or food...',
                        prefixIcon: const Icon(Icons.search, color: _orange),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => _setQuery(''),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // quick filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _chips.map((label) {
                      final selected = (label == 'All' && _query.isEmpty) ||
                          _query.toLowerCase() == label.toLowerCase();
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: _brown,
                          backgroundColor: Colors.white,
                          side: BorderSide.none,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : _brown,
                          ),
                          onSelected: (_) => _setQuery(label == 'All' ? '' : label),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _action({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon),
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white24,
        foregroundColor: Colors.white,
      ),
    );
  }
}

// ------------------------------------------------------------------ café card
class _CafeCard extends StatefulWidget {
  final Cafe cafe;
  const _CafeCard({required this.cafe});

  @override
  State<_CafeCard> createState() => _CafeCardState();
}

class _CafeCardState extends State<_CafeCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final cafe = widget.cafe;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 160),
        child: Material(
          elevation: _hover ? 10 : 3,
          shadowColor: Colors.black38,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => MenuScreen(cafe: cafe))),
            child: Stack(fit: StackFit.expand, children: [
              Image.network(
                cafe.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [_orange, _orangeLight]),
                  ),
                  child: const Icon(Icons.restaurant, size: 56, color: Colors.white),
                ),
                loadingBuilder: (_, child, p) => p == null
                    ? child
                    : Container(
                        color: const Color(0xFFFFE3CC),
                        child: const Center(
                            child: CircularProgressIndicator(color: _orange)),
                      ),
              ),
              // dark gradient so the text is readable
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                    stops: [0.4, 1.0],
                  ),
                ),
              ),
              // takeaway pill
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.shopping_bag_outlined, size: 14, color: _orange),
                    SizedBox(width: 4),
                    Text('Takeaway',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold, color: _brown)),
                  ]),
                ),
              ),
              // items count pill
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${cafe.menu.length} items',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
              // name, description and arrow
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(cafe.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                        const SizedBox(height: 2),
                        Text(cafe.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: Colors.white70)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: _orange,
                    child: Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}