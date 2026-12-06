import 'package:flutter/material.dart';
import 'package:job_finder_app/application_repository.dart';
import 'package:job_finder_app/category.dart';
import 'package:job_finder_app/category_repository.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/job_repository.dart';
import 'package:job_finder_app/member_repository.dart';
import 'package:job_finder_app/session_helper.dart';
import 'package:job_finder_app/sub_category.dart';
import 'package:job_finder_app/sub_category_repository.dart';

class AdminDashboardPage extends StatefulWidget {
  final String _title;
  const AdminDashboardPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  String? _role;
  bool _isLoading = true;
  Map<String, int> _memberStats = {};
  Map<String, int> _jobStats = {};
  Map<String, int> _appStats = {};
  List<Map<String, Object?>> _categoryStats = [];
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    String? role = await SessionHelper.role;
    if (role == 'admin') {
      final mStats = await MemberRepository.countByRole();
      final jStats = await JobRepository.getStatusStats();
      final aStats = await ApplicationRepository.getStatusStats();
      final cStats = await JobRepository.getCategoryStats();
      final cats = await CategoryRepository.getCategories();
      if (!mounted) return;
      setState(() {
        _role = role;
        _memberStats = mStats;
        _jobStats = jStats;
        _appStats = aStats;
        _categoryStats = cStats;
        _categories = cats;
        _isLoading = false;
      });
      return;
    }
    if (mounted) {
      setState(() {
        _role = role;
        _isLoading = false;
      });
    }
  }

  int _sumMap(Map<String, int> map) =>
      map.values.fold(0, (prev, element) => prev + element);

  @override
  Widget build(BuildContext context) {
    final int totalMembers = _sumMap(_memberStats);
    final int totalJobs = _sumMap(_jobStats);
    final int totalApps = _sumMap(_appStats);

    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _role != 'admin'
              ? const Center(
                  child: Text('Chỉ Quản trị viên (Admin) mới có quyền truy cập.'),
                )
              : RefreshIndicator(
                  onRefresh: _loadStats,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _metricCard(
                              'Tổng thành viên',
                              totalMembers.toString(),
                              Icons.group,
                              Colors.blue,
                              subtitle:
                                  'UV: ${_memberStats['candidate'] ?? 0} • NTD: ${_memberStats['employer'] ?? 0}',
                            ),
                            _metricCard(
                              'Tin tuyển dụng',
                              totalJobs.toString(),
                              Icons.work,
                              Colors.green,
                              subtitle:
                                  'Chờ duyệt: ${_jobStats['Pending'] ?? 0} • Đã duyệt: ${_jobStats['Approved'] ?? 0}',
                            ),
                            _metricCard(
                              'Lượt ứng tuyển',
                              totalApps.toString(),
                              Icons.assignment,
                              Colors.purple,
                              subtitle:
                                  'Phỏng vấn: ${_appStats['Interview'] ?? 0} • Trúng tuyển: ${_appStats['Accepted'] ?? 0}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Thao tác nhanh',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () async {
                                await Navigator.pushNamed(context, '/admin_jobs');
                                _loadStats();
                              },
                              icon: const Icon(Icons.fact_check),
                              label: Text(
                                'Duyệt tin (${_jobStats['Pending'] ?? 0} chờ)',
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                await Navigator.pushNamed(context, '/member');
                                _loadStats();
                              },
                              icon: const Icon(Icons.people),
                              label: const Text('Quản lý thành viên'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/role'),
                              icon: const Icon(Icons.security),
                              label: const Text('Vai trò hệ thống'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _onAddCategory,
                              icon: const Icon(Icons.add_circle_outline),
                              label: const Text('Thêm ngành nghề'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _categories.isEmpty
                                  ? null
                                  : _onAddSubCategory,
                              icon: const Icon(Icons.playlist_add),
                              label: const Text('Thêm chuyên môn'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Phân bố tin tuyển dụng theo ngành nghề',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ..._categoryStats.map((row) {
                                  final String name =
                                      row['categoryName'] as String;
                                  final int count =
                                      (row['total'] as num?)?.toInt() ?? 0;
                                  final double ratio =
                                      totalJobs == 0 ? 0 : count / totalJobs;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(name),
                                            Text(
                                              '$count tin',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        LinearProgressIndicator(value: ratio),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Chi tiết trạng thái hồ sơ ứng tuyển',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    Helper.statusBadge(
                                      'Đã nộp: ${_appStats['Submitted'] ?? 0}',
                                      Colors.blue,
                                    ),
                                    Helper.statusBadge(
                                      'Xem xét: ${_appStats['Reviewing'] ?? 0}',
                                      Colors.orange,
                                    ),
                                    Helper.statusBadge(
                                      'Phỏng vấn: ${_appStats['Interview'] ?? 0}',
                                      Colors.purple,
                                    ),
                                    Helper.statusBadge(
                                      'Trúng tuyển: ${_appStats['Accepted'] ?? 0}',
                                      Colors.green,
                                    ),
                                    Helper.statusBadge(
                                      'Từ chối: ${_appStats['Rejected'] ?? 0}',
                                      Colors.red,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Danh mục ngành nghề (${_categories.length})',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ..._categories.map(
                                  (c) => ListTile(
                                    dense: true,
                                    leading: Helper.assetImage(
                                      'assets/categories/${c.icon}',
                                      width: 28,
                                      height: 28,
                                      fallbackIcon: Icons.category,
                                    ),
                                    title: Text(c.name),
                                    subtitle: Text(c.title),
                                    trailing: IconButton(
                                      tooltip: 'Xóa ngành nghề',
                                      onPressed: c.id == null
                                          ? null
                                          : () => _onDeleteCategory(c),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _metricCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    required String subtitle,
  }) {
    return SizedBox(
      width: 250,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withAlpha(30),
                    child: Icon(icon, color: color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onAddCategory() async {
    final bool? added = await showDialog<bool>(
      context: context,
      builder: (_) => const _TaxonomyFormDialog(
        title: 'Thêm ngành nghề mới',
        nameLabel: 'Tên ngành nghề *',
        emptyNameError: 'Nhập tên ngành',
      ),
    );
    if (added == true && mounted) {
      showMessage(context, 'Đã thêm ngành nghề mới');
      _loadStats();
    }
  }

  Future<void> _onAddSubCategory() async {
    if (_categories.isEmpty) return;
    final bool? added = await showDialog<bool>(
      context: context,
      builder: (_) => _TaxonomyFormDialog(
        title: 'Thêm chuyên môn mới',
        nameLabel: 'Tên chuyên môn *',
        emptyNameError: 'Nhập tên chuyên môn',
        categories: _categories,
      ),
    );
    if (added == true && mounted) {
      showMessage(context, 'Đã thêm chuyên môn mới');
      _loadStats();
    }
  }

  Future<void> _onDeleteCategory(Category cat) async {
    if (cat.id == null) return;
    final int usedCount = await CategoryRepository.countJobs(cat.id!);
    if (!mounted) return;
    if (usedCount > 0) {
      showMessage(
        context,
        'Không thể xóa "${cat.name}" vì đang có $usedCount tin tuyển dụng liên kết',
      );
      return;
    }

    final bool ok = await Helper.confirmAction(
      context,
      title: 'Xóa ngành nghề',
      message: 'Xóa ngành nghề "${cat.name}" và các chuyên môn trống?',
      confirmText: 'Xóa',
    );
    if (!ok) return;

    final int ret = await CategoryRepository.delete(cat.id!);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa ngành nghề "${cat.name}"');
      _loadStats();
    }
  }
}

class _TaxonomyFormDialog extends StatefulWidget {
  final String title;
  final String nameLabel;
  final String emptyNameError;
  final List<Category>? categories;

  const _TaxonomyFormDialog({
    required this.title,
    required this.nameLabel,
    required this.emptyNameError,
    this.categories,
  });

  @override
  State<_TaxonomyFormDialog> createState() => _TaxonomyFormDialogState();
}

class _TaxonomyFormDialogState extends State<_TaxonomyFormDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    final cats = widget.categories;
    if (cats != null && cats.isNotEmpty) {
      _selectedCategoryId = cats.first.id;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cats = widget.categories;
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (cats != null) ...[
                DropdownButtonFormField<int>(
                  initialValue: _selectedCategoryId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Thuộc ngành nghề *',
                    border: OutlineInputBorder(),
                  ),
                  items: cats
                      .where((c) => c.id != null)
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id!,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedCategoryId = v);
                    }
                  },
                ),
                const SizedBox(height: 10),
              ],
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: widget.nameLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? widget.emptyNameError : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề mô tả *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nhập tiêu đề' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Mô tả ngắn',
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
        ElevatedButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            final nav = Navigator.of(context);
            final int ret;
            if (cats != null && _selectedCategoryId != null) {
              ret = await SubCategoryRepository.add(
                SubCategory(
                  categoryId: _selectedCategoryId!,
                  name: _nameCtrl.text.trim(),
                  title: _titleCtrl.text.trim(),
                  description: _descCtrl.text.trim(),
                  imageUrl: 'mobile.png',
                ),
              );
            } else {
              ret = await CategoryRepository.add(
                Category(
                  name: _nameCtrl.text.trim(),
                  title: _titleCtrl.text.trim(),
                  description: _descCtrl.text.trim(),
                  icon: 'it.png',
                ),
              );
            }
            if (!mounted) return;
            nav.pop(ret > 0);
          },
          child: const Text('Thêm'),
        ),
      ],
    );
  }
}
