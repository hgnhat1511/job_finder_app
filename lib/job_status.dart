class JobStatus {
  final int id;
  final String name;

  JobStatus({required this.id, required this.name});

  factory JobStatus.fromMap(Map<String, dynamic> map) {
    return JobStatus(
      id: map['id'] as int,
      name: map['name'] as String,
    );
  }
}
