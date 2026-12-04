class SavedJob {
  final int? id;
  final String memberId;
  final int jobId;
  final String? jobTitle;
  final String? companyName;
  final String? location;
  final double? salaryMin;
  final double? salaryMax;
  final String? jobType;
  final String? imageUrl;
  final String? createdAt;

  SavedJob({
    this.id,
    required this.memberId,
    required this.jobId,
    this.jobTitle,
    this.companyName,
    this.location,
    this.salaryMin,
    this.salaryMax,
    this.jobType,
    this.imageUrl,
    this.createdAt,
  });

  factory SavedJob.fromMap(Map<String, dynamic> map) {
    return SavedJob(
      id: map['id'] as int?,
      memberId: map['memberId'] as String,
      jobId: map['jobId'] as int,
      jobTitle: map.containsKey('jobTitle') ? map['jobTitle'] as String? : null,
      companyName:
          map.containsKey('companyName') ? map['companyName'] as String? : null,
      location: map.containsKey('location') ? map['location'] as String? : null,
      salaryMin: map.containsKey('salaryMin')
          ? (map['salaryMin'] as num?)?.toDouble()
          : null,
      salaryMax: map.containsKey('salaryMax')
          ? (map['salaryMax'] as num?)?.toDouble()
          : null,
      jobType: map.containsKey('jobType') ? map['jobType'] as String? : null,
      imageUrl: map.containsKey('imageUrl') ? map['imageUrl'] as String? : null,
      createdAt: map['createdAt'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'memberId': memberId,
      'jobId': jobId,
    };
  }
}
