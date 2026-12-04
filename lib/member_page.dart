import 'package:flutter/material.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/member.dart';
import 'package:job_finder_app/member_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class MemberPage extends StatefulWidget {
  final String _title;
  const MemberPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _MemberPageState();
}

class _MemberPageState extends State<MemberPage> {
  List<Member> _members = [];
  String? _role;
  String? _currentMemberId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  void _loadMembers() async {
    String? role = await SessionHelper.role;
    String? mid = await SessionHelper.memberId;
    List<Member> data = [];
    if (role == 'admin') {
      data = await MemberRepository.getMembers();
    }
    if (!mounted) return;
    setState(() {
      _role = role;
      _currentMemberId = mid;
      _members = data;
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
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Email')),
                      DataColumn(label: Text('Họ tên')),
                      DataColumn(label: Text('Vai trò')),
                      DataColumn(label: Text('Công ty / Chuyên môn')),
                      DataColumn(label: Text('Thao tác')),
                    ],
                    rows: _members.map((item) {
                      final bool isSelf = item.id == _currentMemberId;
                      return DataRow(
                        cells: [
                          DataCell(Text(item.email)),
                          DataCell(Text(item.fullName)),
                          DataCell(
                            Text(Helper.roleLabel(item.roleName)),
                          ),
                          DataCell(
                            Text(
                              item.companyName ?? item.headline ?? '',
                            ),
                          ),
                          DataCell(
                            isSelf
                                ? const Text(
                                    'Đang đăng nhập',
                                    style: TextStyle(color: Colors.grey),
                                  )
                                : ElevatedButton.icon(
                                    onPressed: () => _onDelete(item),
                                    label: const Text('Xóa'),
                                    icon: const Icon(Icons.delete),
                                  ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
    );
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
