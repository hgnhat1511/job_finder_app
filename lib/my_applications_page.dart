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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    String? mid = await SessionHelper.memberId;
    if (mid != null) {
      var data = await ApplicationRepository.getByCandidate(mid);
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
          : _applications.isEmpty
              ? const Center(
                  child: Text('Bạn chưa ứng tuyển công việc nào.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _applications.length,
                  itemBuilder: (context, index) {
                    final Application item = _applications[index];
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                            if (item.employerNote != null &&
                                item.employerNote!.isNotEmpty) ...[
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
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    '/details',
                                    arguments: item.jobId,
                                  ),
                                  icon: const Icon(Icons.visibility, size: 18),
                                  label: const Text('Xem tin'),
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
                  },
                ),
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
