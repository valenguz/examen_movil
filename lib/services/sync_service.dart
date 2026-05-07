import 'package:connectivity_plus/connectivity_plus.dart';

import '../models/spent_model.dart';
import '../data/firebase_service.dart';
import 'local_storage_service.dart';

class SyncService {

  final FirebaseService _firebaseService;

  final LocalStorageService _localStorageService;

  final Connectivity _connectivity;

  SyncService(
    this._firebaseService,
    this._localStorageService,
    this._connectivity,
  );

  // ============================
  // FIREBASE -> LOCAL
  // ============================

  Future<void> syncFirebaseToLocal() async {

    final firebaseExpenses =
        await _firebaseService
            .getGastos()
            .first;

    for (final expense in firebaseExpenses) {

      await _localStorageService
          .saveExpenseLocally(
        expense.copyWith(
          pendingSync: false,
        ),
      );
    }
  }

  // ============================
  // LOCAL -> FIREBASE
  // ============================

  Future<void> syncPendingExpenses() async {

    final connectivityResult =
        await _connectivity
            .checkConnectivity();

    final isOnline =
        !connectivityResult.contains(
      ConnectivityResult.none,
    );

    if (!isOnline) return;

    final pendingExpenses =
        await _localStorageService
            .getPendingSyncExpenses();

    for (final expense
        in pendingExpenses) {

      // CREAR O ACTUALIZAR
      final firebaseId = await _firebaseService
          .addGasto(expense);

      // ACTUALIZAR LOCAL CON ID DE FIREBASE Y MARCAR COMO SINCRONIZADO
      final syncedExpense = expense.copyWith(
        id: firebaseId,
        pendingSync: false,
      );
      await _localStorageService.saveExpenseLocally(syncedExpense);
    }
  }

  // ============================
  // CREATE
  // ============================

  Future<void> createExpense(
    SpentModel expense,
  ) async {

    await _localStorageService
        .saveExpenseLocally(
      expense,
    );

    await syncPendingExpenses();
  }

  // ============================
  // UPDATE
  // ============================

  Future<void> updateExpense(
    SpentModel expense,
  ) async {

    await _localStorageService
        .saveExpenseLocally(
      expense,
    );

    await syncPendingExpenses();
  }

  // ============================
  // DELETE
  // ============================

  Future<void> deleteExpense(
    String id,
  ) async {

    await _localStorageService
        .deleteExpenseLocally(id);

    await _firebaseService
        .deleteGasto(id);
  }
}