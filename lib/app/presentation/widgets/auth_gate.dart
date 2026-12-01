import 'package:expense_manager/app/presentation/routes/navigation/main_navigation_shell.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../pages/auth_page.dart';
import 'app_lock_gate.dart';

class AuthGate extends GetView<AuthController> {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.isAuthenticated) {
        return const AuthPage();
      }
      return const AppLockGate(child: MainNavigationShell());
    });
  }
}
