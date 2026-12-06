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
      case 6:
        return 'Đã xác nhận PV';
      case 7:
        return 'Đã nhận việc';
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
      case 6:
        return Colors.teal;
      case 7:
        return Colors.green.shade800;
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

  /// Sinh mã OTP 6 chữ số phục vụ luồng khôi phục mật khẩu cục bộ.
  static String generateOtpCode() {
    final Random rand = Random.secure();
    final int code = 100000 + rand.nextInt(900000);
    return code.toString();
  }

  /// Hộp thoại nhập nội dung phản hồi / lý do ngắn gọn từ người dùng.
  static Future<String?> promptTextDialog(
    BuildContext context, {
    required String title,
    required String label,
    String? hint,
    String confirmText = 'Xác nhận',
    bool requiredField = false,
  }) async {
    return showDialog<String>(
      context: context,
      builder: (ctx) => _PromptTextDialog(
        title: title,
        label: label,
        hint: hint,
        confirmText: confirmText,
        requiredField: requiredField,
      ),
    );
  }

  /// Kiểm tra ứng viên đã chốt phản hồi cuối cùng (Đồng ý hoặc Từ chối) chưa.
  static bool isFinalCandidateResponse(String? response) {
    if (response == null) return false;
    final String trimmed = response.trim();
    return trimmed.startsWith('Đồng ý') || trimmed.startsWith('Từ chối');
  }

  /// Dựng vùng phản hồi 2 chiều dùng chung cho MyApplicationsPage và JobDetailPage.
  static List<Widget> buildCandidateResponseSection({
    required int statusId,
    required String? candidateResponse,
    required bool isBusy,
    required VoidCallback onAcceptInterview,
    required VoidCallback onRescheduleInterview,
    required VoidCallback onDeclineInterview,
    required VoidCallback onAcceptOffer,
    required VoidCallback onDeclineOffer,
    WrapAlignment alignment = WrapAlignment.start,
  }) {
    final bool hasResponse =
        candidateResponse != null && candidateResponse.trim().isNotEmpty;
    final bool isLocked = statusId == 6 ||
        statusId == 7 ||
        isFinalCandidateResponse(candidateResponse);
    final bool disableActions = isBusy || isLocked;

    final bool showInterviewButtons = statusId == 3 ||
        statusId == 6 ||
        (statusId == 5 &&
            hasResponse &&
            !candidateResponse.contains('nhận việc'));
    final bool showOfferButtons = statusId == 4 ||
        statusId == 7 ||
        (statusId == 5 &&
            hasResponse &&
            candidateResponse.contains('nhận việc'));

    return [
      if (hasResponse) ...[
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: statusId == 5
                ? Colors.red.shade50
                : (isLocked ? Colors.green.shade50 : Colors.teal.shade50),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: statusId == 5
                  ? Colors.red.shade200
                  : (isLocked ? Colors.green.shade200 : Colors.teal.shade200),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Phản hồi của bạn: $candidateResponse',
                style: TextStyle(
                  color: statusId == 5
                      ? Colors.red.shade900
                      : (isLocked
                          ? Colors.green.shade900
                          : Colors.teal.shade900),
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (isLocked) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 14,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Đã chốt phản hồi và cập nhật trạng thái — các lựa chọn khác đã được khóa.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
      if (isBusy) ...[
        const SizedBox(height: 8),
        const LinearProgressIndicator(minHeight: 3),
      ],
      if (showInterviewButtons) ...[
        const SizedBox(height: 10),
        Wrap(
          alignment: alignment,
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
              ),
              onPressed: disableActions ? null : onAcceptInterview,
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text('Đồng ý tham gia'),
            ),
            OutlinedButton.icon(
              onPressed: disableActions ? null : onRescheduleInterview,
              icon: const Icon(Icons.schedule, size: 18),
              label: const Text('Đề xuất đổi lịch'),
            ),
            TextButton.icon(
              onPressed: disableActions ? null : onDeclineInterview,
              icon: Icon(
                Icons.cancel_outlined,
                size: 18,
                color: disableActions ? Colors.grey : Colors.red,
              ),
              label: Text(
                'Từ chối',
                style: TextStyle(
                  color: disableActions ? Colors.grey : Colors.red,
                ),
              ),
            ),
          ],
        ),
      ] else if (showOfferButtons) ...[
        const SizedBox(height: 10),
        Wrap(
          alignment: alignment,
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
              ),
              onPressed: disableActions ? null : onAcceptOffer,
              icon: const Icon(Icons.how_to_reg, size: 18),
              label: const Text('Xác nhận nhận việc'),
            ),
            TextButton.icon(
              onPressed: disableActions ? null : onDeclineOffer,
              icon: Icon(
                Icons.cancel_outlined,
                size: 18,
                color: disableActions ? Colors.grey : Colors.red,
              ),
              label: Text(
                'Từ chối nhận việc',
                style: TextStyle(
                  color: disableActions ? Colors.grey : Colors.red,
                ),
              ),
            ),
          ],
        ),
      ],
    ];
  }
}

class _PromptTextDialog extends StatefulWidget {
  final String title;
  final String label;
  final String? hint;
  final String confirmText;
  final bool requiredField;

  const _PromptTextDialog({
    required this.title,
    required this.label,
    this.hint,
    required this.confirmText,
    required this.requiredField,
  });

  @override
  State<_PromptTextDialog> createState() => _PromptTextDialogState();
}

class _PromptTextDialogState extends State<_PromptTextDialog> {
  final TextEditingController _ctrl = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: TextFormField(
            controller: _ctrl,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
              border: const OutlineInputBorder(),
            ),
            validator: (v) {
              if (widget.requiredField && (v == null || v.trim().isEmpty)) {
                return 'Vui lòng nhập nội dung';
              }
              return null;
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, _ctrl.text.trim());
          },
          child: Text(widget.confirmText),
        ),
      ],
    );
  }
}
