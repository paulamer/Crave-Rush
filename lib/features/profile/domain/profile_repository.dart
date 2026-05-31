import 'package:dartz/dartz.dart';
import '../../../core/errors/failure.dart';
import '../../auth/domain/user_model.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserModel>> getUserProfile(String uid);

  Future<Either<Failure, void>> updateUserProfile({
    required String uid,
    required String name,
    required String phone,
    String? photoUrl,
  });

  Future<Either<Failure, String>> uploadAvatar(String uid, String filePath);

  Future<Either<Failure, void>> addSavedAddress(String uid, AddressModel address);

  Future<Either<Failure, void>> updateSavedAddress(String uid, AddressModel address);

  Future<Either<Failure, void>> deleteSavedAddress(String uid, String addressId);
}

