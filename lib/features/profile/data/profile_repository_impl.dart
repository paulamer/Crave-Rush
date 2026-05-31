import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../core/errors/failure.dart';
import '../domain/profile_repository.dart';
import '../../auth/domain/user_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final Uuid _uuid;

  ProfileRepositoryImpl({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
    required Uuid uuid,
  })  : _firestore = firestore,
        _storage = storage,
        _uuid = uuid;

  @override
  Future<Either<Failure, UserModel>> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return const Left(NotFoundFailure());
      return Right(UserModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateUserProfile({
    required String uid,
    required String name,
    required String phone,
    String? photoUrl,
  }) async {
    try {
      final data = <String, dynamic>{
        'name': name,
        'phone': phone,
      };
      if (photoUrl != null) data['photoUrl'] = photoUrl;
      await _firestore.collection('users').doc(uid).update(data);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> uploadAvatar(String uid, String filePath) async {
    try {
      final file = File(filePath);
      final ref = _storage.ref('users/$uid/avatar.jpg');
      await ref.putFile(file);
      final url = await ref.getDownloadURL();
      await _firestore.collection('users').doc(uid).update({'photoUrl': url});
      return Right(url);
    } catch (e) {
      return Left(StorageFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addSavedAddress(
      String uid, AddressModel address) async {
    try {
      final newAddress = AddressModel(
        id: _uuid.v4(),
        label: address.label,
        street: address.street,
        city: address.city,
        lat: address.lat,
        lng: address.lng,
      );
      await _firestore.collection('users').doc(uid).update({
        'savedAddresses': FieldValue.arrayUnion([newAddress.toMap()]),
      });
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateSavedAddress(
      String uid, AddressModel address) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      final user = UserModel.fromFirestore(doc);
      final updatedAddresses = user.savedAddresses
          .map((a) => a.id == address.id ? address : a)
          .toList();
      await _firestore.collection('users').doc(uid).update({
        'savedAddresses': updatedAddresses.map((a) => a.toMap()).toList(),
      });
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSavedAddress(
      String uid, String addressId) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      final user = UserModel.fromFirestore(doc);
      final updatedAddresses =
          user.savedAddresses.where((a) => a.id != addressId).toList();
      await _firestore.collection('users').doc(uid).update({
        'savedAddresses': updatedAddresses.map((a) => a.toMap()).toList(),
      });
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}

