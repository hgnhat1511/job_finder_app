import 'package:flutter/material.dart';
import 'package:job_finder_app/category.dart';
import 'package:job_finder_app/category_repository.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/job.dart';
import 'package:job_finder_app/job_repository.dart';
import 'package:job_finder_app/notification_repository.dart';
import 'package:job_finder_app/session_helper.dart';
import 'package:job_finder_app/sub_category.dart';
import 'package:job_finder_app/sub_category_repository.dart';

class PostJobPage extends StatefulWidget {
  final String _title;
  const PostJobPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _PostJobPageState();
}

class _PostJobPageState extends State<PostJobPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController(text: 'TP. Hồ Chí Minh');
  final _salaryMinController = TextEditingController(text: '15');
  final _salaryMaxController = TextEditingController(text: '25');
  final _experienceController = TextEditingController(text: '1-2 năm');
  final _descriptionController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _benefitsController = TextEditingController();
  final _deadlineController = TextEditingController(text: '2026-12-31');

  final List<String> _jobTypes = const [
    'Full-time',
    'Part-time',
    'Remote',
    'Internship',
  ];
  final List<String> _levels = const [
    'Intern',
    'Junior',
    'Middle',
    'Senior',
    'Lead',
  ];
  final List<String> _companyLogos = const [
    'fpt.png',
    'vng.png',
    'tiki.png',
    'momo.png',
    'viettel.png',
    'kms.png',
    'shopee.png',
    'default_company.png',
  ];

  bool _initialized = false;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _memberId;
  String? _role;
  Job? _editingJob;

  List<Category> _categories = [];
  List<SubCategory> _subCategories = [];
  int? _selectedCategoryId;
  int? _selectedSubCategoryId;
  String _selectedJobType = 'Full-time';
  String _selectedLevel = 'Junior';
  String _selectedLogo = 'default_company.png';
  int _selectedStatusId = 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final Object? args = ModalRoute.of(context)?.settings.arguments;
      if (args is Job) {
        _editingJob = args;
      }
      _loadInitialData();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _salaryMinController.dispose();
    _salaryMaxController.dispose();
    _experienceController.dispose();
    _descriptionController.dispose();
    _requirementsController.dispose();
    _benefitsController.dispose();
    _deadlineController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    String? mid = await SessionHelper.memberId;
    String? role = await SessionHelper.role;
    String? comp = await SessionHelper.companyName;
    List<Category> cats = await CategoryRepository.getCategories();

    int? catId = _editingJob?.categoryId ?? (cats.isNotEmpty ? cats.first.id : null);
    List<SubCategory> subs = catId != null
        ? await SubCategoryRepository.getSubCategoriesByCategory(catId)
        : [];

    if (_editingJob != null) {
      final job = _editingJob!;
      _titleController.text = job.title;
      _companyController.text = job.companyName;
      _locationController.text = job.location;
      _salaryMinController.text = job.salaryMin.toString();
      _salaryMaxController.text = job.salaryMax.toString();
      _experienceController.text = job.experience ?? '';
      _descriptionController.text = job.description;
      _requirementsController.text = job.requirements;
      _benefitsController.text = job.benefits ?? '';
      _deadlineController.text = job.deadline;
      if (_jobTypes.contains(job.jobType)) _selectedJobType = job.jobType;
      if (job.level != null && _levels.contains(job.level)) {
        _selectedLevel = job.level!;
      }
      if (_companyLogos.contains(job.imageUrl)) _selectedLogo = job.imageUrl;
      _selectedStatusId = job.statusId;
    } else if (comp != null && comp.isNotEmpty) {
      _companyController.text = comp;
    }

    if (!mounted) return;
    setState(() {
      _memberId = mid;
      _role = role;
      _categories = cats;
      _subCategories = subs;
      _selectedCategoryId = catId;
      _selectedSubCategoryId = _editingJob?.subCategoryId ??
          (subs.isNotEmpty ? subs.first.id : null);
      if (_editingJob == null && role == 'admin') {
        _selectedStatusId = 2;
      }
      _isLoading = false;
    });
  }

  Future<void> _onCategoryChanged(int? catId) async {
    if (catId == null) return;
    List<SubCategory> subs =
        await SubCategoryRepository.getSubCategoriesByCategory(catId);
    if (!mounted) return;
    setState(() {
      _selectedCategoryId = catId;
      _subCategories = subs;
      _selectedSubCategoryId = subs.isNotEmpty ? subs.first.id : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = _editingJob != null;
    final bool hasPermission = _memberId != null &&
        (_role == 'admin' ||
            (_role == 'employer' &&
                (!isEdit || _editingJob!.employerId == _memberId)));

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Chỉnh sửa tin tuyển dụng' : widget._title),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : !hasPermission
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Bạn không có quyền đăng hoặc chỉnh sửa tin tuyển dụng này.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _titleController,
                              decoration: const InputDecoration(
                                labelText: 'Tiêu đề vị trí tuyển dụng *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Vui lòng nhập tiêu đề công việc'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller: _companyController,
                                    decoration: const InputDecoration(
                                      labelText: 'Tên công ty *',
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                            ? 'Nhập tên công ty'
                                            : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 1,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _selectedLogo,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Logo',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: _companyLogos
                                        .map(
                                          (logo) => DropdownMenuItem(
                                            value: logo,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Helper.assetImage(
                                                  'assets/companies/$logo',
                                                  width: 22,
                                                  height: 22,
                                                ),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  child: Text(
                                                    logo.replaceAll('.png', ''),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _selectedLogo = val);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<int>(
                                    initialValue: _selectedCategoryId,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Ngành nghề *',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: _categories
                                        .map(
                                          (c) => DropdownMenuItem(
                                            value: c.id,
                                            child: Text(c.name),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: _onCategoryChanged,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: DropdownButtonFormField<int>(
                                    initialValue: _selectedSubCategoryId,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Chuyên môn *',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: _subCategories
                                        .map(
                                          (sc) => DropdownMenuItem(
                                            value: sc.id,
                                            child: Text(sc.name),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      setState(
                                          () => _selectedSubCategoryId = val);
                                    },
                                    validator: (v) => v == null
                                        ? 'Chọn chuyên môn'
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _locationController,
                                    decoration: const InputDecoration(
                                      labelText: 'Địa điểm làm việc *',
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                            ? 'Nhập địa điểm'
                                            : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _selectedJobType,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Hình thức',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: _jobTypes
                                        .map(
                                          (t) => DropdownMenuItem(
                                            value: t,
                                            child: Text(t),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _selectedJobType = val);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _selectedLevel,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Cấp bậc',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: _levels
                                        .map(
                                          (lv) => DropdownMenuItem(
                                            value: lv,
                                            child: Text(lv),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _selectedLevel = val);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _experienceController,
                                    decoration: const InputDecoration(
                                      labelText: 'Kinh nghiệm',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _salaryMinController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Lương tối thiểu (triệu) *',
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (v) {
                                      final num? val = double.tryParse(v ?? '');
                                      if (val == null || val < 0) {
                                        return 'Số không hợp lệ';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _salaryMaxController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Lương tối đa (triệu) *',
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (v) {
                                      final double? maxV =
                                          double.tryParse(v ?? '');
                                      final double minV = double.tryParse(
                                              _salaryMinController.text) ??
                                          0;
                                      if (maxV == null || maxV < 0) {
                                        return 'Số không hợp lệ';
                                      }
                                      if (maxV < minV) {
                                        return 'Phải >= lương tối thiểu';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _deadlineController,
                              readOnly: true,
                              onTap: _pickDeadline,
                              decoration: const InputDecoration(
                                labelText: 'Hạn nộp hồ sơ (YYYY-MM-DD) *',
                                suffixIcon: Icon(Icons.calendar_today),
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Chọn hạn nộp'
                                  : null,
                            ),
                            if (_role == 'admin') ...[
                              const SizedBox(height: 12),
                              DropdownButtonFormField<int>(
                                initialValue: _selectedStatusId,
                                decoration: const InputDecoration(
                                  labelText: 'Trạng thái duyệt (Admin)',
                                  border: OutlineInputBorder(),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 1,
                                    child: Text('Chờ duyệt'),
                                  ),
                                  DropdownMenuItem(
                                    value: 2,
                                    child: Text('Đã duyệt'),
                                  ),
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text('Từ chối'),
                                  ),
                                  DropdownMenuItem(
                                    value: 3,
                                    child: Text('Đã đóng'),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedStatusId = val);
                                  }
                                },
                              ),
                            ],
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _descriptionController,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                labelText: 'Mô tả công việc *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Vui lòng nhập mô tả công việc'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _requirementsController,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                labelText: 'Yêu cầu ứng viên *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Vui lòng nhập yêu cầu ứng viên'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _benefitsController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'Quyền lợi',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _isSaving
                                        ? null
                                        : () => Navigator.pop(context, false),
                                    icon: const Icon(Icons.cancel),
                                    label: const Text('Hủy'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _isSaving ? null : _onSubmit,
                                    icon: const Icon(Icons.save),
                                    label: Text(
                                      _isSaving
                                          ? 'Đang lưu...'
                                          : (isEdit
                                              ? 'Cập nhật tin'
                                              : 'Đăng tin'),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }

  Future<void> _pickDeadline() async {
    final DateTime first = DateTime(2025, 1, 1);
    final DateTime last = DateTime(2030, 12, 31);
    DateTime initial =
        DateTime.tryParse(_deadlineController.text) ?? DateTime(2026, 12, 31);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) {
      final String m = picked.month.toString().padLeft(2, '0');
      final String d = picked.day.toString().padLeft(2, '0');
      _deadlineController.text = '${picked.year}-$m-$d';
    }
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate() ||
        _selectedSubCategoryId == null ||
        _memberId == null) {
      return;
    }

    setState(() => _isSaving = true);

    final int statusToSave =
        _role == 'admin' ? _selectedStatusId : 1; // Nhà tuyển dụng gửi duyệt lại
    final job = Job(
      id: _editingJob?.id,
      subCategoryId: _selectedSubCategoryId!,
      employerId: _editingJob?.employerId ?? _memberId!,
      statusId: statusToSave,
      title: _titleController.text.trim(),
      companyName: _companyController.text.trim(),
      imageUrl: _selectedLogo,
      location: _locationController.text.trim(),
      jobType: _selectedJobType,
      salaryMin: double.parse(_salaryMinController.text.trim()),
      salaryMax: double.parse(_salaryMaxController.text.trim()),
      experience: _experienceController.text.trim().isEmpty
          ? null
          : _experienceController.text.trim(),
      level: _selectedLevel,
      description: _descriptionController.text.trim(),
      requirements: _requirementsController.text.trim(),
      benefits: _benefitsController.text.trim().isEmpty
          ? null
          : _benefitsController.text.trim(),
      deadline: _deadlineController.text.trim(),
    );

    final bool isNew = _editingJob == null;
    final int ret = isNew
        ? await JobRepository.add(job)
        : await JobRepository.update(job);
    final int? targetJobId = isNew ? ret : job.id;
    if (ret > 0 && statusToSave == 1) {
      await NotificationRepository.notifyByRole(
        'admin',
        title: isNew
            ? 'Tin tuyển dụng mới chờ duyệt'
            : 'Tin tuyển dụng vừa chỉnh sửa chờ duyệt',
        message:
            '${job.companyName} vừa ${isNew ? 'đăng' : 'cập nhật'} tin "${job.title}" (${job.location}) đang chờ kiểm duyệt.',
        type: 'job_status',
        relatedJobId: targetJobId,
        targetRoute: '/admin_jobs',
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ret > 0) {
      final String note = _role == 'admin'
          ? 'Đã lưu tin tuyển dụng'
          : 'Đã lưu tin! Tin đang chờ Admin kiểm duyệt.';
      showMessage(context, note);
      Navigator.pop(context, true);
    } else {
      showMessage(context, 'Lưu tin tuyển dụng thất bại');
    }
  }
}
