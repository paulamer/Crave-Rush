import 'package:cloud_firestore/cloud_firestore.dart';

/// Run this script once to populate Firestore with sample data.
/// Call seedAll() from a temporary button in development or a CLI script.
class SeedData {
  final FirebaseFirestore _firestore;

  SeedData({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> seedAll() async {
    await Future.wait([
      _seedRestaurant(
        id: 'flamehouse',
        name: 'Flame House Burgers',
        cuisineType: 'Burgers',
        rating: 4.7,
        reviewCount: 1240,
        deliveryTime: 25,
        deliveryFee: 5.0,
        minimumOrder: 30.0,
        isOpen: true,
        tags: ['Burgers', 'American', 'Fast Food'],
        categories: [
          {'id': 'cat1', 'name': 'Burgers', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Sides', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Drinks', 'sortOrder': 2},
        ],
        menuItems: [
          _item('Classic Smash Burger', 'Double smash patty, American cheese, pickles, special sauce', 42.0, 'cat1', true, []),
          _item('Crispy Chicken Burger', 'Buttermilk fried chicken, coleslaw, chipotle mayo', 45.0, 'cat1', true, [
            _option('Size', [
              _choice('Regular', 0),
              _choice('Large', 8),
            ]),
          ]),
          _item('BBQ Bacon Burger', 'Wagyu beef, smoked bacon, BBQ sauce, onion rings', 55.0, 'cat1', true, [
            _option('Doneness', [
              _choice('Medium', 0),
              _choice('Well Done', 0),
            ]),
          ]),
          _item('Truffle Fries', 'Crispy fries tossed in truffle oil and parmesan', 22.0, 'cat2', true, []),
          _item('Onion Rings', 'Beer-battered onion rings with ranch dip', 18.0, 'cat2', true, []),
          _item('Chocolate Milkshake', 'Thick creamy chocolate shake', 25.0, 'cat3', true, []),
        ],
      ),
      _seedRestaurant(
        id: 'sushikyoto',
        name: 'Sushi Kyoto',
        cuisineType: 'Sushi',
        rating: 4.9,
        reviewCount: 876,
        deliveryTime: 40,
        deliveryFee: 8.0,
        minimumOrder: 60.0,
        isOpen: true,
        tags: ['Sushi', 'Japanese', 'Healthy'],
        categories: [
          {'id': 'cat1', 'name': 'Rolls', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Nigiri', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Starters', 'sortOrder': 2},
          {'id': 'cat4', 'name': 'Desserts', 'sortOrder': 3},
        ],
        menuItems: [
          _item('Dragon Roll', 'Shrimp tempura, avocado, eel sauce', 68.0, 'cat1', true, [
            _option('Spice Level', [
              _choice('Mild', 0),
              _choice('Spicy', 0),
              _choice('Extra Spicy', 0),
            ]),
          ]),
          _item('Rainbow Roll', 'California roll topped with assorted sashimi', 75.0, 'cat1', true, []),
          _item('Salmon Nigiri (2pcs)', 'Fresh Atlantic salmon over sushi rice', 35.0, 'cat2', true, []),
          _item('Tuna Nigiri (2pcs)', 'Bluefin tuna over sushi rice', 40.0, 'cat2', true, []),
          _item('Edamame', 'Salted steamed edamame', 18.0, 'cat3', true, []),
          _item('Miso Soup', 'Traditional Japanese miso with tofu and wakame', 15.0, 'cat3', true, []),
          _item('Mochi Ice Cream', 'Assorted mochi: strawberry, matcha, mango', 28.0, 'cat4', true, []),
        ],
      ),
      _seedRestaurant(
        id: 'pizzanapoli',
        name: 'Pizza Napoli',
        cuisineType: 'Pizza',
        rating: 4.5,
        reviewCount: 2100,
        deliveryTime: 30,
        deliveryFee: 0.0,
        minimumOrder: 40.0,
        isOpen: true,
        tags: ['Pizza', 'Italian', 'Free Delivery'],
        categories: [
          {'id': 'cat1', 'name': 'Pizzas', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Pasta', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Sides', 'sortOrder': 2},
          {'id': 'cat4', 'name': 'Drinks', 'sortOrder': 3},
        ],
        menuItems: [
          _item('Margherita', 'San Marzano tomatoes, fresh mozzarella, basil', 48.0, 'cat1', true, [
            _option('Size', [
              _choice('Regular (10")', 0),
              _choice('Large (14")', 15),
              _choice('Family (18")', 30),
            ]),
          ]),
          _item('Pepperoni', 'Loaded pepperoni, mozzarella, tomato sauce', 55.0, 'cat1', true, [
            _option('Size', [
              _choice('Regular (10")', 0),
              _choice('Large (14")', 15),
            ]),
          ]),
          _item('4 Cheese Pizza', 'Mozzarella, gorgonzola, parmesan, ricotta', 60.0, 'cat1', true, []),
          _item('Truffle Mushroom', 'Truffle oil, wild mushrooms, fontina, arugula', 65.0, 'cat1', true, []),
          _item('Spaghetti Bolognese', 'Slow-cooked beef ragu, parmesan', 52.0, 'cat2', true, []),
          _item('Garlic Bread', 'Stone-baked bread with garlic butter', 18.0, 'cat3', true, []),
        ],
      ),
      _seedRestaurant(
        id: 'thaisoul',
        name: 'Thai Soul Kitchen',
        cuisineType: 'Thai',
        rating: 4.6,
        reviewCount: 540,
        deliveryTime: 35,
        deliveryFee: 6.0,
        minimumOrder: 50.0,
        isOpen: true,
        tags: ['Thai', 'Asian', 'Healthy'],
        categories: [
          {'id': 'cat1', 'name': 'Curries', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Noodles', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Rice Dishes', 'sortOrder': 2},
        ],
        menuItems: [
          _item('Green Curry', 'Coconut milk, green chili, chicken or tofu, jasmine rice', 52.0, 'cat1', true, [
            _option('Protein', [
              _choice('Chicken', 0),
              _choice('Tofu', 0),
              _choice('Shrimp', 8),
            ]),
          ]),
          _item('Massaman Curry', 'Rich coconut curry, potatoes, peanuts, beef', 58.0, 'cat1', true, []),
          _item('Pad Thai', 'Rice noodles, egg, beansprouts, peanuts, tamarind', 48.0, 'cat2', true, []),
          _item('Tom Yum Noodle Soup', 'Spicy lemongrass broth, shrimp, mushrooms', 52.0, 'cat2', true, []),
          _item('Mango Sticky Rice', 'Sweet glutinous rice, fresh mango, coconut cream', 30.0, 'cat3', true, []),
        ],
      ),
      _seedRestaurant(
        id: 'shawarmapalace',
        name: 'Shawarma Palace',
        cuisineType: 'Sandwiches',
        rating: 4.4,
        reviewCount: 3200,
        deliveryTime: 20,
        deliveryFee: 3.0,
        minimumOrder: 25.0,
        isOpen: true,
        tags: ['Shawarma', 'Arabic', 'Fast Food'],
        categories: [
          {'id': 'cat1', 'name': 'Wraps', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Plates', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Sides', 'sortOrder': 2},
        ],
        menuItems: [
          _item('Chicken Shawarma Wrap', 'Juicy chicken, garlic sauce, pickles, fries', 28.0, 'cat1', true, [
            _option('Bread', [
              _choice('Pita', 0),
              _choice('Saj', 0),
            ]),
          ]),
          _item('Meat Shawarma Wrap', 'Mixed lamb & beef, tahini, tomatoes', 32.0, 'cat1', true, []),
          _item('Chicken Plate', 'Shawarma chicken, rice, salad, sauces', 45.0, 'cat2', true, []),
          _item('Hummus', 'Creamy hummus with olive oil and paprika', 18.0, 'cat3', true, []),
          _item('Fattoush Salad', 'Fresh vegetables, sumac, crispy bread', 22.0, 'cat3', true, []),
        ],
      ),
      _seedRestaurant(
        id: 'wingsking',
        name: 'Wings King',
        cuisineType: 'Chicken',
        rating: 4.3,
        reviewCount: 1890,
        deliveryTime: 22,
        deliveryFee: 4.0,
        minimumOrder: 35.0,
        isOpen: false,
        tags: ['Chicken', 'Wings', 'American'],
        categories: [
          {'id': 'cat1', 'name': 'Wings', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Tenders', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Sides', 'sortOrder': 2},
        ],
        menuItems: [
          _item('Classic Wings (8pcs)', 'Choose your flavor: BBQ, Buffalo, Honey Garlic', 48.0, 'cat1', true, [
            _option('Flavor', [
              _choice('BBQ', 0),
              _choice('Buffalo', 0),
              _choice('Honey Garlic', 0),
              _choice('Lemon Pepper', 0),
            ]),
          ]),
          _item('Loaded Wings (12pcs)', 'Double order with 2 dipping sauces', 68.0, 'cat1', true, []),
          _item('Crispy Tenders (5pcs)', 'Hand-breaded chicken tenders', 42.0, 'cat2', true, []),
          _item('Waffle Fries', 'Crispy waffle-cut fries with ranch', 20.0, 'cat3', true, []),
          _item('Mac & Cheese', 'Creamy cheddar mac and cheese', 22.0, 'cat3', true, []),
        ],
      ),
    ]);
  }

  Future<void> _seedRestaurant({
    required String id,
    required String name,
    required String cuisineType,
    required double rating,
    required int reviewCount,
    required int deliveryTime,
    required double deliveryFee,
    required double minimumOrder,
    required bool isOpen,
    required List<String> tags,
    required List<Map<String, dynamic>> categories,
    required List<Map<String, dynamic>> menuItems,
    String logoUrl = '',
    String bannerUrl = '',
  }) async {
    final ref = _firestore.collection('restaurants').doc(id);
    await ref.set({
      'name': name,
      'logoUrl': logoUrl,
      'bannerUrl': bannerUrl,
      'cuisineType': cuisineType,
      'rating': rating,
      'reviewCount': reviewCount,
      'deliveryTime': deliveryTime,
      'deliveryFee': deliveryFee,
      'minimumOrder': minimumOrder,
      'isOpen': isOpen,
      'tags': tags,
    });

    for (final cat in categories) {
      await ref.collection('categories').doc(cat['id'] as String).set({
        'name': cat['name'],
        'sortOrder': cat['sortOrder'],
      });
    }

    for (final item in menuItems) {
      await ref.collection('menuItems').add(item);
    }
  }

  Map<String, dynamic> _item(
    String name,
    String description,
    double price,
    String categoryId,
    bool available,
    List<Map<String, dynamic>> options,
  ) =>
      {
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': '',
        'categoryId': categoryId,
        'isAvailable': available,
        'options': options,
      };

  Map<String, dynamic> _option(
          String label, List<Map<String, dynamic>> choices) =>
      {'label': label, 'choices': choices};

  Map<String, dynamic> _choice(String name, double extraPrice) =>
      {'name': name, 'extraPrice': extraPrice};
}

