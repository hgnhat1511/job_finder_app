import 'package:flutter/material.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/job.dart';
import 'package:job_finder_app/job_repository.dart';
import 'package:job_finder_app/notification_item.dart';
import 'package:job_finder_app/notification_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class AdminJobsPage extends StatefulWidget {
  final String _title;
  const AdminJobsPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _AdminJobsPageState();
}

class _AdminJobsPageState extends State<AdminJobsPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _role;
  int? _statusFilter = 1; // Mặc định ưu tiên hiển thị tin chờ duyệt
  List<Job> _jobs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadJobs() async {
    String? role = await SessionHelper.role;
    List<Job> data = [];
    if (role == 'admin') {
      data = await JobRepository.getAllJobs(
        statusId: _statusFilter,
        keyword: _searchController.text,
      );
    }
    if (!mounted) return;
    setState(() {
      _role = role;
      _jobs = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _role != 'admin'
              ? const Center(
                  child: Text('Chỉ Quản trị viên mới có quyền duyệt tin.'),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchController,
                            onChanged: (_) => _loadJobs(),
                            decoration: const InputDecoration(
                              hintText: 'Tìm kiếm theo tiêu đề hoặc công ty...',
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _chip(1, 'Chờ duyệt'),
                                _chip(2, 'Đã duyệt'),
                                _chip(0, 'Từ chối'),
                                _chip(3, 'Đã đóng'),
                                _chip(null, 'Tất cả'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _jobs.isEmpty
                          ? const Center(
                              child: Text('Không có tin tuyển dụng phù hợp.'),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                              itemCount: _jobs.length,
                              itemBuilder: (context, index) =>
                                  _buildJobRow(_jobs[index]),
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
          _loadJobs();
        },
      ),
    );
  }

  Widget _buildJobRow(Job item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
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
                        '${item.companyName} • ${item.location} • ${Helper.formatSalary(item.salaryMin, item.salaryMax)}',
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
                  onPressed: () async {
                    await Navigator.pushNamed(
                      context,
                      '/details',
                      arguments: item.id,
                    );
                    _loadJobs();
                  },
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('Chi tiết'),
                ),
                if (item.statusId != 2)
                  ElevatedButton.icon(
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: () =>
                        _updateStatus(item, 2, 'Đã duyệt tin "${item.title}"'),
                    icon: const Icon(Icons.check, size: 16, color: Colors.white),
                    label: const Text(
                      'Duyệt tin',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                if (item.statusId != 0)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _updateStatus(item, 0, 'Đã từ chối tin "${item.title}"'),
                    icon: const Icon(Icons.close, size: 16, color: Colors.red),
                    label: const Text(
                      'Từ chối',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                if (item.statusId == 2)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _updateStatus(item, 3, 'Đã đóng tin "${item.title}"'),
                    icon: const Icon(Icons.lock_outline, size: 16),
                    label: const Text('Đóng'),
                  ),
                TextButton.icon(
                  onPressed: () => _deleteJob(item),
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

  Future<void> _updateStatus(Job item, int statusId, String msg) async {
    if (item.id == null) return;
    int ret = await JobRepository.updateStatus(item.id!, statusId);
    if (ret > 0) {
      await NotificationRepository.add(
        AppNotification(
          recipientId: item.employerId,
          title: 'Cập nhật kiểm duyệt tin tuyển dụng',
          message:
              'Tin "${item.title}" đã được Quản trị viên chuyển sang: ${Helper.jobStatusLabel(statusId)}.',
          type: 'job_status',
          relatedJobId: item.id,
          targetRoute: '/employer_jobs',
        ),
      );
    }
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, msg);
      _loadJobs();
    }
  }

  Future<void> _deleteJob(Job item) async {
    bool ok = await Helper.confirmAction(
      context,
      title: 'Xóa tin tuyển dụng',
      message: 'Bạn chắc chắn muốn xóa tin "${item.title}"?',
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
