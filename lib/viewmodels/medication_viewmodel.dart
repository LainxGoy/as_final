import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/medication_repository.dart';
import '../models/medication.dart';
import '../services/notification_service.dart';

class MedicationViewModel extends ChangeNotifier {
  final MedicationRepository _repository;
  List<Medication> _medications = [];

  MedicationViewModel(this._repository) {
    _loadMedications();
  }

  List<Medication> get medications => _medications;

  Future<void> _loadMedications() async {
    _medications = await _repository.getMedications();
    notifyListeners();
  }

  Future<void> addMedication(String name, DateTime time) async {
    final newMedication = Medication(
      id: const Uuid().v4(),
      name: name,
      scheduleTime: time,
    );
    
    try {
        await _repository.addMedication(newMedication);
        
        // Schedule notification
        NotificationService().scheduleNotification(
        id: newMedication.id.hashCode,
        title: '💊 Hora de tu medicamento',
        body: '¡Hola! Es momento de tomar $name. ¡Cuídate! ✨',
        scheduledTime: time,
        );

        await _loadMedications();
    } catch (e) {
        print("Error adding medication: $e");
    }
  }

  Future<void> updateMedicationDetails(String id, String name, DateTime time) async {
    try {
        final existing = _medications.firstWhere((m) => m.id == id);
        // Create updated copy
        final updated = Medication(
            id: id,
            name: name,
            scheduleTime: time,
            isTaken: existing.isTaken, // Keep status
        );
        
        await _repository.updateMedication(updated);
        
        // Re-schedule notification
        // Cancel old one just in case ID hash collision (unlikely but safe)
        // or effectively overwrite it since ID is same.
        NotificationService().scheduleNotification(
            id: id.hashCode,
            title: '💊 Hora de tu medicamento',
            body: '¡Hola! Es momento de tomar $name. ¡Cuídate! ✨',
            scheduledTime: time,
        );

        await _loadMedications();
    } catch (e) {
        print("Error updating medication: $e");
        rethrow;
    }
  }

  Future<void> toggleTaken(String id) async {
    try {
        final medication = _medications.firstWhere((m) => m.id == id);
        // Optimistic update
        medication.isTaken = !medication.isTaken;
        notifyListeners();

        await _repository.updateMedication(medication);
    } catch (e) {
        // Revert on error
        final medication = _medications.firstWhere((m) => m.id == id);
        medication.isTaken = !medication.isTaken;
        notifyListeners();
        print("Error toggling taken: $e");
    }
  }

  Future<void> deleteMedication(String id) async {
    try {
        await _repository.removeMedication(id);
        NotificationService().cancelNotification(id.hashCode);
        await _loadMedications();
    } catch (e) {
        print("Error deleting medication: $e");
    }
  }
}
