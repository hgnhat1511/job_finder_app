import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:job_finder_app/admin_dashboard_page.dart';
import 'package:job_finder_app/admin_jobs_page.dart';
import 'package:job_finder_app/employer_applications_page.dart';
import 'package:job_finder_app/employer_jobs_page.dart';
import 'package:job_finder_app/forgot_password_page.dart';
import 'package:job_finder_app/home_page.dart';
import 'package:job_finder_app/job_detail_page.dart';
import 'package:job_finder_app/login_page.dart';
import 'package:job_finder_app/member_page.dart';
import 'package:job_finder_app/my_applications_page.dart';
import 'package:job_finder_app/notifications_page.dart';
import 'package:job_finder_app/post_job_page.dart';
import 'package:job_finder_app/profile_page.dart';
import 'package:job_finder_app/register_page.dart';
import 'package:job_finder_app/role_page.dart';
import 'package:job_finder_app/saved_jobs_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tuyển Dụng & Việc Làm',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1976D2)),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(title: 'Tuyển Dụng & Việc Làm'),
        '/login': (context) => const LoginPage(title: 'Đăng nhập'),
        '/register': (context) => const RegisterPage(title: 'Đăng ký'),
        '/forgot_password': (context) =>
            const ForgotPasswordPage(title: 'Quên mật khẩu'),
        '/profile': (context) => const ProfilePage(title: 'Hồ sơ cá nhân'),
        '/details': (context) => const JobDetailPage(title: 'Chi tiết việc làm'),
        '/post_job': (context) => const PostJobPage(title: 'Đăng tin tuyển dụng'),
        '/saved_jobs': (context) =>
            const SavedJobsPage(title: 'Việc làm đã lưu'),
        '/my_applications': (context) =>
            const MyApplicationsPage(title: 'Lịch sử ứng tuyển'),
        '/employer_jobs': (context) =>
            const EmployerJobsPage(title: 'Tin tuyển dụng của tôi'),
        '/employer_applications': (context) =>
            const EmployerApplicationsPage(title: 'Hồ sơ ứng tuyển'),
        '/admin_dashboard': (context) =>
            const AdminDashboardPage(title: 'Thống kê & Quản trị'),
        '/admin_jobs': (context) =>
            const AdminJobsPage(title: 'Kiểm duyệt tin tuyển dụng'),
        '/member': (context) => const MemberPage(title: 'Quản lý thành viên'),
        '/role': (context) => const RolePage(title: 'Vai trò hệ thống'),
        '/notifications': (context) =>
            const NotificationsPage(title: 'Thông báo'),
      },
    );
  }
}
