import 'package:flutter/material.dart';
import 'package:job_finder_app/application_repository.dart';
import 'package:job_finder_app/category.dart';
import 'package:job_finder_app/category_repository.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/job.dart';
import 'package:job_finder_app/job_repository.dart';
import 'package:job_finder_app/notification_repository.dart';
import 'package:job_finder_app/saved_job.dart';
import 'package:job_finder_app/saved_job_repository.dart';
import 'package:job_finder_app/session_helper.dart';
import 'package:job_finder_app/sub_category.dart';
import 'package:job_finder_app/sub_category_repository.dart';

class HomePage extends StatefulWidget {
  final String _title;
  const HomePage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _selectedSubCategories = {};
  final List<String> _jobTypes = const [
    'Tất cả',
    'Full-time',
    'Part-time',
    'Remote',
    'Internship',
  ];
  final Map<int, String> _salaryFilters = const {
    0: 'Mức lương: Tất cả',
    10: 'Từ 10 triệu trở lên',
    15: 'Từ 15 triệu trở lên',
    25: 'Từ 25 triệu trở lên',
  };
  final Map<String, String> _sortOptions = const {
    'newest': 'Sắp xếp: Mới nhất',
    'salary_desc': 'Lương cao đến thấp',
    'salary_asc': 'Lương thấp đến cao',
    'deadline_asc': 'Hạn nộp gần nhất',
  };

  String? _memberId;
  String? _role;
  String? _email;
  String? _givenName;
  String? _surname;

  int? _categoryId;
  String _selectedLocation = 'Tất cả';
  String _selectedJobType = 'Tất cả';
  int _minSalary = 0;
  String _sortBy = 'newest';
  Set<int> _savedJobIds = {};
  Set<int> _appliedJobIds = {};
  int _unreadNotifications = 0;
  int _authEpoch = 0;

  List<Category> _categories = [];
  List<SubCategory> _subCategories = [];
  List<String> _locations = ['Tất cả'];
  List<Job> _jobs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initAll();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initAll() async {
    await Future.wait([
      _loadData(),
      _loadCategories(),
      _loadSubCategories(),
      _loadLocations(),
      _loadJobs(),
    ]);
  }

  Future<void> _loadData() async {
    final int epoch = _authEpoch;
    String? mid = await SessionHelper.memberId;
    String? role = await SessionHelper.role;
    String? eml = await SessionHelper.email;
    String? gName = await SessionHelper.givenName;
    String? sName = await SessionHelper.surname;
    Set<int> savedIds = {};
    Set<int> appliedIds = {};
    int unreadCount = 0;
    if (mid != null) {
      savedIds = await SavedJobRepository.getSavedJobIds(mid);
      appliedIds = await ApplicationRepository.getAppliedJobIds(mid);
      unreadCount = await NotificationRepository.countUnread(mid);
    }
    if (!mounted || epoch != _authEpoch) return;
    setState(() {
      _memberId = mid;
      _role = role;
      _email = eml;
      _givenName = gName;
      _surname = sName;
      _savedJobIds = savedIds;
      _appliedJobIds = appliedIds;
      _unreadNotifications = unreadCount;
    });
  }

  Future<void> _loadCategories() async {
    var data = await CategoryRepository.getCategories();
    if (!mounted) return;
    setState(() {
      _categories = data;
    });
  }

  Future<void> _loadSubCategories() async {
    List<SubCategory> data = _categoryId == null
        ? await SubCategoryRepository.getSubCategories()
        : await SubCategoryRepository.getSubCategoriesByCategory(_categoryId!);
    if (!mounted) return;
    setState(() {
      _subCategories = data;
    });
  }

  Future<void> _loadLocations() async {
    var locs = await JobRepository.getDistinctLocations();
    if (!mounted) return;
    setState(() {
      _locations = ['Tất cả', ...locs];
      if (!_locations.contains(_selectedLocation)) {
        _selectedLocation = 'Tất cả';
      }
    });
  }

  Future<void> _loadJobs() async {
    List<Job> data = await JobRepository.searchApprovedJobs(
      keyword: _searchController.text,
      categoryId: _categoryId,
      subCategoryIds: _selectedSubCategories.toList(),
      location: _selectedLocation,
      jobType: _selectedJobType,
      minSalary: _minSalary.toDouble(),
      sortBy: _sortBy,
    );
    if (!mounted) return;
    setState(() {
      _jobs = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: Helper.assetImage(
            'assets/logo.png',
            width: 40,
            height: 40,
            fallbackIcon: Icons.work,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget._title,
              style: const TextStyle(fontSize: 18),
              overflow: TextOverflow.ellipsis,
            ),
            if (_memberId != null)
              Text(
                '${_surname ?? ''} ${_givenName ?? ''} • ${Helper.roleLabel(_role)}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        actions: [
          if (_memberId == null)
            TextButton.icon(
              onPressed: _onLogin,
              icon: const Icon(Icons.login),
              label: const Text('Đăng nhập'),
            )
          else
            IconButton(
              tooltip: 'Thông báo',
              onPressed: () async {
                await Navigator.pushNamed(context, '/notifications');
                await _loadData();
                await _loadJobs();
              },
              icon: Badge.count(
                count: _unreadNotifications,
                isLabelVisible: _unreadNotifications > 0,
                child: const Icon(Icons.notifications_outlined),
              ),
            ),
          Builder(
            builder: (ctx) => IconButton(
              tooltip: 'Menu',
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
              icon: const Icon(Icons.menu),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadCategories();
          await _loadSubCategories();
          await _loadLocations();
          await _loadJobs();
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Thanh tìm kiếm và lọc địa điểm / hình thức
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => _loadJobs(),
                            decoration: InputDecoration(
                              hintText: 'Tìm vị trí, công ty, địa điểm...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        _loadJobs();
                                      },
                                      icon: const Icon(Icons.clear),
                                    )
                                  : null,
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedLocation,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Địa điểm',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: _locations
                                .map(
                                  (loc) => DropdownMenuItem(
                                    value: loc,
                                    child: Text(
                                      loc,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedLocation = val;
                                });
                                _loadJobs();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Lọc ngành nghề (Category)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          final bool selected =
                              _categoryId != null && _categoryId == cat.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(cat.name),
                              avatar: Helper.assetImage(
                                'assets/categories/${cat.icon}',
                                width: 22,
                                height: 22,
                                fallbackIcon: Icons.category,
                              ),
                              selected: selected,
                              onSelected: (bool val) {
                                setState(() {
                                  _categoryId = val ? cat.id : null;
                                  _selectedSubCategories.clear();
                                });
                                _loadSubCategories();
                                _loadJobs();
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Lọc chuyên môn (SubCategory)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _subCategories.map((sub) {
                          final bool selected =
                              sub.id != null && _selectedSubCategories.contains(sub.id);
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                sub.name,
                                style: const TextStyle(fontSize: 12),
                              ),
                              avatar: Helper.assetImage(
                                'assets/subcategories/${sub.imageUrl}',
                                width: 20,
                                height: 20,
                                fallbackIcon: Icons.work_outline,
                              ),
                              selected: selected,
                              onSelected: (bool val) {
                                if (sub.id == null) return;
                                setState(() {
                                  if (val) {
                                    _selectedSubCategories.add(sub.id!);
                                  } else {
                                    _selectedSubCategories.remove(sub.id);
                                  }
                                });
                                _loadJobs();
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Lọc hình thức làm việc
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _jobTypes.map((type) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(type, style: const TextStyle(fontSize: 12)),
                              selected: _selectedJobType == type,
                              onSelected: (_) {
                                setState(() {
                                  _selectedJobType = type;
                                });
                                _loadJobs();
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Lọc mức lương và sắp xếp
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _minSalary,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                              prefixIcon: Icon(Icons.payments_outlined, size: 18),
                            ),
                            items: _salaryFilters.entries
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e.key,
                                    child: Text(
                                      e.value,
                                      style: const TextStyle(fontSize: 13),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _minSalary = val);
                                _loadJobs();
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _sortBy,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                              prefixIcon: Icon(Icons.sort, size: 18),
                            ),
                            items: _sortOptions.entries
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e.key,
                                    child: Text(
                                      e.value,
                                      style: const TextStyle(fontSize: 13),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _sortBy = val);
                                _loadJobs();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Tìm thấy ${_jobs.length} việc làm đang tuyển',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        if (_categoryId != null ||
                            _selectedSubCategories.isNotEmpty ||
                            _selectedLocation != 'Tất cả' ||
                            _selectedJobType != 'Tất cả' ||
                            _minSalary > 0 ||
                            _sortBy != 'newest' ||
                            _searchController.text.isNotEmpty)
                          TextButton(
                            onPressed: _resetFilters,
                            child: const Text('Xóa bộ lọc'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_jobs.isEmpty)
              const SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off, size: 56, color: Colors.grey),
                      SizedBox(height: 8),
                      Text('Không có việc làm phù hợp với bộ lọc hiện tại'),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final int cols = constraints.crossAxisExtent >= 820 ? 2 : 1;
                    return SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        mainAxisExtent: 222,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildJobCard(_jobs[index]),
                        childCount: _jobs.length,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: (_role == 'employer' || _role == 'admin')
          ? FloatingActionButton.extended(
              onPressed: _onPostJob,
              icon: const Icon(Icons.add),
              label: const Text('Đăng tin'),
            )
          : null,
      endDrawer: _buildDrawer(),
    );
  }

  Widget _buildJobCard(Job item) {
    final bool isSaved = item.id != null && _savedJobIds.contains(item.id);
    final bool hasApplied = item.id != null && _appliedJobIds.contains(item.id);
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _onDetails(item.id!),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Helper.assetImage(
                    'assets/companies/${item.imageUrl}',
                    width: 52,
                    height: 52,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.companyName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                  if (_role == 'candidate' && item.id != null)
                    IconButton(
                      tooltip: isSaved ? 'Bỏ lưu' : 'Lưu việc làm',
                      onPressed: () => _onToggleSaveCard(item.id!),
                      icon: Icon(
                        isSaved ? Icons.bookmark : Icons.bookmark_border,
                        color: isSaved ? Colors.amber.shade800 : Colors.grey,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  Helper.statusBadge(
                    Helper.formatSalary(item.salaryMin, item.salaryMax),
                    Colors.green.shade700,
                  ),
                  Helper.statusBadge(item.location, Colors.blue.shade700),
                  Helper.statusBadge(item.jobType, Colors.deepPurple),
                  if (hasApplied)
                    Helper.statusBadge('Đã ứng tuyển', Colors.teal),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.subCategoryName ?? ''} • Hạn: ${item.deadline}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _onDetails(item.id!),
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('Chi tiết'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Helper.assetImage(
                    'assets/logo.png',
                    width: 44,
                    height: 44,
                    fallbackIcon: Icons.work,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _memberId == null
                        ? 'Khách truy cập'
                        : '${_surname ?? ''} ${_givenName ?? ''}'.trim(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _memberId == null
                        ? 'Đăng nhập để ứng tuyển hoặc đăng tin'
                        : '${_email ?? ''} (${Helper.roleLabel(_role)})',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (_memberId == null) ...[
              ListTile(
                leading: const Icon(Icons.login),
                title: const Text('Đăng nhập'),
                onTap: () {
                  Navigator.pop(context);
                  _onLogin();
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_add),
                title: const Text('Đăng ký tài khoản'),
                onTap: () {
                  Navigator.pop(context);
                  _onRegister();
                },
              ),
            ] else ...[
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Hồ sơ cá nhân'),
                onTap: () => _openAndRefresh('/profile'),
              ),
              ListTile(
                leading: Badge.count(
                  count: _unreadNotifications,
                  isLabelVisible: _unreadNotifications > 0,
                  child: const Icon(Icons.notifications_outlined),
                ),
                title: const Text('Thông báo'),
                trailing: _unreadNotifications > 0
                    ? Helper.statusBadge(
                        '$_unreadNotifications mới',
                        Colors.blue,
                      )
                    : null,
                onTap: () => _openAndRefresh('/notifications'),
              ),
              if (_role == 'candidate') ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.bookmark_outline),
                  title: const Text('Việc làm đã lưu'),
                  onTap: () => _openAndRefresh('/saved_jobs'),
                ),
                ListTile(
                  leading: const Icon(Icons.assignment_turned_in_outlined),
                  title: const Text('Lịch sử ứng tuyển'),
                  onTap: () => _openAndRefresh('/my_applications'),
                ),
              ],
              if (_role == 'employer') ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.add_box_outlined),
                  title: const Text('Đăng tin tuyển dụng'),
                  onTap: () {
                    Navigator.pop(context);
                    _onPostJob();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.work_history_outlined),
                  title: const Text('Tin tuyển dụng của tôi'),
                  onTap: () => _openAndRefresh('/employer_jobs'),
                ),
                ListTile(
                  leading: const Icon(Icons.people_outline),
                  title: const Text('Hồ sơ ứng tuyển nhận được'),
                  onTap: () => _openAndRefresh('/employer_applications'),
                ),
              ],
              if (_role == 'admin') ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.analytics_outlined),
                  title: const Text('Thống kê & Quản trị'),
                  onTap: () => _openAndRefresh('/admin_dashboard'),
                ),
                ListTile(
                  leading: const Icon(Icons.fact_check_outlined),
                  title: const Text('Duyệt tin tuyển dụng'),
                  onTap: () => _openAndRefresh('/admin_jobs'),
                ),
                ListTile(
                  leading: const Icon(Icons.add_box_outlined),
                  title: const Text('Đăng tin tuyển dụng'),
                  onTap: () {
                    Navigator.pop(context);
                    _onPostJob();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.group_outlined),
                  title: const Text('Quản lý thành viên'),
                  onTap: () => _openAndRefresh('/member'),
                ),
                ListTile(
                  leading: const Icon(Icons.security_outlined),
                  title: const Text('Danh sách vai trò'),
                  onTap: () => _openAndRefresh('/role'),
                ),
              ],
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Đăng xuất',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _onLogout();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _categoryId = null;
      _selectedSubCategories.clear();
      _selectedLocation = 'Tất cả';
      _selectedJobType = 'Tất cả';
      _minSalary = 0;
      _sortBy = 'newest';
    });
    _loadSubCategories();
    _loadJobs();
  }

  Future<void> _onToggleSaveCard(int jobId) async {
    if (_memberId == null) return;
    if (_savedJobIds.contains(jobId)) {
      await SavedJobRepository.remove(_memberId!, jobId);
      if (!mounted) return;
      setState(() => _savedJobIds.remove(jobId));
      showMessage(context, 'Đã bỏ lưu việc làm');
    } else {
      await SavedJobRepository.add(SavedJob(memberId: _memberId!, jobId: jobId));
      if (!mounted) return;
      setState(() => _savedJobIds.add(jobId));
      showMessage(context, 'Đã lưu việc làm');
    }
  }

  void _openAndRefresh(String route) async {
    Navigator.pop(context);
    await Navigator.pushNamed(context, route);
    await _loadData();
    await _loadCategories();
    await _loadSubCategories();
    await _loadLocations();
    await _loadJobs();
  }

  void _onPostJob() async {
    var result = await Navigator.pushNamed(context, '/post_job');
    if (result == true) {
      await _loadLocations();
      await _loadJobs();
    }
  }

  void _onLogin() async {
    var result = await Navigator.pushNamed(context, '/login');
    if (result == true) {
      await _loadData();
    }
  }

  void _onRegister() async {
    await Navigator.pushNamed(context, '/register');
  }

  void _onDetails(int id) async {
    await Navigator.pushNamed(context, '/details', arguments: id);
    await _loadData();
    await _loadJobs();
  }

  void _onLogout() async {
    _authEpoch++;
    await SessionHelper.delete();
    if (!mounted) return;
    setState(() {
      _memberId = null;
      _role = null;
      _email = null;
      _givenName = null;
      _surname = null;
      _savedJobIds.clear();
      _appliedJobIds.clear();
      _unreadNotifications = 0;
    });
    showMessage(context, 'Đã đăng xuất');
  }
}
