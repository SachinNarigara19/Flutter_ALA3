import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';

class HiveService {
  static const String expenseBoxName = 'expenses';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ExpenseAdapter());
    await Hive.openBox<Expense>(expenseBoxName);
  }

  Box<Expense> getExpenseBox() {
    return Hive.box<Expense>(expenseBoxName);
  }
}

final hiveService = HiveService();
