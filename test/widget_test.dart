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
    await tester.ensureVisible(
      find.text('Thực tập sinh Mobile Flutter'),
    );
    await tester.pump();
    expect(
      find.text('Thực tập sinh Mobile Flutter'),
      findsOneWidget,
    );

    // Mở trang chi tiết việc làm
    final detailBtn = find.text('Chi tiết').first;
    await tester.ensureVisible(detailBtn);
    await tester.pump();
    await tester.tap(detailBtn);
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
    await pumpUntilFound(tester, find.textContaining('• Ứng viên'));
    await tester.pumpAndSettle();

    // Mở chi tiết một việc chưa ứng tuyển (vd QA Automation Engineer)
    await tester.enterText(find.byType(TextField).first, 'QA Automation');
    await pumpUntilFound(tester, find.text('Tìm thấy 1 việc làm đang tuyển'));
    await tester.pumpAndSettle();

    final qaDetail = find.text('Chi tiết').first;
    await tester.ensureVisible(qaDetail);
    await tester.pump();
    await tester.tap(qaDetail);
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
      find.widgetWithText(TextFormField, 'Xác nhận mật khẩu *'),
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
    await pumpUntilFound(tester, find.textContaining('• Ứng viên'));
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

  testWidgets('Forgot password OTP flow resets password and logs in',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await DbHelper.instance.database;
    });

    await tester.pumpWidget(const MainApp());
    await pumpUntilFound(tester, find.text('Tìm thấy 10 việc làm đang tuyển'));

    await tester.tap(find.text('Đăng nhập'));
    await pumpUntilFound(tester, find.text('Quên mật khẩu?'));

    await tester.tap(find.text('Quên mật khẩu?'));
    await pumpUntilFound(tester, find.text('Khôi phục mật khẩu'));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email đã đăng ký *'),
      'ungvien@gmail.com',
    );
    await tester.tap(find.text('Gửi mã xác thực OTP'));
    await pumpUntilFound(
      tester,
      find.textContaining('Mã OTP mô phỏng gửi tới'),
    );

    // Đọc mã OTP 6 chữ số được hiển thị trên banner mô phỏng Email
    final otpWidget = tester
        .widgetList<SelectableText>(find.byType(SelectableText))
        .firstWhere((w) => RegExp(r'^\d{6}$').hasMatch(w.data ?? ''));
    final String otp = otpWidget.data!;

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mã OTP (6 chữ số) *'),
      otp,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mật khẩu mới (tối thiểu 6 ký tự) *'),
      '654321',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Xác nhận mật khẩu mới *'),
      '654321',
    );

    final resetBtn = find.widgetWithText(ElevatedButton, 'Đặt lại mật khẩu');
    await tester.ensureVisible(resetBtn);
    await tester.pump();
    await tester.tap(resetBtn);
    await pumpUntilFound(tester, find.text('Đăng nhập tài khoản'));
    await tester.pumpAndSettle();

    // Đăng nhập bằng mật khẩu mới vừa đặt lại
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mật khẩu'),
      '654321',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await pumpUntilFound(tester, find.textContaining('Ứng viên'));
  });

  testWidgets('Candidate responds to Interview invitation on MyApplicationsPage and JobDetailPage',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await DbHelper.instance.database;
    });

    await tester.pumpWidget(const MainApp());
    await pumpUntilFound(tester, find.text('Tìm thấy 10 việc làm đang tuyển'));

    await tester.tap(find.text('Đăng nhập').first);
    await pumpUntilFound(tester, find.text('Đăng nhập tài khoản'));
    await tester.ensureVisible(find.text('Ứng viên'));
    await tester.pump();
    await tester.tap(find.text('Ứng viên'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await pumpUntilFound(tester, find.textContaining('• Ứng viên'));
    await tester.pumpAndSettle();

    // Vào Lịch sử ứng tuyển -> thấy nút Đồng ý tham gia / Đề xuất đổi lịch / Từ chối
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lịch sử ứng tuyển'));
    await pumpUntilFound(tester, find.text('Đồng ý tham gia'));

    final acceptBtn = find.text('Đồng ý tham gia');
    await tester.ensureVisible(acceptBtn);
    await tester.pump();
    await tester.tap(acceptBtn);
    await pumpUntilFound(tester, find.text('Xác nhận tham gia phỏng vấn'));

    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Đồng ý tham gia').last,
    );
    await pumpUntilFound(
      tester,
      find.text('Phản hồi của bạn: Đồng ý tham gia phỏng vấn'),
    );
    await tester.pumpAndSettle();

    // Sau khi Đồng ý, trạng thái chuyển sang Đã xác nhận PV và các lựa chọn còn lại bị khóa
    expect(find.text('Đã xác nhận PV'), findsWidgets);
    expect(
      find.text(
        'Đã chốt phản hồi và cập nhật trạng thái — các lựa chọn khác đã được khóa.',
      ),
      findsOneWidget,
    );
    final ElevatedButton acceptAfter = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Đồng ý tham gia'),
    );
    final OutlinedButton rescheduleAfter = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Đề xuất đổi lịch'),
    );
    final TextButton declineAfter = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Từ chối'),
    );
    expect(acceptAfter.onPressed, isNull);
    expect(rescheduleAfter.onPressed, isNull);
    expect(declineAfter.onPressed, isNull);

    // Bấm Xem tin trên tin đã xác nhận PV -> kiểm tra JobDetailPage cũng đồng bộ trạng thái & khóa lựa chọn
    final viewJobButtons = find.text('Xem tin');
    await tester.ensureVisible(viewJobButtons.last);
    await tester.pump();
    await tester.tap(viewJobButtons.last);
    await pumpUntilFound(
      tester,
      find.text('Trạng thái hồ sơ ứng tuyển của bạn'),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Phản hồi của bạn: Đồng ý tham gia phỏng vấn'),
      findsOneWidget,
    );
    expect(find.text('Đã xác nhận PV'), findsOneWidget);
    expect(
      find.text(
        'Đã chốt phản hồi và cập nhật trạng thái — các lựa chọn khác đã được khóa.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'Decline interview dialog closes cleanly, moves status to Rejected, locks options, and notifies Employer',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      final db = await DbHelper.instance.database;
      await db.update(
        'application',
        {'statusId': 3, 'candidateResponse': null},
        where: 'id = ?',
        whereArgs: [1],
      );
    });

    await tester.pumpWidget(const MainApp());
    await pumpUntilFound(tester, find.text('Tìm thấy 10 việc làm đang tuyển'));

    await tester.tap(find.text('Đăng nhập').first);
    await pumpUntilFound(tester, find.text('Đăng nhập tài khoản'));
    await tester.ensureVisible(find.text('Ứng viên'));
    await tester.pump();
    await tester.tap(find.text('Ứng viên'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await pumpUntilFound(tester, find.textContaining('• Ứng viên'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lịch sử ứng tuyển'));
    await pumpUntilFound(tester, find.text('Đồng ý tham gia'));
    await tester.pumpAndSettle();

    // Kiểm tra bấm Từ chối -> Hủy -> bấm lại Từ chối -> Xác nhận từ chối
    final declineBtn = find.widgetWithText(TextButton, 'Từ chối');
    await tester.ensureVisible(declineBtn);
    await tester.pumpAndSettle();
    await tester.tap(declineBtn);
    await pumpUntilFound(tester, find.text('Từ chối lời mời phỏng vấn'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Hủy'));
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(find.text('Từ chối lời mời phỏng vấn'), findsNothing);

    await tester.tap(declineBtn);
    await pumpUntilFound(tester, find.text('Từ chối lời mời phỏng vấn'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Lý do từ chối (tùy chọn)'),
      'Bận lịch công tác',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Xác nhận từ chối'));
    await pumpUntilFound(
      tester,
      find.text('Phản hồi của bạn: Từ chối tham gia phỏng vấn: Bận lịch công tác'),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Đã chốt phản hồi và cập nhật trạng thái — các lựa chọn khác đã được khóa.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Đồng ý tham gia'),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Đề xuất đổi lịch'),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextButton>(
            find.widgetWithText(TextButton, 'Từ chối'),
          )
          .onPressed,
      isNull,
    );

    // Kiểm tra Nhà tuyển dụng FPT nhận được thông báo từ chối trên màn hình Thông báo
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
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
    await pumpUntilFound(tester, find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await pumpUntilFound(
      tester,
      find.text('Ứng viên từ chối tham gia phỏng vấn'),
    );
    expect(find.textContaining('Bận lịch công tác'), findsWidgets);

    await tester.tap(find.text('Ứng viên từ chối tham gia phỏng vấn').first);
    await pumpUntilFound(tester, find.textContaining('Ứng viên cho tin #'));
  });

  testWidgets('Employer quick-invites candidate to interview and sends notification',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await DbHelper.instance.database;
    });

    await tester.pumpWidget(const MainApp());
    await pumpUntilFound(tester, find.text('Tìm thấy 10 việc làm đang tuyển'));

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
    await tester.tap(find.text('Hồ sơ ứng tuyển nhận được'));
    await pumpUntilFound(tester, find.text('Mời phỏng vấn'));
    await tester.pumpAndSettle();

    final quickInviteBtn = find.widgetWithText(OutlinedButton, 'Mời phỏng vấn').first;
    await tester.ensureVisible(quickInviteBtn);
    await tester.pumpAndSettle();
    await tester.tap(quickInviteBtn);
    await pumpUntilFound(tester, find.text('Gửi lời mời'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Lịch hẹn & Hình thức phỏng vấn *'),
      'Phỏng vấn trực tiếp 10:00 sáng thứ Ba',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Gửi lời mời'));
    await pumpUntilFound(
      tester,
      find.textContaining('Phỏng vấn trực tiếp 10:00 sáng thứ Ba'),
    );
  });
}
