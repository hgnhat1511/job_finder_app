import 'package:flutter/material.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/job.dart';
import 'package:job_finder_app/job_repository.dart';
import 'package:job_finder_app/notification_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class EmployerJobsPage extends StatefulWidget {
  final String _title;
  const EmployerJobsPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _EmployerJobsPageState();
}

class _EmployerJobsPageState extends State<EmployerJobsPage> {
  List<Job> _jobs = [];
  String? _role;
  String? _memberId;
  int? _filterStatus;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    String? mid = await SessionHelper.memberId;
    String? role = await SessionHelper.role;
    List<Job> data = [];
    if (mid != null && (role == 'employer' || role == 'admin')) {
      data = role == 'admin'
          ? await JobRepository.getAllJobs()
          : await JobRepository.getJobsByEmployer(mid);
    }
    if (!mounted) return;
    setState(() {
      _memberId = mid;
      _role = role;
      _jobs = data;
      _isLoading = false;
    });
  }

  List<Job> get _filteredJobs {
    if (_filterStatus == null) return _jobs;
    return _jobs.where((j) => j.statusId == _filterStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bool allowed =
        _memberId != null && (_role == 'employer' || _role == 'admin');

    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : !allowed
              ? const Center(
                  child: Text('Chỉ Nhà tuyển dụng mới có quyền truy cập trang này.'),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _statusFilterChip(null, 'Tất cả (${_jobs.length})'),
                            _statusFilterChip(1, 'Chờ duyệt'),
                            _statusFilterChip(2, 'Đã duyệt'),
                            _statusFilterChip(0, 'Từ chối'),
                            _statusFilterChip(3, 'Đã đóng'),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: _filteredJobs.isEmpty
                          ? const Center(
                              child: Text('Chưa có tin tuyển dụng nào.'),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                              itemCount: _filteredJobs.length,
                              itemBuilder: (context, index) =>
                                  _buildJobItem(_filteredJobs[index]),
                            ),
                    ),
                  ],
                ),
      floatingActionButton: allowed
          ? FloatingActionButton.extended(
              onPressed: () async {
                var ok = await Navigator.pushNamed(context, '/post_job');
                if (ok == true) _loadJobs();
              },
              icon: const Icon(Icons.add),
              label: const Text('Đăng tin mới'),
            )
          : null,
    );
  }

  Widget _statusFilterChip(int? statusId, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filterStatus == statusId,
        onSelected: (_) {
          setState(() => _filterStatus = statusId);
        },
      ),
    );
  }

  Widget _buildJobItem(Job item) {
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
                  'assets/companies/${item.imageUrl}',
                  width: 44,
                  height: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${item.location} • ${Helper.formatSalary(item.salaryMin, item.salaryMax)} • Hạn: ${item.deadline}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                Helper.statusBadge(
                  Helper.jobStatusLabel(item.statusId),
                  Helper.jobStatusColor(item.statusId),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    '/employer_applications',
                    arguments: item.id,
                  ),
                  icon: const Icon(Icons.people, size: 16),
                  label: Text('Ứng viên (${item.applicantCount ?? 0})'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    var ok = await Navigator.pushNamed(
                      context,
                      '/post_job',
                      arguments: item,
                    );
                    if (ok == true) _loadJobs();
                  },
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Sửa'),
                ),
                if (item.statusId == 2)
                  OutlinedButton.icon(
                    onPressed: () => _onToggleClose(item, 3, 'Đã đóng tin'),
                    icon: const Icon(Icons.lock_outline, size: 16),
                    label: const Text('Đóng tin'),
                  )
                else if (item.statusId == 3)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _onToggleClose(item, 1, 'Đã mở lại (chờ duyệt)'),
                    icon: const Icon(Icons.lock_open, size: 16),
                    label: const Text('Mở lại'),
                  ),
                TextButton.icon(
                  onPressed: () => _onDelete(item),
                  icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                  label: const Text('Xóa', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onToggleClose(Job item, int newStatus, String msg) async {
    if (item.id == null) return;
    int ret = await JobRepository.updateStatus(item.id!, newStatus);
    if (ret > 0 && newStatus == 1) {
      await NotificationRepository.notifyByRole(
        'admin',
        title: 'Tin tuyển dụng mở lại chờ duyệt',
        message: 'Nhà tuyển dụng đã mở lại tin "${item.title}" và gửi chờ kiểm duyệt.',
        type: 'job_status',
        relatedJobId: item.id,
        targetRoute: '/admin_jobs',
      );
    }
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, msg);
      _loadJobs();
    }
  }

  Future<void> _onDelete(Job item) async {
    bool ok = await Helper.confirmAction(
      context,
      title: 'Xóa tin tuyển dụng',
      message: 'Xóa tin "${item.title}" và toàn bộ hồ sơ ứng tuyển liên quan?',
      confirmText: 'Xóa',
    );
    if (!ok || item.id == null) return;
    int ret = await JobRepository.delete(item.id!);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa tin tuyển dụng');
      _loadJobs();
    }
  }
}
