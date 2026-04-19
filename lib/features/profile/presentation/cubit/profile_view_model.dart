import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:por2/Home_Screen.dart';
import 'package:por2/core/app_errors.dart';
import 'package:por2/domain/entities/response/user.dart';
import 'package:por2/domain/use_case/get_profile_use_case.dart';
import 'package:por2/domain/use_case/update_profile_use_case.dart';
import 'package:por2/features/profile/presentation/cubit/profile_states.dart';
import 'package:por2/shared_preferences/shared_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

@injectable
class ProfileViewModel extends Cubit<ProfileStates> {
  final GetProfileUseCase getProfileUseCase;
  final UpdateProfileUseCase updateProfileUseCase;

  ProfileViewModel({
    required this.getProfileUseCase,
    required this.updateProfileUseCase,
  }) : super(ProfileInitialState());

  Future<void> getProfile() async {
    emit(ProfileLoadingState());

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? "";
      if (token.isEmpty) {
        emit(ProfileErrorState(message: 'يرجى تسجيل الدخول أولاً'));
        return;
      }

      final user = await getProfileUseCase.invoke('Bearer $token');
      await _cacheUserPrefs(user);
      emit(ProfileSuccessState(user: user));
    } on AppErrors catch (e) {
      emit(ProfileErrorState(message: e.errorMessage));
    } on DioException catch (e) {
      final message = (e.error is AppErrors)
          ? (e.error as AppErrors).errorMessage
          : (e.message ?? 'حدث خطأ في الاتصال بالخادم');
      emit(ProfileErrorState(message: message));
    } catch (e) {
      emit(ProfileErrorState(message: 'حدث خطأ غير متوقع'));
    }
  }

  Future<void> updateProfile(String newName) async {
    emit(ProfileUpdateLoadingState());
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? "";
      if (token.isEmpty) {
        emit(ProfileUpdateErrorState(message: 'يرجى تسجيل الدخول أولاً'));
        return;
      }

      final user = await updateProfileUseCase.invoke('Bearer $token', newName);
      await _cacheUserPrefs(user);
      emit(ProfileUpdateSuccessState(user: user));
    } on AppErrors catch (e) {
      emit(ProfileUpdateErrorState(message: e.errorMessage));
    } on DioException catch (e) {
      final message = (e.error is AppErrors)
          ? (e.error as AppErrors).errorMessage
          : (e.message ?? 'حدث خطأ في الاتصال بالخادم');
      emit(ProfileUpdateErrorState(message: message));
    } catch (e) {
      emit(ProfileUpdateErrorState(message: 'حدث خطأ غير متوقع'));
    }
  }

  Future<void> logout() async {
    await SharedPreferencesUtils.deleteToken(key: 'token');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('userName');
    await prefs.remove('userEmail');
    await prefs.remove('imageBase64');
    await prefs.remove('profilePicUrl');
    emit(ProfileInitialState());
  }

  Future<void> _cacheUserPrefs(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final name = user.name;
    if (name != null && name.isNotEmpty) {
      await prefs.setString('userName', name);
    }
    final email = user.email;
    if (email != null && email.isNotEmpty) {
      await prefs.setString('userEmail', email);
    }
    final pic = user.profilePic;
    if (pic != null && pic.isNotEmpty) {
      await prefs.setString('profilePicUrl', pic);
    } else {
      await prefs.remove('profilePicUrl');
    }
  }
}
