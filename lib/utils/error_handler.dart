import 'package:flutter/material.dart';
import '../constants/app_strings.dart';

class ErrorHandler {
  static void showError(BuildContext context, String? error) {
    if (error == null) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static String getErrorMessage(dynamic error) {
    if (error == null) return AppStrings.errorGeneric;
    
    final errorString = error.toString().toLowerCase();
    
    if (errorString.contains('network') || errorString.contains('connection')) {
      return AppStrings.errorNetwork;
    }
    
    if (errorString.contains('email') && errorString.contains('already')) {
      return AppStrings.errorEmailAlreadyExists;
    }
    
    if (errorString.contains('password') && errorString.contains('weak')) {
      return AppStrings.errorWeakPassword;
    }
    
    if (errorString.contains('user not found')) {
      return AppStrings.errorUserNotFound;
    }
    
    if (errorString.contains('wrong password') || errorString.contains('invalid password')) {
      return AppStrings.errorWrongPassword;
    }
    
    if (errorString.contains('invalid email')) {
      return AppStrings.errorInvalidEmail;
    }
    
    return AppStrings.errorGeneric;
  }
}
