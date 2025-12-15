import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/medication.dart';

abstract class MedicationRepository {
  Future<List<Medication>> getMedications();
  Future<Medication> addMedication(Medication medication);
  Future<void> removeMedication(String id);
  Future<void> updateMedication(Medication medication);
}

class InMemoryMedicationRepository implements MedicationRepository {
  final List<Medication> _medications = [];

  @override
  Future<List<Medication>> getMedications() async {
    return List.unmodifiable(_medications);
  }

  @override
  Future<Medication> addMedication(Medication medication) async {
    _medications.add(medication);
    return medication;
  }

  @override
  Future<void> removeMedication(String id) async {
    _medications.removeWhere((m) => m.id == id);
  }

  @override
  Future<void> updateMedication(Medication medication) async {
    final index = _medications.indexWhere((m) => m.id == medication.id);
    if (index != -1) {
      _medications[index] = medication;
    }
  }
}

class ApiMedicationRepository implements MedicationRepository {
  final String baseUrl;

  ApiMedicationRepository({required this.baseUrl});

  @override
  Future<List<Medication>> getMedications() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/medications'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Medication.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load medications');
      }
    } catch (e) {
      print('Error loading medications: $e');
      return [];
    }
  }

  @override
  Future<Medication> addMedication(Medication medication) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/medications'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(medication.toJson()),
      );
      if (response.statusCode == 200) {
        return Medication.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to add medication');
      }
    } catch (e) {
      print('Error adding medication: $e');
      throw e;
    }
  }

  @override
  Future<void> removeMedication(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/medications/$id'));
      if (response.statusCode != 200) {
        throw Exception('Failed to delete medication');
      }
    } catch (e) {
      print('Error deleting medication: $e');
      throw e;
    }
  }

  @override
  Future<void> updateMedication(Medication medication) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/medications/${medication.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(medication.toJson()),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update medication');
      }
    } catch (e) {
      print('Error updating medication: $e');
      throw e;
    }
  }
}
