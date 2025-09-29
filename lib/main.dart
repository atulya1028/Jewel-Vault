import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:jewel_vault/profit_loss.dart';
import 'package:jewel_vault/register.dart';
import 'package:jewel_vault/sales.dart';
import 'package:jewel_vault/sales_chart.dart';
import 'add_stock.dart';
import 'auth_wrapper.dart';
import 'forgot_password.dart';
import 'home.dart';
import 'inventory.dart';
import 'login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const InventoryApp());
}

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventory Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
          iconTheme: IconThemeData(color: Colors.black),
        ),
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/add_stock': (context) => const AddStockScreen(),
        '/inventory': (context) => const InventoryScreen(),
        '/sales': (context) => const SalesScreen(),
        '/profit_loss': (context) => const ProfitLossScreen(),
        '/sales_chart': (context) => const SalesChartScreen(),
        '/forgot_password': (context) => const ForgotPasswordScreen(),
        '/edit_inventory': (context) => const AddStockScreen(),
      },
    );
  }
}