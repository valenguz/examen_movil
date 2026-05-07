import '../data/firebase_service.dart';
import '../models/spent_model.dart';
import '../services/local_storage_service.dart';
import '../services/sync_service.dart';
import '../services/app_logger.dart';
import 'package:uuid/uuid.dart';

/// Repositorio centralizado que implementa el patrón offline-first
/// Primero guarda los gastos localmente, luego sincroniza con Firebase
class SpentRepository {
  final LocalStorageService _localStorageService;
  final FirebaseService _firebaseService;
  final SyncService _syncService;

  SpentRepository({
    required LocalStorageService localStorageService,
    required FirebaseService firebaseService,
    required SyncService syncService,
  })  : _localStorageService = localStorageService,   
        _firebaseService = firebaseService,
        _syncService = syncService;

  /// Carga los datos iniciales: primero locales, luego sincroniza con remoto
  Future<void> loadInitialData() async {
    AppLogger.info('Cargando datos iniciales');

    // Cargar datos locales primero
    await _localStorageService.getExpensesLocally();
    AppLogger.debug('Datos locales cargados');

    // Sincronizar con remoto
    await refreshFromRemote();
    await syncPendingExpenses();
  }

  /// Obtiene todos los gastos del almacenamiento local
  Future<List<SpentModel>> getExpenses() async {
    AppLogger.debug('Obteniendo gastos desde almacenamiento local');
    return await _localStorageService.getExpensesLocally();
  }

  /// Crea un nuevo gasto: primero localmente, luego sincroniza
  /// El gasto se guarda localmente inmediatamente
  /// La sincronización sucede en segundo plano
  Future<void> createExpense({
    required String name,
    required double amount,
    required bool status,
  }) async {
    AppLogger.info('Intentando crear gasto localmente');

    final localExpense = SpentModel(
      id: const Uuid().v4(),
      name: name,
      amount: amount,
      date: DateTime.now(),
      status: status,
      pendingSync: true,
    );

    // 1. Guardar localmente primero (offline-first)
    try {
      await _localStorageService.saveExpenseLocally(localExpense);
      AppLogger.success('Gasto creado localmente: $name');
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error guardando gasto localmente',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }

    // 2. Intentar sincronizar en segundo plano
    try {
      await _syncService.syncPendingExpenses();
      AppLogger.info('Gasto sincronizado con Firebase');
    } catch (error, stackTrace) {
      AppLogger.warning(
        'El gasto quedó guardado localmente, pero pendiente de sincronización',
      );
      AppLogger.error(
        'Error sincronizando nuevo gasto con Firebase',
        error: error,
        stackTrace: stackTrace,
      );
      // No relanzar el error - el gasto está guardado localmente
    }
  }

  /// Cambia el estado de un gasto: primero localmente, luego sincroniza
  Future<void> toggleExpenseStatus(SpentModel expense) async {
    if (expense.id == null) {
      AppLogger.warning('No se puede cambiar estado de un gasto sin id');
      return;
    }

    AppLogger.info('Cambiando estado local del gasto: ${expense.id}');
    final newStatus = !expense.status;
    final updatedExpense = expense.copyWith(
      status: newStatus,
      pendingSync: true,
    );

    // 1. Actualizar localmente primero (offline-first)
    try {
      await _localStorageService.saveExpenseLocally(updatedExpense);
      AppLogger.info('Cambio de estado guardado localmente');
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error actualizando gasto localmente',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }

    // 2. Intentar sincronizar en segundo plano
    try {
      await _syncService.syncPendingExpenses();
      AppLogger.success('Cambio de estado sincronizado con Firebase');
    } catch (error, stackTrace) {
      AppLogger.warning(
        'El cambio quedó guardado localmente, pero pendiente de sincronización',
      );
      AppLogger.error(
        'Error sincronizando cambio de estado con Firebase',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Elimina un gasto: primero localmente, luego sincroniza
  Future<void> deleteExpense(String id) async {
    AppLogger.info('Eliminando gasto: $id');

    // 1. Eliminar localmente primero (offline-first)
    try {
      // Aquí necesitaríamos un método deleteExpenseLocally
      // Por ahora, marcamos como pendiente de sincronización
      await _syncService.deleteExpense(id);
      AppLogger.success('Gasto eliminado localmente');
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error eliminando gasto localmente',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Obtiene gastos pendientes de sincronización
  Future<List<SpentModel>> getPendingExpenses() async {
    AppLogger.debug('Obteniendo gastos pendientes de sincronización');
    return await _localStorageService.getPendingSyncExpenses();
  }

  /// Sincroniza todos los gastos pendientes con Firebase
  Future<void> syncPendingExpenses() async {
    AppLogger.info('Sincronizando gastos pendientes');

    final pendingExpenses = await _localStorageService.getPendingSyncExpenses();
    AppLogger.info('Gastos pendientes: ${pendingExpenses.length}');

    for (final expense in pendingExpenses) {
      try {
        await _syncService.syncPendingExpenses();
        AppLogger.success('Gasto sincronizado: ${expense.id}');
      } catch (error, stackTrace) {
        AppLogger.error(
          'Error sincronizando gasto: ${expense.id}',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  /// Obtiene los gastos más recientes desde Firebase
  /// y los guarda en el almacenamiento local
  Future<void> refreshFromRemote() async {
    AppLogger.info('Refrescando gastos desde Firebase');

    try {
      await _syncService.syncFirebaseToLocal();
      AppLogger.success('Refresco desde Firebase completado');
    } catch (error, stackTrace) {
      AppLogger.error(
        'Error obteniendo gastos desde Firebase',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}