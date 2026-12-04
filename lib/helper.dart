import 'dart:math';

import 'package:flutter/material.dart';

void showMessage(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

class Helper {
  static String randomString(int len) {
    Random rand = Random();
    String pattern = "1234567890qwertyuiopasdfghjklzxcvbnm";
    List<String> list = [];
    for (int i = 0; i < len; i++) {
      list.add(pattern[rand.nextInt(pattern.length)]);
    }
    return list.join();
  }

  static String formatSalary(double min, double max) {
    String fmt(double v) =>
        v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
    if (min <= 0 && max <= 0) return 'Thỏa thuận';
    if (min == max) return '${fmt(min)} triệu';
    return '${fmt(min)} - ${fmt(max)} triệu';
  }

  static String roleLabel(String? role) {
    switch (role) {
      case 'admin':
        return 'Quản trị viên';
      case 'employer':
        return 'Nhà tuyển dụng';
      case 'candidate':
        return 'Ứng viên';
      default:
        return 'Khách';
    }
  }

  static String jobStatusLabel(int statusId) {
    switch (statusId) {
      case 0:
        return 'Từ chối';
      case 1:
        return 'Chờ duyệt';
      case 2:
        return 'Đã duyệt';
      case 3:
        return 'Đã đóng';
      default:
        return 'Không rõ';
    }
  }

  static Color jobStatusColor(int statusId) {
    switch (statusId) {
      case 0:
        return Colors.red;
      case 1:
        return Colors.orange;
      case 2:
        return Colors.green;
      case 3:
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }

  static String applicationStatusLabel(int statusId) {
    switch (statusId) {
      case 1:
        return 'Đã nộp';
      case 2:
        return 'Đang xem xét';
      case 3:
        return 'Mời phỏng vấn';
      case 4:
        return 'Trúng tuyển';
      case 5:
        return 'Từ chối';
      default:
        return 'Không rõ';
    }
  }

  static Color applicationStatusColor(int statusId) {
    switch (statusId) {
      case 1:
        return Colors.blue;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.purple;
      case 4:
        return Colors.green;
      case 5:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static Widget statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static Widget assetImage(
    String path, {
    double? width,
    double? height,
    IconData fallbackIcon = Icons.business,
  }) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width ?? 48,
          height: height ?? 48,
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(fallbackIcon, color: Colors.blue.shade700),
        );
      },
    );
  }

  static Future<bool> confirmAction(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Xác nhận',
    Color confirmColor = Colors.red,
  }) async {
    bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: confirmColor),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              confirmText,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    return ok == true;
  }
}
