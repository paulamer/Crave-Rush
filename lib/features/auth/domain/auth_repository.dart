import 'package:dartz/dartz.dart';
import '../../../core/errors/failure.dart';
import 'user_model.dart';

abstract class AuthRepository {
  Stream<UserModel?> get authStateChanges;

  Future<Either<Failure, UserModel>> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserModel>> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  Future<Either<Failure, UserModel>> signInWithGoogle();

  Future<Either<Failure, void>> signOut();

  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  Future<Either<Failure, UserModel?>> getCurrentUser();
}

