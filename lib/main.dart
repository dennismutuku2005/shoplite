import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoplite/providers/auth_provider.dart';
import 'package:shoplite/providers/shop_provider.dart';
import 'package:shoplite/screens/auth/login_screen.dart';
import 'package:shoplite/screens/auth/register_screen.dart';
import 'package:shoplite/screens/dashboard/dashboard_screen.dart';
import 'package:shoplite/screens/splash_screen.dart';
import 'package:shoplite/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ShopProvider()),
      ],
      child: const ShopLiteApp(),
    ),
  );
}

class ShopLiteApp extends StatelessWidget {
  const ShopLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopLite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const RootHandler(),
    );
  }
}

class RootHandler extends StatelessWidget {
  const RootHandler({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isLoading) {
          return const SplashScreen();
        }

        if (auth.config == null) {
          return const RegisterScreen();
        }

        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        return const DashboardScreen();
      },
    );
  }
}
