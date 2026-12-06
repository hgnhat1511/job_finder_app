import 'package:flutter/material.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/member.dart';
import 'package:job_finder_app/member_repository.dart';
import 'package:job_finder_app/role.dart';
import 'package:job_finder_app/role_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class MemberPage extends StatefulWidget {
  final String _title;
  const MemberPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _MemberPageState();
}

class _MemberPageState extends State<MemberPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Member> _members = [];
  List<Role> _roles = [];
  String? _role;
  String? _currentMemberId;
  String _roleFilter = 'all';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMembers() async {
    String? role = await SessionHelper.role;
    String? mid = await SessionHelper.memberId;
    List<Member> data = [];
    List<Role> roles = [];
    if (role == 'admin') {
      data = await MemberRepository.searchMembers(
        keyword: _searchController.text,
        roleName: _roleFilter,
      );
      roles = await RoleRepository.getRoles();
    }
    if (!mounted) return;
    setState(() {
      _role = role;
      _currentMemberId = mid;
      _members = data;
      _roles = roles;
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
                  child: Text('Chỉ Quản trị viên mới có quyền quản lý thành viên.'),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchController,
                            onChanged: (_) => _loadMembers(),
                            decoration: InputDecoration(
                              hintText:
                                  'Tìm thành viên theo tên, email, công ty...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        _loadMembers();
                                      },
                                      icon: const Icon(Icons.clear),
                                    )
                                  : null,
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _roleChip('all', 'Tất cả'),
                                _roleChip('candidate', 'Ứng viên'),
                                _roleChip('employer', 'Nhà tuyển dụng'),
                                _roleChip('admin', 'Quản trị viên'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _members.isEmpty
                          ? const Center(
                              child: Text('Không tìm thấy thành viên phù hợp.'),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadMembers,
                              child: SingleChildScrollView(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                    12, 0, 12, 16),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: DataTable(
                                    columns: const [
                                      DataColumn(label: Text('Email')),
                                      DataColumn(label: Text('Họ tên')),
                                      DataColumn(label: Text('Vai trò')),
                                      DataColumn(
                                        label: Text('Công ty / Chuyên môn'),
                                      ),
                                      DataColumn(label: Text('Thao tác')),
                                    ],
                                    rows: _members.map((item) {
                                      final bool isSelf =
                                          item.id == _currentMemberId;
                                      return DataRow(
                                        cells: [
                                          DataCell(Text(item.email)),
                                          DataCell(Text(item.fullName)),
                                          DataCell(
                                            Helper.statusBadge(
                                              Helper.roleLabel(item.roleName),
                                              item.roleName == 'admin'
                                                  ? Colors.red
                                                  : item.roleName == 'employer'
                                                      ? Colors.purple
                                                      : Colors.blue,
                                            ),
                                          ),
                                          DataCell(
                                            Text(
                                              item.companyName ??
                                                  item.headline ??
                                                  '',
                                            ),
                                          ),
                                          DataCell(
                                            isSelf
                                                ? const Text(
                                                    'Đang đăng nhập',
                                                    style: TextStyle(
                                                      color: Colors.grey,
                                                    ),
                                                  )
                                                : Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      OutlinedButton.icon(
                                                        onPressed: () =>
                                                            _onChangeRole(item),
                                                        icon: const Icon(
                                                          Icons
                                                              .manage_accounts,
                                                          size: 16,
                                                        ),
                                                        label: const Text(
                                                          'Đổi vai trò',
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      ElevatedButton.icon(
                                                        onPressed: () =>
                                                            _onDelete(item),
                                                        label:
                                                            const Text('Xóa'),
                                                        icon: const Icon(
                                                          Icons.delete,
                                                          size: 16,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                          ),
                                        ],
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _roleChip(String value, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _roleFilter == value,
        onSelected: (_) {
          setState(() => _roleFilter = value);
          _loadMembers();
        },
      ),
    );
  }

  Future<void> _onChangeRole(Member item) async {
    if (_roles.isEmpty) return;
    int selectedRoleId = item.roleId;

    final int? newRoleId = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Phân quyền: ${item.fullName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Email: ${item.email}'),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: selectedRoleId,
                decoration: const InputDecoration(
                  labelText: 'Chọn vai trò mới',
                  border: OutlineInputBorder(),
                ),
                items: _roles
                    .map(
                      (r) => DropdownMenuItem(
                        value: r.id,
                        child: Text('${Helper.roleLabel(r.name)} (${r.name})'),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() => selectedRoleId = val);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, selectedRoleId),
              child: const Text('Cập nhật'),
            ),
          ],
        ),
      ),
    );

    if (newRoleId != null && newRoleId != item.roleId) {
      final int ret = await MemberRepository.updateRole(item.id, newRoleId);
      if (!mounted) return;
      if (ret > 0) {
        showMessage(context, 'Đã cập nhật vai trò thành viên');
        _loadMembers();
      }
    }
  }

  void _onDelete(Member item) async {
    bool ok = await Helper.confirmAction(
      context,
      title: 'Xóa thành viên',
      message: 'Xóa tài khoản ${item.email} và toàn bộ dữ liệu liên quan?',
      confirmText: 'Xóa',
    );
    if (!ok) return;

    int ret = await MemberRepository.delete(item.id);
    if (!mounted) return;

    if (ret > 0) {
      showMessage(context, 'Xóa thành viên thành công');
      _loadMembers();
    } else {
      showMessage(context, 'Xóa thất bại $ret');
    }
  }
}
