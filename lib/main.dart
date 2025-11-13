import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/user/login_screen.dart';
import 'screens/user/register_screen.dart';
import 'screens/user/home_screen.dart';
import 'screens/user/franchise_catalog_screen.dart';
import 'screens/user/profile_screen.dart';
import 'screens/moderator/login_screen.dart' as moderator;
import 'screens/moderator/franchise_catalog_screen.dart' as moderator;
import 'providers/auth_provider.dart';
import 'providers/franchise_provider.dart';
import 'providers/application_provider.dart';
import 'providers/user_franchise_provider.dart';
import 'providers/user_application_provider.dart';
import 'providers/calculation_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key}); // Добавлен ключ

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => FranchiseProvider()),
        ChangeNotifierProvider(create: (_) => ApplicationProvider()),
        ChangeNotifierProvider(create: (_) => UserFranchiseProvider()),
        ChangeNotifierProvider(create: (_) => UserApplicationProvider()),
        ChangeNotifierProvider(create: (_) => CalculationProvider()),
      ],
      child: MaterialApp(
        title: 'Franchise Platform',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const AuthWrapper(),
        routes: {
          // Пользовательские маршруты
          '/user/login': (context) => LoginScreen(),
          '/user/register': (context) => RegisterScreen(),
          '/user/home': (context) => UserHomeScreen(),
          '/user/catalog': (context) => UserFranchiseCatalogScreen(),
          '/user/profile': (context) => ProfileScreen(),

          // Модераторские маршруты
          '/moderator/login': (context) => moderator.ModeratorLoginScreen(),
          '/moderator/catalog': (context) => moderator.FranchiseCatalogScreen(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key}); // Добавлен ключ

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    if (authProvider.isAuthenticated) {
      if (authProvider.user?.role == 'MODERATOR') {
        return moderator.FranchiseCatalogScreen();
      } else {
        return UserHomeScreen();
      }
    } else {
      // Показываем экран выбора роли или сразу пользовательский логин
      return LoginScreen();
    }
  }
}