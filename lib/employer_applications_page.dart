import 'package:flutter/material.dart';
import 'package:job_finder_app/application.dart';
import 'package:job_finder_app/application_repository.dart';
import 'package:job_finder_app/helper.dart';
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
                            _chip(4, 'Trúng tuyển'),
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
                  child: Text(
                    (item.candidateName ?? 'U').substring(0, 1).toUpperCase(),
                  ),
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
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => _onUpdateApplication(item),
                icon: const Icon(Icons.edit_note, size: 18),
                label: const Text('Cập nhật trạng thái'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onUpdateApplication(Application item) async {
    int selectedStatus = item.statusId;
    final noteController = TextEditingController(text: item.employerNote ?? '');

    bool? saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Xử lý hồ sơ: ${item.candidateName ?? ''}'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Trạng thái hồ sơ',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('Đã nộp')),
                    DropdownMenuItem(value: 2, child: Text('Đang xem xét')),
                    DropdownMenuItem(value: 3, child: Text('Mời phỏng vấn')),
                    DropdownMenuItem(value: 4, child: Text('Trúng tuyển')),
                    DropdownMenuItem(value: 5, child: Text('Từ chối')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedStatus = val);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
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
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (item.id == null) return;
                int ret = await ApplicationRepository.updateStatus(
                  item.id!,
                  selectedStatus,
                  employerNote: noteController.text.trim().isEmpty
                      ? null
                      : noteController.text.trim(),
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx, ret > 0);
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );

    noteController.dispose();
    if (saved == true && mounted) {
      showMessage(context, 'Đã cập nhật trạng thái hồ sơ');
      _loadData();
    }
  }
}
