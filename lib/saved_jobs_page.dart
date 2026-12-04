import 'package:flutter/material.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/saved_job.dart';
import 'package:job_finder_app/saved_job_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class SavedJobsPage extends StatefulWidget {
  final String _title;
  const SavedJobsPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _SavedJobsPageState();
}

class _SavedJobsPageState extends State<SavedJobsPage> {
  List<SavedJob> _items = [];
  String? _memberId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    String? mid = await SessionHelper.memberId;
    if (mid != null) {
      var data = await SavedJobRepository.getByMember(mid);
      if (!mounted) return;
      setState(() {
        _memberId = mid;
        _items = data;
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
          : _items.isEmpty
              ? const Center(child: Text('Chưa có việc làm nào được lưu.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final SavedJob item = _items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: Helper.assetImage(
                          'assets/companies/${item.imageUrl ?? 'default_company.png'}',
                          width: 44,
                          height: 44,
                        ),
                        title: Text(
                          item.jobTitle ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${item.companyName ?? ''} • ${item.location ?? ''} • ${Helper.formatSalary(item.salaryMin ?? 0, item.salaryMax ?? 0)}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Bỏ lưu',
                          icon: const Icon(Icons.bookmark_remove, color: Colors.red),
                          onPressed: () => _onRemove(item.jobId),
                        ),
                        onTap: () async {
                          await Navigator.pushNamed(
                            context,
                            '/details',
                            arguments: item.jobId,
                          );
                          _loadSaved();
                        },
                      ),
                    );
                  },
                ),
    );
  }

  void _onRemove(int jobId) async {
    if (_memberId == null) return;
    await SavedJobRepository.remove(_memberId!, jobId);
    if (!mounted) return;
    showMessage(context, 'Đã bỏ lưu việc làm');
    _loadSaved();
  }
}
