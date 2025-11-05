// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'Views/home_view.dart';
import 'models/transaction.dart';
import 'repositories/transaction_repository.dart';
import 'viewmodels/transaction_viewmodel.dart';
import 'viewmodels/dashboard_viewmodel.dart';
import 'utils/hive_boxes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(TransactionModelAdapter());

  final transactionsBox = await Hive.openBox<TransactionModel>(HiveBoxes.transactions);

  runApp(MyApp(
    transactionsBox: transactionsBox,
  ));
}

class MyApp extends StatelessWidget {
  final Box transactionsBox;

  const MyApp({
    super.key,
    required this.transactionsBox,
  });

  @override
  Widget build(BuildContext context) {
    final transactionRepo = TransactionRepository(transactionsBox);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TransactionViewModel(repository: transactionRepo),
        ),
        ChangeNotifierProvider(
          create: (ctx) => DashboardViewModel(
            getTransactions: () => ctx.read<TransactionViewModel>().transactions,
          ),
        ),
        // ✅ PreferencesViewModel removed
      ],
      child: MaterialApp(
        title: 'ExpenseWise',
        theme: ThemeData(useMaterial3: true),
        home: const HomeView(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
