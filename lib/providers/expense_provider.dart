import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/expense.dart';
import '../services/hive_service.dart';

final expenseProvider = NotifierProvider<ExpenseNotifier, List<Expense>>(ExpenseNotifier.new);

class ExpenseNotifier extends Notifier<List<Expense>> {
  @override
  List<Expense> build() {
    final box = hiveService.getExpenseBox();
    return box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  void _reload() {
    final box = hiveService.getExpenseBox();
    state = box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addExpense({
    required String title,
    required double amount,
    required DateTime date,
    required String category,
  }) async {
    final newExpense = Expense(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      date: date,
      category: category,
    );
    await hiveService.getExpenseBox().put(newExpense.id, newExpense);
    _reload();
  }

  Future<void> updateExpense(Expense updatedExpense) async {
    await hiveService.getExpenseBox().put(updatedExpense.id, updatedExpense);
    _reload();
  }

  Future<void> deleteExpense(String id) async {
    await hiveService.getExpenseBox().delete(id);
    _reload();
  }
}
