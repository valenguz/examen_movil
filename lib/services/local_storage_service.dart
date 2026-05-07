// ============================
// local_storage_service.dart
// ============================

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/spent_model.dart';

class LocalStorageService {

  static const String _expensesKey =
      'expenses';

  Future<SharedPreferences>
      _getPrefs() async {

    return await SharedPreferences
        .getInstance();
  }

  // SAVE

  Future<void> saveExpenseLocally(
    SpentModel expense,
  ) async {

    final prefs = await _getPrefs();

    final expenses =
        await getExpensesLocally();

    final existingIndex =
        expenses.indexWhere(
      (e) => e.id == expense.id,
    );

    if (existingIndex >= 0) {

      expenses[existingIndex] =
          expense;

    } else {

      expenses.add(expense);
    }

    final expensesJson =
        expenses.map(
      (e) => _expenseToJson(e),
    ).toList();

    await prefs.setString(
      _expensesKey,
      jsonEncode(expensesJson),
    );
  }

  // GET

  Future<List<SpentModel>>
      getExpensesLocally() async {

    final prefs = await _getPrefs();

    final expensesJson =
        prefs.getString(
      _expensesKey,
    );

    if (expensesJson == null) {
      return [];
    }

    final expensesData =
        jsonDecode(expensesJson) as List;

    return expensesData.map(
      (data) {

        return _expenseFromJson(data);
      },
    ).toList();
  }

  // DELETE

  Future<void> deleteExpenseLocally(
    String id,
  ) async {

    final prefs = await _getPrefs();

    final expenses =
        await getExpensesLocally();

    expenses.removeWhere(
      (expense) =>
          expense.id == id,
    );

    final expensesJson =
        expenses.map(
      (e) => _expenseToJson(e),
    ).toList();

    await prefs.setString(
      _expensesKey,
      jsonEncode(expensesJson),
    );
  }

  // PENDING

  Future<List<SpentModel>>
      getPendingSyncExpenses() async {

    final expenses =
        await getExpensesLocally();

    return expenses.where(
      (expense) =>
          expense.pendingSync,
    ).toList();
  }

  // MARK SYNCED

  Future<void> markExpenseAsSynced(
    String id,
  ) async {

    final expenses =
        await getExpensesLocally();

    final index =
        expenses.indexWhere(
      (e) => e.id == id,
    );

    if (index >= 0) {

      final updatedExpense =
          expenses[index].copyWith(
        pendingSync: false,
      );

      await saveExpenseLocally(
        updatedExpense,
      );
    }
  }

  // JSON

  Map<String, dynamic>
      _expenseToJson(
    SpentModel expense,
  ) {

    return {
      'id': expense.id,
      'name': expense.name,
      'amount': expense.amount,
      'date': expense.date
          .toIso8601String(),
      'status': expense.status,
      'pendingSync':
          expense.pendingSync,
    };
  }

  SpentModel _expenseFromJson(
    Map<String, dynamic> data,
  ) {

    return SpentModel(
      id: data['id'],
      name: data['name'],
      amount: data['amount'],
      date: DateTime.parse(
        data['date'],
      ),
      status: data['status'],
      pendingSync:
          data['pendingSync'] ??
              false,
    );
  }
}