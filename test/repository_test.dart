import 'dart:io';

import 'package:bcrypt/bcrypt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder_app/application.dart';
import 'package:job_finder_app/application_repository.dart';
import 'package:job_finder_app/category_repository.dart';
import 'package:job_finder_app/db_helper.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/job.dart';
import 'package:job_finder_app/job_repository.dart';
import 'package:job_finder_app/member.dart';
import 'package:job_finder_app/member_repository.dart';
import 'package:job_finder_app/notification_repository.dart';
import 'package:job_finder_app/role_repository.dart';
import 'package:job_finder_app/saved_job.dart';
import 'package:job_finder_app/saved_job_repository.dart';
import 'package:job_finder_app/sub_category_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('job_finder_test_');
    await DbHelper.instance.setDatabasePathForTest(
      '${tempDir.path}${Platform.pathSeparator}test.db',
    );
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('Seeded roles, categories, subcategories, members with BCrypt, and jobs',
      () async {
    final roles = await RoleRepository.getRoles();
    expect(roles.map((r) => r.name).toList(), ['candidate', 'employer', 'admin']);

    final cats = await CategoryRepository.getCategories();
    expect(cats.length, 5);

    final subs = await SubCategoryRepository.getSubCategoriesByCategory(1);
    expect(subs.length, 4);

    final admin = await MemberRepository.getMemberByEmail('admin@jobfinder.vn');
    expect(admin, isNotNull);
    expect(admin!.roleName, 'admin');
    expect(BCrypt.checkpw('123456', admin.password), isTrue);
    expect(BCrypt.checkpw('wrong', admin.password), isFalse);

    final approved = await JobRepository.getApprovedJobs();
    expect(approved.length, 10);

    final pending = await JobRepository.getAllJobs(statusId: 1);
    expect(pending.length, 3);
  });

  test('Parameterized job search and filters work without SQL injection',
      () async {
    final flutterJobs =
        await JobRepository.searchApprovedJobs(keyword: 'Flutter');
    expect(flutterJobs.length, 2);

    final remoteJobs =
        await JobRepository.searchApprovedJobs(jobType: 'Remote');
    expect(remoteJobs.length, 1);
    expect(remoteJobs.first.title, contains('AI'));

    final subFiltered =
        await JobRepository.searchApprovedJobs(subCategoryIds: [1, 2]);
    expect(subFiltered.length, 3);

    // SQL injection attempt should be safely treated as literal search text
    final injected = await JobRepository.searchApprovedJobs(
      keyword: "' OR '1'='1",
    );
    expect(injected, isEmpty);
  });

  test('Employer posts job -> Admin approves -> Candidate saves & applies -> Employer reviews',
      () async {
    final newJob = Job(
      subCategoryId: 1,
      employerId: 'emp_fpt_01',
      statusId: 1,
      title: 'Senior Dart Engineer',
      companyName: 'FPT Software',
      imageUrl: 'fpt.png',
      location: 'Hà Nội',
      jobType: 'Full-time',
      salaryMin: 30,
      salaryMax: 45,
      experience: '3 năm',
      level: 'Senior',
      description: 'Xây dựng hệ thống mobile quy mô lớn.',
      requirements: 'Thành thạo Dart và Flutter.',
      benefits: 'Thưởng tháng 13.',
      deadline: '2026-12-31',
    );

    final jobId = await JobRepository.add(newJob);
    expect(jobId, greaterThan(0));

    // Not visible in approved jobs until admin approves
    var approvedBefore =
        await JobRepository.searchApprovedJobs(keyword: 'Senior Dart Engineer');
    expect(approvedBefore, isEmpty);

    // Admin approves
    await JobRepository.updateStatus(jobId, 2);
    var approvedAfter =
        await JobRepository.searchApprovedJobs(keyword: 'Senior Dart Engineer');
    expect(approvedAfter.length, 1);

    // Candidate saves and applies
    await SavedJobRepository.add(SavedJob(memberId: 'cand_001', jobId: jobId));
    expect(await SavedJobRepository.isSaved('cand_001', jobId), isTrue);

    final appId = await ApplicationRepository.add(
      Application(
        jobId: jobId,
        candidateId: 'cand_001',
        statusId: 1,
        cvSummary: '3 năm Flutter/Dart',
        coverLetter: 'Rất mong được hợp tác.',
      ),
    );
    expect(appId, greaterThan(0));
    expect(await ApplicationRepository.hasApplied(jobId, 'cand_001'), isTrue);

    // Employer updates application to Interview with note
    await ApplicationRepository.updateStatus(
      appId,
      3,
      employerNote: 'Phỏng vấn 9h sáng mai',
    );
    final empApps = await ApplicationRepository.getByEmployer(
      'emp_fpt_01',
      jobId: jobId,
    );
    expect(empApps.length, 1);
    expect(empApps.first.statusId, 3);
    expect(empApps.first.employerNote, 'Phỏng vấn 9h sáng mai');
  });

  test('Member registration and admin stats aggregation', () async {
    final role = await RoleRepository.getRoleByName('candidate');
    expect(role, isNotNull);

    final m = Member(
      id: Helper.randomString(32),
      roleId: role!.id,
      roleName: role.name,
      email: 'new_candidate@test.vn',
      password: BCrypt.hashpw('secret123', BCrypt.gensalt()),
      givenName: 'Hùng',
      surname: 'Phạm',
    );
    final ret = await MemberRepository.add(m);
    expect(ret, greaterThan(0));

    final memberStats = await MemberRepository.countByRole();
    expect(memberStats['candidate'], 3);
    expect(memberStats['employer'], 2);
    expect(memberStats['admin'], 1);

    final jobStats = await JobRepository.getStatusStats();
    expect(jobStats['Approved'], 10);
    expect(jobStats['Pending'], 3);
    expect(jobStats['Closed'], 1);

    final appStats = await ApplicationRepository.getStatusStats();
    expect(appStats['Interview'], 1);
    expect(appStats['Accepted'], 1);
  });

  test('Password update, role change, member search, salary filter & sort work',
      () async {
    final cand = await MemberRepository.getMemberByEmail('ungvien@gmail.com');
    expect(cand, isNotNull);

    // Đổi / đặt lại mật khẩu bằng BCrypt
    final String newHash = BCrypt.hashpw('newpass999', BCrypt.gensalt());
    final int pwRet = await MemberRepository.updatePassword(cand!.id, newHash);
    expect(pwRet, 1);

    final updatedCand =
        await MemberRepository.getMemberByEmail('ungvien@gmail.com');
    expect(BCrypt.checkpw('newpass999', updatedCand!.password), isTrue);
    expect(BCrypt.checkpw('123456', updatedCand.password), isFalse);

    // Tìm kiếm & phân quyền thành viên
    final employers = await MemberRepository.searchMembers(roleName: 'employer');
    expect(employers.length, 2);
    final fptSearch = await MemberRepository.searchMembers(keyword: 'FPT');
    expect(fptSearch.length, 1);

    await MemberRepository.updateRole(cand.id, 2);
    final roleChanged = await MemberRepository.getMemberById(cand.id);
    expect(roleChanged!.roleName, 'employer');

    // Lọc lương tối thiểu & sắp xếp giảm dần
    final highSalaryJobs = await JobRepository.searchApprovedJobs(
      minSalary: 25,
      sortBy: 'salary_desc',
    );
    expect(highSalaryJobs, isNotEmpty);
    for (int i = 0; i < highSalaryJobs.length - 1; i++) {
      expect(
        highSalaryJobs[i].salaryMax >= highSalaryJobs[i + 1].salaryMax,
        isTrue,
      );
    }

    // Sửa nội dung CV khi ứng tuyển còn ở trạng thái Đã nộp
    final apps = await ApplicationRepository.getByCandidate('cand_001');
    final submitted = apps.where((a) => a.statusId == 1).toList();
    expect(submitted, isNotEmpty);
    await ApplicationRepository.updateCandidateContent(
      submitted.first.id!,
      'CV đã cập nhật kỹ năng mới',
      'Thư ứng tuyển bổ sung',
    );
    final appsAfter = await ApplicationRepository.getByCandidate('cand_001');
    expect(
      appsAfter.firstWhere((a) => a.id == submitted.first.id).cvSummary,
      'CV đã cập nhật kỹ năng mới',
    );

    // Ứng viên phản hồi lời mời phỏng vấn -> chuyển trạng thái sang Đã xác nhận PV (6) và gửi thông báo tới NTD + Admin
    final interviewApp = appsAfter.firstWhere((a) => a.statusId == 3);
    final int respRet = await ApplicationRepository.respondAsCandidate(
      interviewApp,
      responseText: 'Đồng ý tham gia phỏng vấn',
      newStatusId: 6,
      notifType: 'response_accept',
      notifTitle: 'Ứng viên đồng ý tham gia phỏng vấn',
    );
    expect(respRet, 1);
    final fetchedApp =
        await ApplicationRepository.getCandidateApplicationForJob(
      interviewApp.jobId,
      'cand_001',
    );
    expect(fetchedApp?.candidateResponse, 'Đồng ý tham gia phỏng vấn');
    expect(fetchedApp?.statusId, 6);

    final empNotifs = await NotificationRepository.getByRecipient('emp_fpt_01');
    expect(
      empNotifs.any((n) => n.title == 'Ứng viên đồng ý tham gia phỏng vấn'),
      isTrue,
    );
    final adminNotifs =
        await NotificationRepository.getByRecipient('admin_001');
    expect(
      adminNotifs.any((n) => n.title == 'Ứng viên đồng ý tham gia phỏng vấn'),
      isTrue,
    );
    expect(await NotificationRepository.countUnread('emp_fpt_01'), greaterThan(0));
    await NotificationRepository.markAllAsRead('emp_fpt_01');
    expect(await NotificationRepository.countUnread('emp_fpt_01'), 0);
  });
}
