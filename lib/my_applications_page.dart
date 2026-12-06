import 'package:flutter/material.dart';
import 'package:job_finder_app/application.dart';
import 'package:job_finder_app/application_repository.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/session_helper.dart';

class MyApplicationsPage extends StatefulWidget {
  final String _title;
  const MyApplicationsPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _MyApplicationsPageState();
}

class _MyApplicationsPageState extends State<MyApplicationsPage> {
  List<Application> _applications = [];
  final Set<int> _updatingIds = {};
  int? _statusFilter;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    String? mid = await SessionHelper.memberId;
    if (mid != null) {
      var data = await ApplicationRepository.getByCandidate(
        mid,
        statusId: _statusFilter,
      );
      if (!mounted) return;
      setState(() {
        _applications = data;
        _isLoading = false;
      });
      return;
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _chip(null, 'Tất cả'),
                        _chip(1, 'Đã nộp'),
                        _chip(2, 'Đang xem xét'),
                        _chip(3, 'Mời phỏng vấn'),
                        _chip(6, 'Đã xác nhận PV'),
                        _chip(4, 'Trúng tuyển'),
                        _chip(7, 'Đã nhận việc'),
                        _chip(5, 'Từ chối'),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _applications.isEmpty
                      ? const Center(
                          child: Text(
                            'Không có hồ sơ ứng tuyển nào ở trạng thái này.',
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadApplications,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(12),
                            itemCount: _applications.length,
                            itemBuilder: (context, index) =>
                                _buildApplicationCard(_applications[index]),
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _chip(int? statusId, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _statusFilter == statusId,
        onSelected: (_) {
          setState(() => _statusFilter = statusId);
          _loadApplications();
        },
      ),
    );
  }

  Widget _buildApplicationCard(Application item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Helper.assetImage(
                  'assets/companies/${item.jobImageUrl ?? 'default_company.png'}',
                  width: 44,
                  height: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.jobTitle ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${item.companyName ?? ''} • ${item.location ?? ''}',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Helper.statusBadge(
                  Helper.applicationStatusLabel(item.statusId),
                  Helper.applicationStatusColor(item.statusId),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Tóm tắt CV: ${item.cvSummary}'),
            if (item.coverLetter != null && item.coverLetter!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Thư ứng tuyển: ${item.coverLetter}',
                style: TextStyle(color: Colors.grey.shade800),
              ),
            ],
            if (item.employerNote != null && item.employerNote!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Phản hồi NTD: ${item.employerNote}',
                  style: TextStyle(
                    color: Colors.purple.shade900,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            ...Helper.buildCandidateResponseSection(
              statusId: item.statusId,
              candidateResponse: item.candidateResponse,
              isBusy: item.id != null && _updatingIds.contains(item.id),
              alignment: WrapAlignment.end,
              onAcceptInterview: () => _onAcceptInterview(item),
              onRescheduleInterview: () => _onRescheduleInterview(item),
              onDeclineInterview: () => _onDeclineOffer(item, isInterview: true),
              onAcceptOffer: () => _onAcceptJobOffer(item),
              onDeclineOffer: () => _onDeclineOffer(item, isInterview: false),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 6,
              children: [
                TextButton.icon(
                  onPressed: () async {
                    await Navigator.pushNamed(
                      context,
                      '/details',
                      arguments: item.jobId,
                    );
                    _loadApplications();
                  },
                  icon: const Icon(Icons.visibility, size: 18),
                  label: const Text('Xem tin'),
                ),
                if (item.statusId == 1)
                  TextButton.icon(
                    onPressed: () => _onEditApplication(item),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Sửa CV'),
                  ),
                if (item.statusId <= 2)
                  TextButton.icon(
                    onPressed: () => _onWithdraw(item),
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: Colors.red,
                    ),
                    label: const Text(
                      'Rút hồ sơ',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onEditApplication(Application item) async {
    if (item.id == null) return;
    final bool? updated = await showDialog<bool>(
      context: context,
      builder: (_) => _EditApplicationDialog(item: item),
    );
    if (updated == true && mounted) {
      showMessage(context, 'Đã cập nhật nội dung hồ sơ');
      await _loadApplications();
    }
  }

  Future<void> _saveCandidateResponse(
    Application item, {
    required String responseText,
    int? newStatusId,
    required String notifType,
    required String notifTitle,
    required String successMessage,
  }) async {
    if (item.id == null) return;
    final int appId = item.id!;
    setState(() => _updatingIds.add(appId));
    try {
      final int ret = await ApplicationRepository.respondAsCandidate(
        item,
        responseText: responseText,
        newStatusId: newStatusId,
        notifType: notifType,
        notifTitle: notifTitle,
      );
      if (!mounted) return;
      if (ret > 0) {
        await _loadApplications();
        if (!mounted) return;
        showMessage(context, successMessage);
      }
    } finally {
      if (mounted) {
        setState(() => _updatingIds.remove(appId));
      }
    }
  }

  Future<void> _onAcceptInterview(Application item) async {
    if (item.id == null) return;
    final bool ok = await Helper.confirmAction(
      context,
      title: 'Xác nhận tham gia phỏng vấn',
      message:
          'Xác nhận tham gia phỏng vấn vị trí "${item.jobTitle ?? ''}" theo lịch hẹn từ nhà tuyển dụng?',
      confirmText: 'Đồng ý tham gia',
      confirmColor: Colors.green.shade700,
    );
    if (!ok || !mounted) return;
    await _saveCandidateResponse(
      item,
      responseText: 'Đồng ý tham gia phỏng vấn',
      newStatusId: 6,
      notifType: 'response_accept',
      notifTitle: 'Ứng viên đồng ý tham gia phỏng vấn',
      successMessage: 'Đã xác nhận tham gia phỏng vấn & gửi thông báo tới NTD',
    );
  }

  Future<void> _onRescheduleInterview(Application item) async {
    if (item.id == null) return;
    final String? note = await Helper.promptTextDialog(
      context,
      title: 'Đề xuất đổi lịch phỏng vấn',
      label: 'Thời gian / Ghi chú đề xuất *',
      hint: 'Ví dụ: Xin dời lịch sang 09:00 sáng thứ Bảy hoặc chiều thứ Hai',
      confirmText: 'Gửi đề xuất',
      requiredField: true,
    );
    if (note == null || note.isEmpty || !mounted) return;
    await _saveCandidateResponse(
      item,
      responseText: 'Đề xuất đổi lịch: $note',
      newStatusId: null,
      notifType: 'response_reschedule',
      notifTitle: 'Ứng viên đề xuất đổi lịch phỏng vấn',
      successMessage: 'Đã gửi đề xuất đổi lịch & thông báo tới Nhà tuyển dụng',
    );
  }

  Future<void> _onAcceptJobOffer(Application item) async {
    if (item.id == null) return;
    final bool ok = await Helper.confirmAction(
      context,
      title: 'Xác nhận nhận việc',
      message:
          'Xác nhận nhận thư mời làm việc cho vị trí "${item.jobTitle ?? ''}"?',
      confirmText: 'Xác nhận nhận việc',
      confirmColor: Colors.green.shade700,
    );
    if (!ok || !mounted) return;
    await _saveCandidateResponse(
      item,
      responseText: 'Đồng ý nhận việc',
      newStatusId: 7,
      notifType: 'response_accept',
      notifTitle: 'Ứng viên xác nhận nhận việc',
      successMessage: 'Đã xác nhận nhận việc & gửi thông báo tới NTD',
    );
  }

  Future<void> _onDeclineOffer(
    Application item, {
    required bool isInterview,
  }) async {
    if (item.id == null) return;
    final String? reason = await Helper.promptTextDialog(
      context,
      title: isInterview ? 'Từ chối lời mời phỏng vấn' : 'Từ chối nhận việc',
      label: 'Lý do từ chối (tùy chọn)',
      hint: 'Ví dụ: Đã nhận được công việc phù hợp khác',
      confirmText: 'Xác nhận từ chối',
    );
    if (reason == null || !mounted) return;
    final String msg = isInterview
        ? (reason.isEmpty
            ? 'Từ chối tham gia phỏng vấn'
            : 'Từ chối tham gia phỏng vấn: $reason')
        : (reason.isEmpty
            ? 'Từ chối nhận việc'
            : 'Từ chối nhận việc: $reason');
    await _saveCandidateResponse(
      item,
      responseText: msg,
      newStatusId: 5,
      notifType: 'response_decline',
      notifTitle: isInterview
          ? 'Ứng viên từ chối tham gia phỏng vấn'
          : 'Ứng viên từ chối nhận việc',
      successMessage: 'Đã chuyển trạng thái Từ chối & gửi thông báo tới NTD',
    );
  }

  void _onWithdraw(Application item) async {
    bool ok = await Helper.confirmAction(
      context,
      title: 'Rút hồ sơ ứng tuyển',
      message:
          'Bạn chắc chắn muốn rút hồ sơ khỏi vị trí "${item.jobTitle ?? ''}"?',
      confirmText: 'Rút hồ sơ',
    );
    if (!ok || item.id == null) return;
    int ret = await ApplicationRepository.delete(item.id!);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã rút hồ sơ');
      _loadApplications();
    }
  }
}

class _EditApplicationDialog extends StatefulWidget {
  final Application item;
  const _EditApplicationDialog({required this.item});

  @override
  State<_EditApplicationDialog> createState() => _EditApplicationDialogState();
}

class _EditApplicationDialogState extends State<_EditApplicationDialog> {
  late final TextEditingController _cvCtrl;
  late final TextEditingController _letterCtrl;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _cvCtrl = TextEditingController(text: widget.item.cvSummary);
    _letterCtrl = TextEditingController(text: widget.item.coverLetter ?? '');
  }

  @override
  void dispose() {
    _cvCtrl.dispose();
    _letterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Cập nhật hồ sơ: ${widget.item.jobTitle ?? ''}'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _cvCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Tóm tắt CV *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Vui lòng nhập tóm tắt CV'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _letterCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Thư ứng tuyển (Cover Letter)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Hủy'),
        ),
        ElevatedButton.icon(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            final nav = Navigator.of(context);
            final int ret = await ApplicationRepository.updateCandidateContent(
              widget.item.id!,
              _cvCtrl.text.trim(),
              _letterCtrl.text.trim().isEmpty
                  ? null
                  : _letterCtrl.text.trim(),
            );
            if (!mounted) return;
            nav.pop(ret > 0);
          },
          icon: const Icon(Icons.save),
          label: const Text('Lưu'),
        ),
      ],
    );
  }
}
