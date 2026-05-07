import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../models/spent_model.dart';
import '../data/firebase_service.dart';
import '../services/local_storage_service.dart';
import '../services/sync_service.dart';
import '../repository/spent_repository.dart';
import '../services/app_logger.dart';
import '../widgets/spent_form_dialog.dart';
import '../widgets/spent_tile.dart';

class SpentPage extends StatefulWidget {
  const SpentPage({super.key});

  @override
  State<SpentPage> createState() => _SpentPageState();
}

class _SpentPageState extends State<SpentPage> with WidgetsBindingObserver {
  late final SpentRepository _repository;

  bool _isLoading = true;
  String? _errorMessage;
  bool _isOnline = true;
  int _refreshKey = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeServices();
    _setupConnectivityListener();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Sincronizar cuando la app se pausa (usuario presiona home, cambia de app, etc.)
    if (state == AppLifecycleState.paused && _isOnline) {
      _autoSyncPendingExpenses();
    }

    // También sincronizar cuando la app se reanuda
    if (state == AppLifecycleState.resumed && _isOnline) {
      _autoSyncPendingExpenses();
    }
  }

  void _initializeServices() {
    final firebaseService = FirebaseService();
    final localStorageService = LocalStorageService();
    final syncService = SyncService(
      firebaseService,
      localStorageService,
      Connectivity(),
    );

    _repository = SpentRepository(
      localStorageService: localStorageService,
      firebaseService: firebaseService,
      syncService: syncService,
    );

    _loadInitialData();
  }

  Future<void> _setupConnectivityListener() async {
    final connectivity = Connectivity();

    // Verificar estado inicial de conectividad
    final initialResult = await connectivity.checkConnectivity();
    setState(() {
      _isOnline = !initialResult.contains(ConnectivityResult.none);
    });

    // Si hay conexión inicial, intentar sincronizar
    if (_isOnline) {
      _autoSyncPendingExpenses();
    }

    // Escuchar cambios de conectividad
    connectivity.onConnectivityChanged.listen((result) {
      final wasOffline = !_isOnline;
      final isNowOnline = !result.contains(ConnectivityResult.none);

      setState(() {
        _isOnline = isNowOnline;
      });

      // Si acaba de recuperar conexión, sincronizar automáticamente
      if (wasOffline && isNowOnline) {
        _autoSyncPendingExpenses();
      }
    });
  }

  Future<void> _loadInitialData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      AppLogger.info('Inicializando datos de gastos');
      await _repository.loadInitialData();

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      AppLogger.error('Error en carga inicial', error: e);
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error cargando datos: $e';
      });
    }
  }

  Future<void> _autoSyncPendingExpenses() async {
    try {
      AppLogger.info('Sincronizando gastos pendientes');
      await _repository.syncPendingExpenses();
      
      if (mounted) {
        setState(() {
          _refreshKey++;
        });
        
        final pendingExpenses = await _repository.getPendingExpenses();
        if (pendingExpenses.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✓ Datos sincronizados'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      AppLogger.warning('Error en sincronización automática: $e');
    }
  }

  Future<void> _openCreateDialog() async {
    final result = await showDialog<SpentFormResult>(
      context: context,
      builder: (_) => const SpentFormDialog(),
    );

    if (result == null) {
      return;
    }

    try {
      AppLogger.info('Creando nuevo gasto: ${result.title}');
      
      await _repository.createExpense(
        name: result.title,
        amount: double.tryParse(result.amount) ?? 0,
        status: false,
      );

      if (mounted) {
        setState(() => _refreshKey++);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Gasto creado')),
        );
      }
    } catch (e) {
      AppLogger.error('Error creando gasto', error: e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _toggleExpenseStatus(SpentModel expense) async {
    try {
      AppLogger.info('Cambiando estado del gasto: ${expense.id}');
      await _repository.toggleExpenseStatus(expense);

      if (mounted) {
        setState(() => _refreshKey++);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Estado actualizado')),
        );
      }
    } catch (e) {
      AppLogger.error('Error al cambiar estado', error: e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _deleteExpense(String id) async {
    try {
      AppLogger.info('Eliminando gasto: $id');
      await _repository.deleteExpense(id);

      if (mounted) {
        setState(() => _refreshKey++);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✓ Gasto eliminado')),
        );
      }
    } catch (e) {
      AppLogger.error('Error eliminando gasto', error: e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Control de Gastos')),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Control de Gastos')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_errorMessage!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadInitialData,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Gastos'),
        elevation: 0,
        actions: [
          if (!_isOnline)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Tooltip(
                message: 'Sin conexión a internet',
                child: Row(
                  children: [
                    const Icon(Icons.cloud_off, color: Colors.orange),
                    const SizedBox(width: 8),
                    const Text('Offline', style: TextStyle(color: Colors.orange)),
                  ],
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.sync),
              tooltip: 'Sincronizar',
              onPressed: _autoSyncPendingExpenses,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateDialog,
        tooltip: 'Nuevo gasto',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<SpentModel>>(
        key: ValueKey(_refreshKey), // Forzar reconstrucción cuando se elimina
        future: _repository.getExpenses(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Error cargando gastos'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final expenses = snapshot.data ?? [];

          if (expenses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inbox, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No hay gastos registrados'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _openCreateDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Crear primer gasto'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _autoSyncPendingExpenses,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: expenses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final expense = expenses[index];
                return GestureDetector(
                  onLongPress: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) => ListView(
                        shrinkWrap: true,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.edit),
                            title: const Text('Cambiar estado'),
                            onTap: () {
                              Navigator.pop(context);
                              _toggleExpenseStatus(expense);
                            },
                          ),
                          if (expense.id != null)
                            ListTile(
                              leading: const Icon(Icons.delete, color: Colors.red),
                              title: const Text('Eliminar', style: TextStyle(color: Colors.red)),
                              onTap: () {
                                Navigator.pop(context);
                                _deleteExpense(expense.id!);
                              },
                            ),
                        ],
                      ),
                    );
                  },
                  child: SpentTile(
                    spent: expense,
                    onToggle: () => _toggleExpenseStatus(expense),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}