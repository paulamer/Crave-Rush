import 'package:flutter/foundation.dart';
import '../domain/profile_repository.dart';
import '../../auth/domain/user_model.dart';

enum ProfileStatus { initial, loading, loaded, error }

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repository;

  ProfileStatus _status = ProfileStatus.initial;
  UserModel? _userProfile;
  String? _errorMessage;

  ProfileProvider({required ProfileRepository repository})
      : _repository = repository;

  ProfileStatus get status => _status;
  UserModel? get userProfile => _userProfile;
  String? get errorMessage => _errorMessage;

  Future<void> loadProfile(String uid) async {
    _status = ProfileStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getUserProfile(uid);
    result.fold(
      (failure) {
        _status = ProfileStatus.error;
        _errorMessage = failure.message;
      },
      (user) {
        _userProfile = user;
        _status = ProfileStatus.loaded;
      },
    );
    notifyListeners();
  }

  Future<bool> updateProfile({
    required String uid,
    required String name,
    required String phone,
    String? photoUrl,
  }) async {
    _status = ProfileStatus.loading;
    notifyListeners();

    final result = await _repository.updateUserProfile(
      uid: uid,
      name: name,
      phone: phone,
      photoUrl: photoUrl,
    );
    return result.fold(
      (failure) {
        _status = ProfileStatus.error;
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        _userProfile = _userProfile?.copyWith(
          name: name,
          phone: phone,
          photoUrl: photoUrl ?? _userProfile!.photoUrl,
        );
        _status = ProfileStatus.loaded;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> uploadAvatar(String uid, String filePath) async {
    _status = ProfileStatus.loading;
    notifyListeners();

    final result = await _repository.uploadAvatar(uid, filePath);
    return result.fold(
      (failure) {
        _status = ProfileStatus.error;
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (url) {
        _userProfile = _userProfile?.copyWith(photoUrl: url);
        _status = ProfileStatus.loaded;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> addAddress(String uid, AddressModel address) async {
    final result = await _repository.addSavedAddress(uid, address);
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        loadProfile(uid);
        return true;
      },
    );
  }

  Future<bool> updateAddress(String uid, AddressModel address) async {
    final result = await _repository.updateSavedAddress(uid, address);
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        loadProfile(uid);
        return true;
      },
    );
  }

  Future<bool> deleteAddress(String uid, String addressId) async {
    final result = await _repository.deleteSavedAddress(uid, addressId);
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        loadProfile(uid);
        return true;
      },
    );
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

