import '../models/cafe.dart';

const _u = 'https://images.unsplash.com/';
const _q = '?auto=format&fit=crop&w=800&q=70';

MenuItem _i(String n, int p) => MenuItem(name: n, price: p);

/// Default cafes and menus. Uploaded to Firestore on first run (Firebase mode)
/// or used directly (local mode).
final List<Cafe> seedCafes = [
  Cafe(id: 'Slow-pour', name: 'Slow pour', description: 'Coffee, shakes & snacks',
      image: '${_u}photo-1509042239860-f550ce710b93$_q', menu: [
    _i('Cappuccino', 350), _i('Iced Latte', 400), _i('Chocolate Shake', 380),
    _i('Club Sandwich', 450), _i('Brownie', 220)]),
  Cafe(id: 'burger-hub', name: 'Burger Hub', description: 'Juicy burgers & fries',
      image: '${_u}photo-1568901346375-23c9450c58cd$_q', menu: [
    _i('Zinger Burger', 480), _i('Beef Smash Burger', 620), _i('Fries', 180),
    _i('Chicken Wrap', 400), _i('Cola', 100)]),
  Cafe(id: 'pizza-point', name: 'Pizza Point', description: 'Fresh oven-baked pizza',
      image: '${_u}photo-1565299624946-b28f40a0ae38$_q', menu: [
    _i('Fajita Pizza (S)', 650), _i('Tikka Pizza (S)', 650), _i('Pepperoni Pizza (S)', 750),
    _i('Garlic Bread', 250), _i('Pasta Alfredo', 550)]),
  Cafe(id: 'desi-dhaba', name: 'Desi Dhaba', description: 'Traditional Pakistani meals',
      image: '${_u}photo-1555396273-367ea4eb4db5$_q', menu: [
    _i('Chicken Biryani', 350), _i('Daal Chawal', 250), _i('Chicken Karahi (Half)', 900),
    _i('Naan', 40), _i('Lassi', 150)]),
  Cafe(id: 'sweet-tooth', name: 'Sweet Tooth', description: 'Desserts & bakery',
      image: '${_u}photo-1517248135467-4c7edcad34c4$_q', menu: [
    _i('Chocolate Cake Slice', 300), _i('Donut', 150), _i('Cheesecake', 350),
    _i('Ice Cream Scoop', 120), _i('Waffle', 400)]),
  Cafe(id: 'wrap-n-roll', name: 'Wrap N Roll', description: 'Rolls, wraps & parathas',
      image: '${_u}photo-1504674900247-0877df9cc836$_q', menu: [
    _i('Chicken Paratha Roll', 300), _i('Beef Kabab Roll', 350), _i('Zinger Wrap', 380),
    _i('Aloo Paratha', 180), _i('Chai', 80)]),
  Cafe(id: 'green-bowl', name: 'Green Bowl', description: 'Healthy salads & bowls',
      image: '${_u}photo-1498837167922-ddd27525d352$_q', menu: [
    _i('Caesar Salad', 450), _i('Chicken Rice Bowl', 500), _i('Fruit Chaat', 250),
    _i('Fresh Juice', 220), _i('Veggie Wrap', 350)]),
  Cafe(id: 'bbq-tonight', name: 'BBQ Tonight', description: 'Grills, tikka & kebabs',
      image: '${_u}photo-1414235077428-338989a2e8c0$_q', menu: [
    _i('Chicken Tikka Leg', 420), _i('Seekh Kabab (4pc)', 450), _i('Malai Boti', 550),
    _i('Raita', 60), _i('Roti', 25)]),
  Cafe(id: 'noodle-bar', name: 'Noodle Bar', description: 'Chinese & noodles',
      image: '${_u}photo-1466978913421-dad2ebd01d17$_q', menu: [
    _i('Chicken Chowmein', 450), _i('Manchurian', 600), _i('Egg Fried Rice', 380),
    _i('Hot & Sour Soup', 300), _i('Spring Rolls (4pc)', 280)]),
];
