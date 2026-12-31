import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app/constants/app_constants.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'bindings/app_binding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox<dynamic>(AppConstants.hiveBox);
  runApp(const ABCWorldApp());
}

class ABCWorldApp extends StatelessWidget {
  const ABCWorldApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialBinding: AppBinding(),
      // Splash/onboarding আপাতত off (Rakib 2026-12-31): সরাসরি Home।
      initialRoute: AppRoutes.home,
      getPages: AppPages.pages,
    );
  }
}
