import 'package:cloud_firestore/cloud_firestore.dart';

class SpentModel {
  final String? id;
  final String name;
  final double amount;
  final DateTime date;
  final bool status;
  final bool pendingSync;

  SpentModel({
    this.id,
    required this.name,
    required this.amount,
    required this.date,
    required this.status,
    required this.pendingSync,
  });

  // Constructor para crear un gasto desde Firestore
  factory SpentModel.fromFirestore(Map<String, dynamic> data, String id) {
    return SpentModel(
      id: id,
      name: data['name'] ?? '',
      amount: (data['amount'] ?? 0.0).toDouble(),
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? false,
      pendingSync: false, // Los datos de Firestore están sincronizados
    );
  }

  // Método para convertir a Map para Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'status': status,
      'pendingSync': pendingSync,
    };
  }

  // Método copyWith para actualizar campos
  SpentModel copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? date,
    bool? status,
    bool? pendingSync,
  }) {
    return SpentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      status: status ?? this.status,
      pendingSync: pendingSync ?? this.pendingSync,
    );
  }

  // Validación básica
  bool get isValid {
    return name.isNotEmpty && amount > 0;
  }
}
