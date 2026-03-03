import 'package:finance_tracker_app/screens/budgets/budget_list_screen.dart';
import 'package:finance_tracker_app/screens/categories/category_list_screen.dart';
import 'package:finance_tracker_app/screens/reports/report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/transactions/transaction_list_screen.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finance Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/budgets': (context) => const BudgetListScreen(),
        '/categories': (context) => const CategoryListScreen(),
        '/reports': (context) => const ReportScreen(),
        '/transactions': (context) {
          final accountId =
              ModalRoute.of(context)!.settings.arguments as String;
          return TransactionListScreen(accountId: accountId);
        },
      },
    );
  }
}
