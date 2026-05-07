import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/spent_model.dart';

class FirebaseService {
  // Referencia central a la colección de gastos
  final CollectionReference _db = FirebaseFirestore.instance.collection('control_gastos');

  // CREATE: Guardar un gasto nuevo
  Future<String> addGasto(SpentModel gasto) async {
    final docRef = await _db.add(gasto.toFirestore());
    return docRef.id;
  }

  // READ: Obtener todos los gastos en tiempo real
  Stream<List<SpentModel>> getGastos() {
    return _db.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return SpentModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // UPDATE: Actualizar datos de un gasto existente
  Future<void> updateGasto(SpentModel gasto) async {
    if (gasto.id != null) {
      await _db.doc(gasto.id!).update(gasto.toFirestore());
    }
  }

  // DELETE: Eliminar un gasto
  Future<void> deleteGasto(String id) async {
    await _db.doc(id).delete();
  }

  // SEARCH: Buscar por nombre/descripción (sensible a mayúsculas)
  Stream<List<SpentModel>> buscarGasto(String nombre) {
    return _db
        .where('name', isGreaterThanOrEqualTo: nombre)
        .where('name', isLessThanOrEqualTo: '$nombre\uf8ff')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => SpentModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // Obtener gastos por estado
  Stream<List<SpentModel>> getGastosPorEstado(String estado) {
    return _db
        .where('status', isEqualTo: estado)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => SpentModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }
}