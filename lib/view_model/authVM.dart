
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quick_link/res/colors/appColors.dart';
import 'package:quick_link/utils/Utils.dart';

import '../repository/authRepository.dart';
import '../repository/sharedprefRepo.dart';

class AuthViewModel extends GetxController{
  final sFormKey = GlobalKey<FormState>();
  final lFormKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final nameController = TextEditingController();
  final nameFocusNode = FocusNode();
  final emailFocusNode = FocusNode();
  final passwordFocusNode = FocusNode();
  final confirmPasswordFocusNode = FocusNode();
  RxBool isPasswordVisible = true.obs;
  RxBool isLoading = false.obs;
  String? uid;

  final _repo = AuthRepository();
  final _spRepo=SharedPrefRepo();

  void signup() async {
    if (sFormKey.currentState!.validate()) {
      isLoading.value = true;
      _repo.signup(emailController.text, passwordController.text, nameController.text).then((value) {
        uid=value;
        Utils.toast("userCreated".tr,AppColors.positiveGreen);
        isLoading.value = false;
        clearController();
        Get.offAndToNamed('/homeScreen');
        _spRepo.saveuid(uid!);


      }).catchError((error) {
        Utils.handleException(error);
        isLoading.value = false;
      });
    }
  }
  void login() async {
    if (lFormKey.currentState!.validate()) {
      isLoading.value = true;
      _repo.login(emailController.text, passwordController.text).then((value) {
        uid=value;
        Utils.toast("loginSuccess".tr,AppColors.positiveGreen);
        isLoading.value = false;
        clearController();
        Get.offAndToNamed('/homeScreen');
        _spRepo.saveuid(uid!);

      }).catchError((error) {
        Utils.handleException(error);
        isLoading.value = false;
      });

    }
  }
  void clearController() {
    nameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
  }

  void logout() async {
    _repo.logout();
    Get.offAllNamed('/loginScreen');
    _spRepo.logout();
  }
  void isLoggedIn() async {
    uid=await _spRepo.getuid();
    if(uid!=null){
      Get.offAllNamed('/homeScreen');
    }
    else{
      Get.offAllNamed('/loginScreen');
    }
  }

}