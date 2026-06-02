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
        tags: ['Burgers', 'American', 'Fast Food', 'Drinks', 'Desserts'],
        categories: [
          {'id': 'cat1', 'name': 'Burgers', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Sides', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Drinks', 'sortOrder': 2},
          {'id': 'cat4', 'name': 'Desserts', 'sortOrder': 3},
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
          _item('Coca-Cola', 'Chilled 330ml can of Coca-Cola', 10.0, 'cat3', true, []),
          _item('Sprite', 'Chilled 330ml can of Sprite', 10.0, 'cat3', true, []),
          _item('Fresh Orange Juice', '100% freshly squeezed orange juice', 18.0, 'cat3', true, []),
          _item('New York Cheesecake', 'Creamy rich cheesecake with strawberry compote', 28.0, 'cat4', true, []),
          _item('Warm Chocolate Brownie', 'Warm fudge brownie topped with chocolate drizzle', 26.0, 'cat4', true, []),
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
        tags: ['Sushi', 'Japanese', 'Healthy', 'Drinks', 'Desserts'],
        categories: [
          {'id': 'cat1', 'name': 'Rolls', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Nigiri', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Starters', 'sortOrder': 2},
          {'id': 'cat4', 'name': 'Desserts', 'sortOrder': 3},
          {'id': 'cat5', 'name': 'Drinks', 'sortOrder': 4},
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
          _item('Matcha Crepes', 'Japanese style crepes filled with sweet matcha cream', 30.0, 'cat4', true, []),
          _item('Japanese Green Tea', 'Hot authentic brewed Japanese green tea', 12.0, 'cat5', true, []),
          _item('Iced Lychee Tea', 'Refreshing iced tea infused with sweet lychee syrup', 18.0, 'cat5', true, []),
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
        tags: ['Pizza', 'Italian', 'Free Delivery', 'Drinks', 'Desserts'],
        categories: [
          {'id': 'cat1', 'name': 'Pizzas', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Pasta', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Sides', 'sortOrder': 2},
          {'id': 'cat4', 'name': 'Drinks', 'sortOrder': 3},
          {'id': 'cat5', 'name': 'Desserts', 'sortOrder': 4},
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
          _item('Coca-Cola', 'Chilled 330ml can of Coca-Cola', 10.0, 'cat4', true, []),
          _item('Italian Soda', 'Traditional carbonated soda with black cherry flavor', 15.0, 'cat4', true, []),
          _item('San Pellegrino', 'Chilled sparkling natural mineral water 500ml', 18.0, 'cat4', true, []),
          _item('Tiramisu', 'Layered Italian dessert with coffee-dipped ladyfingers and mascarpone', 32.0, 'cat5', true, []),
          _item('Panna Cotta', 'Silky vanilla cream custard topped with berry coulis', 28.0, 'cat5', true, []),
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
        tags: ['Thai', 'Asian', 'Healthy', 'Drinks', 'Desserts'],
        categories: [
          {'id': 'cat1', 'name': 'Curries', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Noodles', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Rice Dishes', 'sortOrder': 2},
          {'id': 'cat4', 'name': 'Desserts', 'sortOrder': 3},
          {'id': 'cat5', 'name': 'Drinks', 'sortOrder': 4},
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
          _item('Mango Sticky Rice', 'Sweet glutinous rice, fresh mango, coconut cream', 30.0, 'cat4', true, []),
          _item('Coconut Ice Cream', 'Authentic house-made Thai coconut ice cream', 24.0, 'cat4', true, []),
          _item('Thai Iced Tea', 'Sweet creamy iced black tea brewed with spices', 16.0, 'cat5', true, []),
          _item('Fresh Coconut Water', 'Refreshing chilled raw young coconut water', 20.0, 'cat5', true, []),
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
        tags: ['Shawarma', 'Arabic', 'Fast Food', 'Drinks', 'Desserts'],
        categories: [
          {'id': 'cat1', 'name': 'Wraps', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Plates', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Sides', 'sortOrder': 2},
          {'id': 'cat4', 'name': 'Drinks', 'sortOrder': 3},
          {'id': 'cat5', 'name': 'Desserts', 'sortOrder': 4},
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
          _item('Ayran', 'Chilled authentic salty yogurt beverage', 12.0, 'cat4', true, []),
          _item('Mint Lemonade', 'Freshly blended lemon juice with fresh mint leaves', 15.0, 'cat4', true, []),
          _item('Soft Drinks', 'Chilled can of soda', 10.0, 'cat4', true, []),
          _item('Baklava (3pcs)', 'Sweet flaky pastry filled with chopped nuts and honey', 24.0, 'cat5', true, []),
          _item('Kunafa', 'Warm cheese pastry soaked in sweet sugar syrup', 35.0, 'cat5', true, []),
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
        isOpen: true,
        tags: ['Chicken', 'Wings', 'American', 'Drinks', 'Desserts'],
        categories: [
          {'id': 'cat1', 'name': 'Wings', 'sortOrder': 0},
          {'id': 'cat2', 'name': 'Tenders', 'sortOrder': 1},
          {'id': 'cat3', 'name': 'Sides', 'sortOrder': 2},
          {'id': 'cat4', 'name': 'Drinks', 'sortOrder': 3},
          {'id': 'cat5', 'name': 'Desserts', 'sortOrder': 4},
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
          _item('Iced Sweet Tea', 'Chilled southern style sweet iced tea', 12.0, 'cat4', true, []),
          _item('Fresh Lemonade', 'House-made freshly squeezed sweet lemonade', 12.0, 'cat4', true, []),
          _item('Coca-Cola', 'Chilled 330ml can of Coca-Cola', 10.0, 'cat4', true, []),
          _item('Apple Pie', 'Warm double-crust apple pie slice', 26.0, 'cat5', true, []),
          _item('Giant Chocolate Chip Cookie', 'Freshly baked warm giant chewy cookie', 18.0, 'cat5', true, []),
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
    String finalLogoUrl = logoUrl;
    String finalBannerUrl = bannerUrl;

    if (finalLogoUrl.isEmpty || finalBannerUrl.isEmpty) {
      switch (cuisineType.toLowerCase()) {
        case 'burgers':
          finalLogoUrl = 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?q=80&w=300';
          finalBannerUrl = 'https://images.unsplash.com/photo-1550547660-d9450f859349?q=80&w=800';
          break;
        case 'sushi':
          finalLogoUrl = 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?q=80&w=300';
          finalBannerUrl = 'https://images.unsplash.com/photo-1611143669185-af224c5e3252?q=80&w=800';
          break;
        case 'pizza':
          finalLogoUrl = 'https://images.unsplash.com/photo-1513104890138-7c749659a591?q=80&w=300';
          finalBannerUrl = 'https://images.unsplash.com/photo-1628840042765-356cda07504e?q=80&w=800';
          break;
        case 'thai':
          finalLogoUrl = 'https://images.unsplash.com/photo-1559314809-0d155014e29e?q=80&w=300';
          finalBannerUrl = 'https://images.unsplash.com/photo-1455619452474-d2be8b1e70cd?q=80&w=800';
          break;
        case 'sandwiches':
          finalLogoUrl = 'https://images.unsplash.com/photo-1642821373181-696a545d3e41?q=80&w=300';
          finalBannerUrl = 'https://images.unsplash.com/photo-1509722747041-616f39b57569?q=80&w=800';
          break;
        case 'chicken':
          finalLogoUrl = 'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?q=80&w=300';
          finalBannerUrl = 'https://images.unsplash.com/photo-1608039829572-78524f79c4c7?q=80&w=800';
          break;
        default:
          finalLogoUrl = 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?q=80&w=300';
          finalBannerUrl = 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?q=80&w=800';
      }
    }

    final ref = _firestore.collection('restaurants').doc(id);
    await ref.set({
      'name': name,
      'logoUrl': finalLogoUrl,
      'bannerUrl': finalBannerUrl,
      'cuisineType': cuisineType,
      'rating': rating,
      'reviewCount': reviewCount,
      'deliveryTime': deliveryTime,
      'deliveryFee': deliveryFee,
      'minimumOrder': minimumOrder,
      'isOpen': isOpen,
      'tags': tags,
    });

    // Delete existing categories first to prevent orphaned categories
    final existingCategories = await ref.collection('categories').get();
    for (final doc in existingCategories.docs) {
      await doc.reference.delete();
    }

    for (final cat in categories) {
      await ref.collection('categories').doc(cat['id'] as String).set({
        'name': cat['name'],
        'sortOrder': cat['sortOrder'],
      });
    }

    // Delete existing menu items to prevent duplicates when re-seeding
    final existingItems = await ref.collection('menuItems').get();
    for (final doc in existingItems.docs) {
      await doc.reference.delete();
    }

    for (final item in menuItems) {
      final itemName = (item['name'] as String).toLowerCase();
      String itemImg = item['imageUrl'] as String? ?? '';
      if (itemImg.isEmpty) {
        if (itemName.contains('burger')) {
          itemImg = 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?q=80&w=500';
        } else if (itemName.contains('fries') || itemName.contains('onion')) {
          itemImg = 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?q=80&w=500';
        } else if (itemName.contains('roll') || itemName.contains('sushi')) {
          itemImg = 'https://images.unsplash.com/photo-1611143669185-af224c5e3252?q=80&w=500';
        } else if (itemName.contains('nigiri')) {
          itemImg = 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?q=80&w=500';
        } else if (itemName.contains('pizza') || itemName.contains('margherita')) {
          itemImg = 'https://images.unsplash.com/photo-1513104890138-7c749659a591?q=80&w=500';
        } else if (itemName.contains('curry') || itemName.contains('thai') || itemName.contains('mango sticky')) {
          itemImg = 'https://images.unsplash.com/photo-1455619452474-d2be8b1e70cd?q=80&w=500';
        } else if (itemName.contains('wrap') || itemName.contains('shawarma')) {
          itemImg = 'https://images.unsplash.com/photo-1642821373181-696a545d3e41?q=80&w=500';
        } else if (itemName.contains('wings') || itemName.contains('chicken') || itemName.contains('tenders')) {
          itemImg = 'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?q=80&w=500';
        } else if (itemName.contains('drink') || itemName.contains('shake') || itemName.contains('miso') || itemName.contains('soup') || itemName.contains('coca') || itemName.contains('sprite') || itemName.contains('tea') || itemName.contains('juice') || itemName.contains('lemonade') || itemName.contains('ayran')) {
          itemImg = 'https://images.unsplash.com/photo-1579888944880-d98341148733?q=80&w=500';
        } else if (itemName.contains('cake') || itemName.contains('brownie') || itemName.contains('mochi') || itemName.contains('crepe') || itemName.contains('tiramisu') || itemName.contains('cotta') || itemName.contains('baklava') || itemName.contains('kunafa') || itemName.contains('cookie') || itemName.contains('pie') || itemName.contains('dessert')) {
          itemImg = 'https://images.unsplash.com/photo-1551024601-bec78aea704b?q=80&w=500';
        } else {
          itemImg = 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?q=80&w=500';
        }
      }
      
      final updatedItem = Map<String, dynamic>.from(item);
      updatedItem['imageUrl'] = itemImg;

      await ref.collection('menuItems').add(updatedItem);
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
