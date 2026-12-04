class ApplicationStatus {
  final int id;
  final String name;

  ApplicationStatus({required this.id, required this.name});

  factory ApplicationStatus.fromMap(Map<String, dynamic> map) {
    return ApplicationStatus(
      id: map['id'] as int,
      name: map['name'] as String,
    );
  }
}
