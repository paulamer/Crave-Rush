import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel extends Equatable {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String? photoUrl;
  final DateTime createdAt;
  final List<AddressModel> savedAddresses;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.photoUrl,
    required this.createdAt,
    this.savedAddresses = const [],
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    if (data.isEmpty) {
      return UserModel(
        uid: doc.id,
        name: 'Guest',
        email: '',
        phone: '',
        createdAt: DateTime.now(),
      );
    }
    return UserModel(
      uid: data['uid'] as String? ?? doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      savedAddresses: (data['savedAddresses'] as List<dynamic>? ?? [])
          .map((e) => AddressModel.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'photoUrl': photoUrl,
        'createdAt': Timestamp.fromDate(createdAt),
        'savedAddresses': savedAddresses.map((a) => a.toMap()).toList(),
      };

  UserModel copyWith({
    String? name,
    String? phone,
    String? photoUrl,
    List<AddressModel>? savedAddresses,
  }) =>
      UserModel(
        uid: uid,
        name: name ?? this.name,
        email: email,
        phone: phone ?? this.phone,
        photoUrl: photoUrl ?? this.photoUrl,
        createdAt: createdAt,
        savedAddresses: savedAddresses ?? this.savedAddresses,
      );

  @override
  List<Object?> get props => [uid, name, email, phone, photoUrl, createdAt];
}

class AddressModel extends Equatable {
  final String id;
  final String label;
  final String street;
  final String city;
  final double? lat;
  final double? lng;

  const AddressModel({
    required this.id,
    required this.label,
    required this.street,
    required this.city,
    this.lat,
    this.lng,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) => AddressModel(
        id: map['id'] as String? ?? '',
        label: map['label'] as String? ?? '',
        street: map['street'] as String? ?? '',
        city: map['city'] as String? ?? '',
        lat: (map['lat'] as num?)?.toDouble(),
        lng: (map['lng'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'street': street,
        'city': city,
        'lat': lat,
        'lng': lng,
      };

  String get displayAddress => '$street, $city';

  AddressModel copyWith({
    String? label,
    String? street,
    String? city,
    double? lat,
    double? lng,
  }) =>
      AddressModel(
        id: id,
        label: label ?? this.label,
        street: street ?? this.street,
        city: city ?? this.city,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
      );

  @override
  List<Object?> get props => [id, label, street, city];
}

