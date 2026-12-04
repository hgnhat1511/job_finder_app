import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder_app/db_helper.dart';
import 'package:job_finder_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
  throw TestFailure('Timed out waiting for $finder');
}

void main() {
  late Directory tempDir;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('job_finder_widget_');
    await DbHelper.instance.setDatabasePathForTest(
      '${tempDir.path}${Platform.pathSeparator}widget_test.db',
    );
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets('HomePage loads seeded jobs, filters by keyword, and opens detail',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await DbHelper.instance.database;
    });

    await tester.pumpWidget(const MainApp());
    await pumpUntilFound(tester, find.text('Tìm thấy 10 việc làm đang tuyển'));

    expect(find.text('Tuyển Dụng & Việc Làm'), findsOneWidget);
    expect(
      find.text('Chuyên viên Tuyển dụng IT (IT Recruiter)'),
      findsOneWidget,
    );

    // Tìm kiếm theo từ khóa Flutter
    await tester.enterText(find.byType(TextField).first, 'Flutter');
    await pumpUntilFound(tester, find.text('Tìm thấy 2 việc làm đang tuyển'));
    expect(
      find.text('Lập trình viên Flutter (Middle/Senior)'),
      findsOneWidget,
    );

    // Mở trang chi tiết việc làm
    await tester.tap(find.text('Chi tiết').first);
    await pumpUntilFound(tester, find.text('Đăng nhập để ứng tuyển'));

    expect(find.text('Chi tiết việc làm'), findsOneWidget);
    expect(find.text('Mô tả công việc'), findsOneWidget);
  });

  testWidgets('Login as Admin via demo chip, inspect Dashboard, and approve job',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await DbHelper.instance.database;
    });

    await tester.pumpWidget(const MainApp());
    await pumpUntilFound(tester, find.text('Tìm thấy 10 việc làm đang tuyển'));

    await tester.tap(find.text('Đăng nhập'));
    await pumpUntilFound(tester, find.text('Đăng nhập tài khoản'));

    await tester.ensureVisible(find.text('Admin'));
    await tester.pump();
    await tester.tap(find.text('Admin'));
    await tester.pump();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await pumpUntilFound(tester, find.text('Đăng tin'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Quản trị viên'), findsAtLeastNWidgets(1));

    // Mở drawer vào trang Thống kê & Quản trị
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thống kê & Quản trị'));
    await pumpUntilFound(tester, find.text('Tổng thành viên'));

    expect(find.text('Tin tuyển dụng'), findsOneWidget);
    expect(find.text('Lượt ứng tuyển'), findsOneWidget);

    // Vào trang duyệt tin và duyệt 1 tin đang chờ
    await tester.tap(find.text('Duyệt tin (3 chờ)'));
    await pumpUntilFound(tester, find.text('Frontend ReactJS / NextJS Developer'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Duyệt tin').first);
    await pumpUntilFound(tester, find.textContaining('Đã duyệt tin'));
    expect(find.text('Trợ lý Vận hành Dự án (PMO)'), findsNothing);

    // Mở Quản lý thành viên & Vai trò từ Admin Dashboard
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quản lý thành viên'));
    await pumpUntilFound(tester, find.text('admin@jobfinder.vn'));
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vai trò hệ thống'));
    await pumpUntilFound(tester, find.textContaining('candidate'));
  });

  testWidgets('Login as Candidate, save job, and submit application',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await DbHelper.instance.database;
    });

    await tester.pumpWidget(const MainApp());
    await pumpUntilFound(tester, find.text('Tìm thấy 10 việc làm đang tuyển'));

    await tester.tap(find.text('Đăng nhập'));
    await pumpUntilFound(tester, find.text('Đăng nhập tài khoản'));

    await tester.ensureVisible(find.text('Ứng viên'));
    await tester.pump();
    await tester.tap(find.text('Ứng viên'));
    await tester.pump();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await pumpUntilFound(tester, find.textContaining('Ứng viên'));
    await tester.pumpAndSettle();

    // Mở chi tiết một việc chưa ứng tuyển (vd QA Automation Engineer)
    await tester.enterText(find.byType(TextField).first, 'QA Automation');
    await pumpUntilFound(tester, find.text('Tìm thấy 1 việc làm đang tuyển'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chi tiết').first);
    await pumpUntilFound(tester, find.text('Ứng tuyển ngay'));

    await tester.tap(find.text('Ứng tuyển ngay'));
    await pumpUntilFound(tester, find.text('Gửi hồ sơ'));

    await tester.tap(find.text('Gửi hồ sơ'));
    await pumpUntilFound(tester, find.text('Xem hồ sơ đã nộp'));
  });

  testWidgets('Login as Employer and post a new job',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await DbHelper.instance.database;
    });

    await tester.pumpWidget(const MainApp());
    await pumpUntilFound(tester, find.text('Tìm thấy 10 việc làm đang tuyển'));

    await tester.tap(find.text('Đăng nhập'));
    await pumpUntilFound(tester, find.text('Đăng nhập tài khoản'));

    await tester.ensureVisible(find.text('Nhà tuyển dụng (FPT)'));
    await tester.pump();
    await tester.tap(find.text('Nhà tuyển dụng (FPT)'));
    await tester.pump();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await pumpUntilFound(tester, find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await pumpUntilFound(tester, find.text('Tiêu đề vị trí tuyển dụng *'));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tiêu đề vị trí tuyển dụng *'),
      'Tech Lead Flutter',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mô tả công việc *'),
      'Dẫn dắt đội ngũ phát triển ứng dụng di động.',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Yêu cầu ứng viên *'),
      'Trên 4 năm kinh nghiệm Mobile.',
    );

    final submitBtn = find.widgetWithText(ElevatedButton, 'Đăng tin');
    await tester.ensureVisible(submitBtn);
    await tester.pump();
    await tester.tap(submitBtn);
    await pumpUntilFound(tester, find.text('Tìm thấy 10 việc làm đang tuyển'));
  });

  testWidgets('Phone viewport renders Register, Profile, Saved, MyApplications, Employer & Admin pages cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await DbHelper.instance.database;
    });

    await tester.pumpWidget(const MainApp());
    await pumpUntilFound(tester, find.text('Tìm thấy 10 việc làm đang tuyển'));

    // Đăng ký tài khoản mới
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng ký tài khoản'));
    await pumpUntilFound(tester, find.text('Loại tài khoản'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email *'),
      'mobile_user@test.vn',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mật khẩu (tối thiểu 6 ký tự) *'),
      '123456',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Họ *'),
      'Nguyễn',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tên *'),
      'Văn A',
    );
    final regBtn = find.widgetWithText(ElevatedButton, 'Đăng ký');
    await tester.ensureVisible(regBtn);
    await tester.pump();
    await tester.tap(regBtn);
    await pumpUntilFound(tester, find.text('Đăng nhập'));
    await tester.pumpAndSettle();

    // Đăng nhập Ứng viên mẫu (có sẵn việc đã lưu & lịch sử ứng tuyển)
    await tester.tap(find.text('Đăng nhập').first);
    await pumpUntilFound(tester, find.text('Đăng nhập tài khoản'));
    await tester.ensureVisible(find.text('Ứng viên'));
    await tester.pump();
    await tester.tap(find.text('Ứng viên'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await pumpUntilFound(tester, find.textContaining('Ứng viên'));
    await tester.pumpAndSettle();

    // Kiểm tra Hồ sơ cá nhân, Việc đã lưu, Lịch sử ứng tuyển
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hồ sơ cá nhân'));
    await pumpUntilFound(tester, find.text('Cập nhật thông tin hồ sơ'));
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Việc làm đã lưu'));
    await pumpUntilFound(tester, find.text('Thực tập sinh Mobile Flutter'));
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lịch sử ứng tuyển'));
    await pumpUntilFound(tester, find.text('Lập trình viên Flutter (Middle/Senior)'));
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    // Đăng xuất và đăng nhập Employer để kiểm tra Tin tuyển dụng & Ứng viên nhận được
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng xuất'));
    await pumpUntilFound(tester, find.text('Đăng nhập'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đăng nhập').first);
    await pumpUntilFound(tester, find.text('Đăng nhập tài khoản'));
    await tester.ensureVisible(find.text('Nhà tuyển dụng (FPT)'));
    await tester.pump();
    await tester.tap(find.text('Nhà tuyển dụng (FPT)'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await pumpUntilFound(tester, find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tin tuyển dụng của tôi'));
    await pumpUntilFound(tester, find.text('Trợ lý Vận hành Dự án (PMO)'));
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hồ sơ ứng tuyển nhận được'));
    await pumpUntilFound(tester, find.text('Cập nhật trạng thái'));
  });
}
