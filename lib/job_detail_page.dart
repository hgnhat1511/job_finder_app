import 'package:flutter/material.dart';
import 'package:job_finder_app/application.dart';
import 'package:job_finder_app/application_repository.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/job.dart';
import 'package:job_finder_app/job_repository.dart';
import 'package:job_finder_app/member.dart';
import 'package:job_finder_app/member_repository.dart';
import 'package:job_finder_app/saved_job.dart';
import 'package:job_finder_app/saved_job_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class JobDetailPage extends StatefulWidget {
  final String _title;
  const JobDetailPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  int? _loadedJobId;
  Job? _job;
  List<Job> _related = [];
  String? _memberId;
  String? _role;
  bool _isSaved = false;
  bool _hasApplied = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Object? args = ModalRoute.of(context)?.settings.arguments;
    if (args is int && _loadedJobId != args) {
      _loadedJobId = args;
      _loadJob(args);
    }
  }

  Future<void> _loadJob(int id) async {
    Job? obj = await JobRepository.getJob(id);
    String? mid = await SessionHelper.memberId;
    String? role = await SessionHelper.role;
    bool saved = false;
    bool applied = false;
    List<Job> related = [];

    if (obj != null) {
      related = await JobRepository.getRelatedJobs(obj);
      if (mid != null) {
        saved = await SavedJobRepository.isSaved(mid, id);
        applied = await ApplicationRepository.hasApplied(id, mid);
      }
    }

    if (!mounted) return;
    setState(() {
      _job = obj;
      _related = related;
      _memberId = mid;
      _role = role;
      _isSaved = saved;
      _hasApplied = applied;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_job == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget._title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final Job job = _job!;
    final bool canManageJob =
        _role == 'admin' || (_role == 'employer' && _memberId == job.employerId);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget._title),
        actions: [
          if (_memberId == null || _role == 'candidate')
            IconButton(
              tooltip: _isSaved ? 'Bỏ lưu' : 'Lưu việc làm',
              onPressed: _onToggleSave,
              icon: Icon(
                _isSaved ? Icons.bookmark : Icons.bookmark_border,
                color: _isSaved ? Colors.amber.shade800 : null,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Helper.assetImage(
                          'assets/companies/${job.imageUrl}',
                          width: 72,
                          height: 72,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                job.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                job.companyName,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  Helper.statusBadge(
                                    Helper.formatSalary(
                                      job.salaryMin,
                                      job.salaryMax,
                                    ),
                                    Colors.green.shade700,
                                  ),
                                  Helper.statusBadge(
                                    Helper.jobStatusLabel(job.statusId),
                                    Helper.jobStatusColor(job.statusId),
                                  ),
                                  if (_hasApplied)
                                    Helper.statusBadge(
                                      'Bạn đã ứng tuyển',
                                      Colors.blue.shade700,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _loadSpecTable(job),
                    const SizedBox(height: 16),
                    _buildActionButtons(job, canManageJob),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _sectionCard('Mô tả công việc', job.description),
            const SizedBox(height: 12),
            _sectionCard('Yêu cầu ứng viên', job.requirements),
            if (job.benefits != null && job.benefits!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _sectionCard('Quyền lợi & Đãi ngộ', job.benefits!),
            ],
            if (_related.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Việc làm cùng chuyên môn',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _loadRelatedGrid(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Job job, bool canManageJob) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        if (_memberId == null)
          ElevatedButton.icon(
            onPressed: _onLoginAndReload,
            icon: const Icon(Icons.login),
            label: const Text('Đăng nhập để ứng tuyển'),
          )
        else if (_role == 'candidate') ...[
          if (_hasApplied)
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/my_applications'),
              icon: const Icon(Icons.assignment_turned_in),
              label: const Text('Xem hồ sơ đã nộp'),
            )
          else if (job.statusId == 2)
            ElevatedButton.icon(
              onPressed: _onShowApplyDialog,
              icon: const Icon(Icons.send),
              label: const Text('Ứng tuyển ngay'),
            )
          else
            Helper.statusBadge('Tin hiện không mở nhận hồ sơ', Colors.grey),
          OutlinedButton.icon(
            onPressed: _onToggleSave,
            icon: Icon(_isSaved ? Icons.bookmark_remove : Icons.bookmark_add),
            label: Text(_isSaved ? 'Bỏ lưu tin' : 'Lưu việc làm'),
          ),
        ],
        if (canManageJob) ...[
          ElevatedButton.icon(
            onPressed: () async {
              var ok = await Navigator.pushNamed(
                context,
                '/post_job',
                arguments: job,
              );
              if (ok == true) _loadJob(job.id!);
            },
            icon: const Icon(Icons.edit),
            label: const Text('Chỉnh sửa tin'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/employer_applications',
                arguments: job.id,
              );
            },
            icon: const Icon(Icons.people),
            label: Text('Xem ứng viên (${job.applicantCount ?? 0})'),
          ),
        ],
        if (_role == 'admin') ...[
          if (job.statusId != 2)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () => _onAdminUpdateStatus(2, 'Đã duyệt tin tuyển dụng'),
              icon: const Icon(Icons.check, color: Colors.white),
              label: const Text('Duyệt tin', style: TextStyle(color: Colors.white)),
            ),
          if (job.statusId != 0)
            OutlinedButton.icon(
              onPressed: () => _onAdminUpdateStatus(0, 'Đã từ chối tin tuyển dụng'),
              icon: const Icon(Icons.close, color: Colors.red),
              label: const Text('Từ chối', style: TextStyle(color: Colors.red)),
            ),
        ],
      ],
    );
  }

  Table _loadSpecTable(Job item) {
    TableRow buildRow(String label, String value) {
      return TableRow(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(value),
          ),
        ],
      );
    }

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.2),
        1: FlexColumnWidth(2.3),
      },
      children: [
        buildRow('Ngành nghề', item.categoryName ?? ''),
        buildRow('Chuyên môn', item.subCategoryName ?? ''),
        buildRow('Địa điểm', item.location),
        buildRow('Hình thức', item.jobType),
        if (item.level != null && item.level!.isNotEmpty)
          buildRow('Cấp bậc', item.level!),
        if (item.experience != null && item.experience!.isNotEmpty)
          buildRow('Kinh nghiệm', item.experience!),
        buildRow('Hạn nộp hồ sơ', item.deadline),
        buildRow('Lượt ứng tuyển', '${item.applicantCount ?? 0} ứng viên'),
      ],
    );
  }

  Widget _sectionCard(String title, String content) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(content, style: const TextStyle(height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _loadRelatedGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int cols = constraints.maxWidth >= 700 ? 2 : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _related.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisExtent: 132,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            Job item = _related[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Helper.assetImage(
                      'assets/companies/${item.imageUrl}',
                      width: 48,
                      height: 48,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${item.companyName} • ${item.location}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Helper.formatSalary(item.salaryMin, item.salaryMax),
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _onDetails(item.id!),
                      child: const Text('Chi tiết'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _onDetails(int id) async {
    await Navigator.popAndPushNamed(context, '/details', arguments: id);
  }

  void _onLoginAndReload() async {
    var result = await Navigator.pushNamed(context, '/login');
    if (result == true && _job?.id != null) {
      await _loadJob(_job!.id!);
    }
  }

  void _onToggleSave() async {
    if (_memberId == null) {
      _onLoginAndReload();
      return;
    }
    if (_role != 'candidate') {
      showMessage(context, 'Chỉ tài khoản Ứng viên mới có thể lưu việc làm');
      return;
    }
    if (_job?.id == null) return;

    if (_isSaved) {
      await SavedJobRepository.remove(_memberId!, _job!.id!);
      if (!mounted) return;
      setState(() => _isSaved = false);
      showMessage(context, 'Đã bỏ lưu việc làm');
    } else {
      await SavedJobRepository.add(
        SavedJob(memberId: _memberId!, jobId: _job!.id!),
      );
      if (!mounted) return;
      setState(() => _isSaved = true);
      showMessage(context, 'Đã lưu việc làm');
    }
  }

  void _onShowApplyDialog() async {
    if (_memberId == null || _job?.id == null) return;
    Member? member = await MemberRepository.getMemberById(_memberId!);
    if (!mounted) return;

    final String prefill = [
      if (member?.headline != null && member!.headline!.isNotEmpty)
        'Vị trí: ${member.headline}',
      if (member?.skills != null && member!.skills!.isNotEmpty)
        'Kỹ năng: ${member.skills}',
      if (member?.bio != null && member!.bio!.isNotEmpty) member.bio!,
    ].join('\n');

    final cvController = TextEditingController(text: prefill);
    final letterController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    bool? submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ứng tuyển: ${_job!.title}'),
        content: SizedBox(
          width: 460,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: cvController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Tóm tắt CV / Kinh nghiệm & Kỹ năng *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Vui lòng nhập tóm tắt kinh nghiệm / CV'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: letterController,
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
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final app = Application(
                jobId: _job!.id!,
                candidateId: _memberId!,
                statusId: 1,
                cvSummary: cvController.text.trim(),
                coverLetter: letterController.text.trim().isEmpty
                    ? null
                    : letterController.text.trim(),
              );
              int ret = await ApplicationRepository.add(app);
              if (!ctx.mounted) return;
              Navigator.pop(ctx, ret > 0);
            },
            icon: const Icon(Icons.send),
            label: const Text('Gửi hồ sơ'),
          ),
        ],
      ),
    );

    cvController.dispose();
    letterController.dispose();

    if (submitted == true && mounted) {
      showMessage(context, 'Nộp hồ sơ ứng tuyển thành công!');
      await _loadJob(_job!.id!);
    }
  }

  void _onAdminUpdateStatus(int newStatus, String msg) async {
    if (_job?.id == null) return;
    int ret = await JobRepository.updateStatus(_job!.id!, newStatus);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, msg);
      await _loadJob(_job!.id!);
    }
  }
}
