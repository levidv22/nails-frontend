import 'package:flutter/material.dart';
import 'package:nailuxe/routing/app_router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Nailuxe",
      debugShowCheckedModeBanner: false,
      //theme: ThemeData(
      //primaryColor: AppColors.primary,
      //scaffoldBackgroundColor: AppColors.background,
      //appBarTheme: AppBarTheme(
      //backgroundColor: AppColors.primary,
      //titleTextStyle: AppTextStyles.brandName.copyWith(color: Colors.white),
      //),
      //),
      //supportedLocales: const [Locale('es', 'ES'), Locale('en', 'US')],
      initialRoute: '/splash',
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
