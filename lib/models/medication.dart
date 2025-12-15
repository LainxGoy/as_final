class Medication {
  final String id;
  final String name;
  final DateTime scheduleTime;
  bool isTaken;

  Medication({
    required this.id,
    required this.name,
    required this.scheduleTime,
    this.isTaken = false,
  });
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'scheduleTime': scheduleTime.toIso8601String(),
      'taken': isTaken,
    };
  }

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? 'Sin nombre',
      scheduleTime: DateTime.tryParse(json['scheduleTime'] ?? '') ?? DateTime.now(),
      isTaken: json['isTaken'] ?? json['taken'] ?? false,
    );
  }
}
