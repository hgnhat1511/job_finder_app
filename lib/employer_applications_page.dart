import 'package:flutter/material.dart';
import 'package:job_finder_app/application.dart';
import 'package:job_finder_app/application_repository.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/notification_item.dart';
import 'package:job_finder_app/notification_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class EmployerApplicationsPage extends StatefulWidget {
  final String _title;
  const EmployerApplicationsPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _EmployerApplicationsPageState();
}

class _EmployerApplicationsPageState extends State<EmployerApplicationsPage> {
  bool _initialized = false;
  bool _isLoading = true;
  String? _role;
  String? _memberId;
  int? _jobIdFilter;
  int? _statusFilter;
  List<Application> _applications = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final Object? args = ModalRoute.of(context)?.settings.arguments;
      if (args is int) {
        _jobIdFilter = args;
      }
      _loadData();
    }
  }

  Future<void> _loadData() async {
    String? mid = await SessionHelper.memberId;
    String? role = await SessionHelper.role;
    List<Application> data = [];

    if (mid != null && (role == 'employer' || role == 'admin')) {
      data = role == 'admin'
          ? await ApplicationRepository.getAll(
              jobId: _jobIdFilter,
              statusId: _statusFilter,
            )
          : await ApplicationRepository.getByEmployer(
              mid,
              jobId: _jobIdFilter,
              statusId: _statusFilter,
            );
    }

    if (!mounted) return;
    setState(() {
      _memberId = mid;
      _role = role;
      _applications = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool allowed =
        _memberId != null && (_role == 'employer' || _role == 'admin');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _jobIdFilter == null ? widget._title : 'Ứng viên cho tin #$_jobIdFilter',
        ),
        actions: [
          if (_jobIdFilter != null)
            TextButton(
              onPressed: () {
                setState(() => _jobIdFilter = null);
                _loadData();
              },
              child: const Text('Xem tất cả'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : !allowed
              ? const Center(
                  child: Text('Bạn không có quyền xem danh sách ứng viên.'),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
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
                              child: Text('Chưa có hồ sơ ứng tuyển nào.'),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                              itemCount: _applications.length,
                              itemBuilder: (context, index) =>
                                  _buildApplicationCard(_applications[index]),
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
          _loadData();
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
                CircleAvatar(
                  child: Text(() {
                    final String name = (item.candidateName ?? '').trim();
                    return name.isEmpty ? 'U' : name.substring(0, 1).toUpperCase();
                  }()),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.candidateName ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${item.candidateEmail ?? ''} • ${item.candidatePhone ?? 'Chưa có SĐT'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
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
            const SizedBox(height: 8),
            Text(
              'Vị trí: ${item.jobTitle ?? ''}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (item.candidateSkills != null &&
                item.candidateSkills!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Kỹ năng: ${item.candidateSkills}'),
            ],
            const SizedBox(height: 6),
            Text('Tóm tắt CV: ${item.cvSummary}'),
            if (item.coverLetter != null && item.coverLetter!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Thư ứng tuyển: ${item.coverLetter}',
                style: TextStyle(color: Colors.grey.shade800),
              ),
            ],
            if (item.employerNote != null && item.employerNote!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Ghi chú của bạn: ${item.employerNote}',
                style: TextStyle(
                  color: Colors.purple.shade800,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            if (item.candidateResponse != null &&
                item.candidateResponse!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.teal.shade200),
                ),
                child: Text(
                  'Phản hồi ứng viên: ${item.candidateResponse}',
                  style: TextStyle(
                    color: Colors.teal.shade900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 6,
              children: [
                if (item.statusId <= 2)
                  OutlinedButton.icon(
                    onPressed: () => _onQuickInviteInterview(item),
                    icon: const Icon(Icons.event_available, size: 18),
                    label: const Text('Mời phỏng vấn'),
                  ),
                ElevatedButton.icon(
                  onPressed: () => _onUpdateApplication(item),
                  icon: const Icon(Icons.edit_note, size: 18),
                  label: const Text('Cập nhật trạng thái'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onQuickInviteInterview(Application item) async {
    if (item.id == null) return;
    final String? note = await Helper.promptTextDialog(
      context,
      title: 'Gửi lời mời phỏng vấn: ${item.candidateName ?? ''}',
      label: 'Lịch hẹn & Hình thức phỏng vấn *',
      hint: 'Ví dụ: Mời phỏng vấn lúc 14:00 thứ Sáu qua Google Meet',
      confirmText: 'Gửi lời mời',
      requiredField: true,
    );
    if (note == null || note.isEmpty || !mounted) return;
    final int ret = await ApplicationRepository.updateStatus(
      item.id!,
      3,
      employerNote: note,
      resetCandidateResponse: true,
    );
    if (ret > 0) {
      await NotificationRepository.add(
        AppNotification(
          recipientId: item.candidateId,
          title: 'Lời mời phỏng vấn mới',
          message:
              'Nhà tuyển dụng mời bạn phỏng vấn vị trí "${item.jobTitle ?? ''}": $note',
          type: 'interview',
          relatedJobId: item.jobId,
          relatedApplicationId: item.id,
          targetRoute: '/my_applications',
        ),
      );
    }
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã gửi lời mời phỏng vấn & thông báo cho ứng viên');
      _loadData();
    }
  }

  Future<void> _onUpdateApplication(Application item) async {
    if (item.id == null) return;
    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (_) => _UpdateApplicationStatusDialog(item: item),
    );
    if (saved == true && mounted) {
      showMessage(context, 'Đã cập nhật trạng thái hồ sơ');
      _loadData();
    }
  }
}

class _UpdateApplicationStatusDialog extends StatefulWidget {
  final Application item;
  const _UpdateApplicationStatusDialog({required this.item});

  @override
  State<_UpdateApplicationStatusDialog> createState() =>
      _UpdateApplicationStatusDialogState();
}

class _UpdateApplicationStatusDialogState
    extends State<_UpdateApplicationStatusDialog> {
  late int _selectedStatus;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.item.statusId;
    _noteController =
        TextEditingController(text: widget.item.employerNote ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Xử lý hồ sơ: ${widget.item.candidateName ?? ''}'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Trạng thái hồ sơ',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 1, child: Text('Đã nộp')),
                DropdownMenuItem(value: 2, child: Text('Đang xem xét')),
                DropdownMenuItem(value: 3, child: Text('Mời phỏng vấn')),
                DropdownMenuItem(value: 6, child: Text('Đã xác nhận PV')),
                DropdownMenuItem(value: 4, child: Text('Trúng tuyển')),
                DropdownMenuItem(value: 7, child: Text('Đã nhận việc')),
                DropdownMenuItem(value: 5, child: Text('Từ chối')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedStatus = val);
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Ghi chú / Lịch phỏng vấn gửi ứng viên',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () async {
            final nav = Navigator.of(context);
            final String note = _noteController.text.trim();
            final int ret = await ApplicationRepository.updateStatus(
              widget.item.id!,
              _selectedStatus,
              employerNote: note.isEmpty ? null : note,
              resetCandidateResponse: _selectedStatus != widget.item.statusId,
            );
            if (ret > 0) {
              final String statusLabel =
                  Helper.applicationStatusLabel(_selectedStatus);
              final String suffix = note.isEmpty ? '' : ' Ghi chú: $note';
              await NotificationRepository.add(
                AppNotification(
                  recipientId: widget.item.candidateId,
                  title: _selectedStatus == 3
                      ? 'Lời mời phỏng vấn mới'
                      : 'Cập nhật trạng thái hồ sơ ($statusLabel)',
                  message:
                      'Hồ sơ ứng tuyển vị trí "${widget.item.jobTitle ?? ''}" đã chuyển sang trạng thái "$statusLabel".$suffix',
                  type: _selectedStatus == 3 ? 'interview' : 'application',
                  relatedJobId: widget.item.jobId,
                  relatedApplicationId: widget.item.id,
                  targetRoute: '/my_applications',
                ),
              );
            }
            if (!mounted) return;
            nav.pop(ret > 0);
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
