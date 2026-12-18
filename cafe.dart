class MenuItem {
  final String name;
  final int price;
  const MenuItem({required this.name, required this.price});

  factory MenuItem.fromMap(Map<String, dynamic> m) =>
      MenuItem(name: m['name'] as String, price: (m['price'] as num).toInt());

  Map<String, dynamic> toMap() => {'name': name, 'price': price};
}

class Cafe {
  final String id;
  final String name;
  final String description;
  final String image;
  final List<MenuItem> menu;

  const Cafe({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.menu,
  });

  factory Cafe.fromMap(String id, Map<String, dynamic> m) => Cafe(
        id: id,
        name: m['name'] as String,
        description: m['description'] as String,
        image: m['image'] as String,
        menu: (m['menu'] as List)
            .map((e) => MenuItem.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'image': image,
        'menu': menu.map((e) => e.toMap()).toList(),
      };
}
