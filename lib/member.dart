class Member {
  final String id;
  final int roleId;
  final String? roleName;
  final String email;
  final String password;
  final String givenName;
  final String surname;
  final String? phone;
  final String? companyName;
  final String? headline;
  final String? skills;
  final String? bio;
  final String? createdAt;

  Member({
    required this.id,
    required this.roleId,
    required this.roleName,
    required this.email,
    required this.password,
    required this.givenName,
    required this.surname,
    this.phone,
    this.companyName,
    this.headline,
    this.skills,
    this.bio,
    this.createdAt,
  });

  String get fullName => '$surname $givenName'.trim();

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'] as String,
      roleId: map['roleId'] as int,
      roleName: map.containsKey('roleName') ? map['roleName'] as String? : null,
      email: map['email'] as String,
      password: map['password'] as String,
      givenName: map['givenName'] as String,
      surname: map['surname'] as String,
      phone: map['phone'] as String?,
      companyName: map['companyName'] as String?,
      headline: map['headline'] as String?,
      skills: map['skills'] as String?,
      bio: map['bio'] as String?,
      createdAt: map['createdAt'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'roleId': roleId,
      'email': email,
      'password': password,
      'givenName': givenName,
      'surname': surname,
      'phone': phone,
      'companyName': companyName,
      'headline': headline,
      'skills': skills,
      'bio': bio,
    };
  }
}
