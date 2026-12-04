import 'package:flutter/material.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/member_repository.dart';
import 'package:job_finder_app/role.dart';
import 'package:job_finder_app/role_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class RolePage extends StatefulWidget {
  final String _title;
  const RolePage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _RolePageState();
}

class _RolePageState extends State<RolePage> {
  List<Role> _roles = [];
  Map<String, int> _counts = {};
  String? _role;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  void _loadRoles() async {
    String? role = await SessionHelper.role;
    List<Role> data = [];
    Map<String, int> counts = {};
    if (role == 'admin') {
      data = await RoleRepository.getRoles();
      counts = await MemberRepository.countByRole();
    }
    if (!mounted) return;
    setState(() {
      _role = role;
      _roles = data;
      _counts = counts;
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
                  child: Text('Chỉ Quản trị viên mới có quyền xem vai trò.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _roles.length,
                  itemBuilder: (context, index) {
                    Role item = _roles[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text(item.id.toString())),
                        title: Text(
                          '${Helper.roleLabel(item.name)} (${item.name})',
                        ),
                        trailing: Helper.statusBadge(
                          '${_counts[item.name] ?? 0} tài khoản',
                          Colors.blue,
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
