class Application {
  final int? id;
  final int jobId;
  final String? jobTitle;
  final String? companyName;
  final String? location;
  final String? jobImageUrl;
  final String candidateId;
  final String? candidateName;
  final String? candidateEmail;
  final String? candidatePhone;
  final String? candidateSkills;
  final int statusId;
  final String? statusName;
  final String cvSummary;
  final String? coverLetter;
  final String? employerNote;
  final String? candidateResponse;
  final String? appliedAt;

  Application({
    this.id,
    required this.jobId,
    this.jobTitle,
    this.companyName,
    this.location,
    this.jobImageUrl,
    required this.candidateId,
    this.candidateName,
    this.candidateEmail,
    this.candidatePhone,
    this.candidateSkills,
    required this.statusId,
    this.statusName,
    required this.cvSummary,
    this.coverLetter,
    this.employerNote,
    this.candidateResponse,
    this.appliedAt,
  });

  factory Application.fromMap(Map<String, dynamic> map) {
    return Application(
      id: map['id'] as int?,
      jobId: map['jobId'] as int,
      jobTitle: map.containsKey('jobTitle') ? map['jobTitle'] as String? : null,
      companyName:
          map.containsKey('companyName') ? map['companyName'] as String? : null,
      location: map.containsKey('location') ? map['location'] as String? : null,
      jobImageUrl:
          map.containsKey('jobImageUrl') ? map['jobImageUrl'] as String? : null,
      candidateId: map['candidateId'] as String,
      candidateName: map.containsKey('candidateName')
          ? map['candidateName'] as String?
          : null,
      candidateEmail: map.containsKey('candidateEmail')
          ? map['candidateEmail'] as String?
          : null,
      candidatePhone: map.containsKey('candidatePhone')
          ? map['candidatePhone'] as String?
          : null,
      candidateSkills: map.containsKey('candidateSkills')
          ? map['candidateSkills'] as String?
          : null,
      statusId: map['statusId'] as int,
      statusName:
          map.containsKey('statusName') ? map['statusName'] as String? : null,
      cvSummary: map['cvSummary'] as String,
      coverLetter: map['coverLetter'] as String?,
      employerNote: map['employerNote'] as String?,
      candidateResponse: map.containsKey('candidateResponse')
          ? map['candidateResponse'] as String?
          : null,
      appliedAt: map['appliedAt'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'jobId': jobId,
      'candidateId': candidateId,
      'statusId': statusId,
      'cvSummary': cvSummary,
      'coverLetter': coverLetter,
      'employerNote': employerNote,
      'candidateResponse': candidateResponse,
    };
  }
}
