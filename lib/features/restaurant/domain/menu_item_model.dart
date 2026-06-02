import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OptionChoice extends Equatable {
  final String name;
  final double extraPrice;

  const OptionChoice({
    required this.name,
    required this.extraPrice,
  });

  factory OptionChoice.fromMap(Map<String, dynamic> map) => OptionChoice(
        name: map['name'] as String? ?? '',
        extraPrice: (map['extraPrice'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'extraPrice': extraPrice,
      };

  @override
  List<Object?> get props => [name, extraPrice];
}

class MenuItemOption extends Equatable {
  final String label;
  final List<OptionChoice> choices;

  const MenuItemOption({
    required this.label,
    required this.choices,
  });

  factory MenuItemOption.fromMap(Map<String, dynamic> map) => MenuItemOption(
        label: map['label'] as String? ?? '',
        choices: (map['choices'] as List<dynamic>? ?? [])
            .map((c) => OptionChoice.fromMap(c as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toMap() => {
        'label': label,
        'choices': choices.map((c) => c.toMap()).toList(),
      };

  @override
  List<Object?> get props => [label, choices];
}

class MenuItemModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String categoryId;
  final bool isAvailable;
  final List<MenuItemOption> options;
  final String? restaurantId;

  const MenuItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.categoryId,
    required this.isAvailable,
    this.options = const [],
    this.restaurantId,
  });

  bool get hasOptions => options.isNotEmpty;

  factory MenuItemModel.fromFirestore(DocumentSnapshot doc,
      {String? restaurantId}) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return MenuItemModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: data['imageUrl'] as String? ?? '',
      categoryId: data['categoryId'] as String? ?? '',
      isAvailable: data['isAvailable'] as bool? ?? true,
      options: (data['options'] as List<dynamic>? ?? [])
          .map((o) => MenuItemOption.fromMap(o as Map<String, dynamic>))
          .toList(),
      restaurantId: restaurantId,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'categoryId': categoryId,
        'isAvailable': isAvailable,
        'options': options.map((o) => o.toMap()).toList(),
      };

  @override
  List<Object?> get props => [id, name, price, categoryId];
}

