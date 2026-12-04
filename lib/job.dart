class Job {
  final int? id;
  final int subCategoryId;
  final String? subCategoryName;
  final int? categoryId;
  final String? categoryName;
  final String employerId;
  final int statusId;
  final String? statusName;
  final String title;
  final String companyName;
  final String imageUrl;
  final String location;
  final String jobType;
  final double salaryMin;
  final double salaryMax;
  final String? experience;
  final String? level;
  final String description;
  final String requirements;
  final String? benefits;
  final String deadline;
  final String? createdAt;
  final int? applicantCount;

  Job({
    this.id,
    required this.subCategoryId,
    this.subCategoryName,
    this.categoryId,
    this.categoryName,
    required this.employerId,
    required this.statusId,
    this.statusName,
    required this.title,
    required this.companyName,
    required this.imageUrl,
    required this.location,
    required this.jobType,
    required this.salaryMin,
    required this.salaryMax,
    this.experience,
    this.level,
    required this.description,
    required this.requirements,
    this.benefits,
    required this.deadline,
    this.createdAt,
    this.applicantCount,
  });

  factory Job.fromMap(Map<String, dynamic> map) {
    return Job(
      id: map['id'] as int?,
      subCategoryId: map['subCategoryId'] as int,
      subCategoryName: map.containsKey('subCategoryName')
          ? map['subCategoryName'] as String?
          : null,
      categoryId:
          map.containsKey('categoryId') ? map['categoryId'] as int? : null,
      categoryName: map.containsKey('categoryName')
          ? map['categoryName'] as String?
          : null,
      employerId: map['employerId'] as String,
      statusId: map['statusId'] as int,
      statusName:
          map.containsKey('statusName') ? map['statusName'] as String? : null,
      title: map['title'] as String,
      companyName: map['companyName'] as String,
      imageUrl: map['imageUrl'] as String,
      location: map['location'] as String,
      jobType: map['jobType'] as String,
      salaryMin: (map['salaryMin'] as num).toDouble(),
      salaryMax: (map['salaryMax'] as num).toDouble(),
      experience: map['experience'] as String?,
      level: map['level'] as String?,
      description: map['description'] as String,
      requirements: map['requirements'] as String,
      benefits: map['benefits'] as String?,
      deadline: map['deadline'] as String,
      createdAt: map['createdAt'] as String?,
      applicantCount: map.containsKey('applicantCount')
          ? (map['applicantCount'] as num?)?.toInt()
          : null,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'subCategoryId': subCategoryId,
      'employerId': employerId,
      'statusId': statusId,
      'title': title,
      'companyName': companyName,
      'imageUrl': imageUrl,
      'location': location,
      'jobType': jobType,
      'salaryMin': salaryMin,
      'salaryMax': salaryMax,
      'experience': experience,
      'level': level,
      'description': description,
      'requirements': requirements,
      'benefits': benefits,
      'deadline': deadline,
    };
  }
}
