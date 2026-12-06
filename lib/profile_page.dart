import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:job_finder_app/application_repository.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/job_repository.dart';
import 'package:job_finder_app/member.dart';
import 'package:job_finder_app/member_repository.dart';
import 'package:job_finder_app/saved_job_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class ProfilePage extends StatefulWidget {
  final String _title;
  const ProfilePage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _passwordFormKey = GlobalKey<FormState>();
  final _surnameController = TextEditingController();
  final _givenNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyController = TextEditingController();
  final _headlineController = TextEditingController();
  final _skillsController = TextEditingController();
  final _bioController = TextEditingController();
  final _currentPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();

  Member? _member;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isChangingPass = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  int _savedCount = 0;
  int _appliedCount = 0;
  int _postedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadMember();
  }

  @override
  void dispose() {
    _surnameController.dispose();
    _givenNameController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _headlineController.dispose();
    _skillsController.dispose();
    _bioController.dispose();
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  void _loadMember() async {
    String? memberId = await SessionHelper.memberId;
    if (memberId != null) {
      Member? obj = await MemberRepository.getMemberById(memberId);
      if (obj != null) {
        final savedIds = await SavedJobRepository.getSavedJobIds(memberId);
        final appliedIds =
            await ApplicationRepository.getAppliedJobIds(memberId);
        final postedJobs = await JobRepository.getJobsByEmployer(memberId);
        if (!mounted) return;
        _surnameController.text = obj.surname;
        _givenNameController.text = obj.givenName;
        _phoneController.text = obj.phone ?? '';
        _companyController.text = obj.companyName ?? '';
        _headlineController.text = obj.headline ?? '';
        _skillsController.text = obj.skills ?? '';
        _bioController.text = obj.bio ?? '';
        setState(() {
          _member = obj;
          _savedCount = savedIds.length;
          _appliedCount = appliedIds.length;
          _postedCount = postedJobs.length;
          _isLoading = false;
        });
        return;
      }
    }
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _member == null
              ? const Center(child: Text('Vui lòng đăng nhập để xem hồ sơ.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Table(
                            columnWidths: const {
                              0: FlexColumnWidth(1.2),
                              1: FlexColumnWidth(2.3),
                            },
                            children: [
                              _row('Mã TK', _member!.id),
                              _row('Email', _member!.email),
                              _row('Họ và tên', _member!.fullName),
                              _row('Vai trò', Helper.roleLabel(_member!.roleName)),
                              if (_member!.companyName != null &&
                                  _member!.companyName!.isNotEmpty)
                                _row('Công ty', _member!.companyName!),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (_member!.roleName == 'candidate') ...[
                            Helper.statusBadge(
                              'Đã lưu: $_savedCount việc',
                              Colors.amber.shade800,
                            ),
                            Helper.statusBadge(
                              'Đã ứng tuyển: $_appliedCount tin',
                              Colors.blue.shade700,
                            ),
                          ] else
                            Helper.statusBadge(
                              'Tin đã đăng: $_postedCount tin',
                              Colors.green.shade700,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Cập nhật thông tin hồ sơ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _surnameController,
                                    decoration: const InputDecoration(
                                      labelText: 'Họ *',
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                            ? 'Nhập họ'
                                            : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _givenNameController,
                                    decoration: const InputDecoration(
                                      labelText: 'Tên *',
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (v) =>
                                        v == null || v.trim().isEmpty
                                            ? 'Nhập tên'
                                            : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _phoneController,
                              decoration: const InputDecoration(
                                labelText: 'Số điện thoại',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (_member!.roleName == 'employer' ||
                                _member!.roleName == 'admin') ...[
                              TextFormField(
                                controller: _companyController,
                                decoration: const InputDecoration(
                                  labelText: 'Tên công ty',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextFormField(
                              controller: _headlineController,
                              decoration: const InputDecoration(
                                labelText: 'Chức danh / Vị trí chuyên môn',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _skillsController,
                              decoration: const InputDecoration(
                                labelText: 'Kỹ năng (ngăn cách bởi dấu phẩy)',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _bioController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'Giới thiệu bản thân / Công ty',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _isSaving ? null : _onSave,
                              icon: const Icon(Icons.save),
                              label: Text(_isSaving ? 'Đang lưu...' : 'Lưu thay đổi'),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 36),
                      const Text(
                        'Đổi mật khẩu tài khoản',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Form(
                        key: _passwordFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _currentPassController,
                              obscureText: _obscureCurrent,
                              decoration: InputDecoration(
                                labelText: 'Mật khẩu hiện tại *',
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscureCurrent = !_obscureCurrent,
                                  ),
                                  icon: Icon(
                                    _obscureCurrent
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                              ),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Nhập mật khẩu hiện tại'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _newPassController,
                              obscureText: _obscureNew,
                              decoration: InputDecoration(
                                labelText: 'Mật khẩu mới (tối thiểu 6 ký tự) *',
                                prefixIcon: const Icon(Icons.vpn_key_outlined),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => _obscureNew = !_obscureNew),
                                  icon: Icon(
                                    _obscureNew
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                              ),
                              validator: (v) => v == null || v.trim().length < 6
                                  ? 'Mật khẩu mới phải từ 6 ký tự trở lên'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _confirmPassController,
                              obscureText: _obscureConfirm,
                              decoration: InputDecoration(
                                labelText: 'Xác nhận mật khẩu mới *',
                                prefixIcon:
                                    const Icon(Icons.lock_person_outlined),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm,
                                  ),
                                  icon: Icon(
                                    _obscureConfirm
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Vui lòng xác nhận mật khẩu mới';
                                }
                                if (v.trim() != _newPassController.text.trim()) {
                                  return 'Mật khẩu xác nhận không khớp';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            OutlinedButton.icon(
                              onPressed:
                                  _isChangingPass ? null : _onChangePassword,
                              icon: const Icon(Icons.password),
                              label: Text(
                                _isChangingPass
                                    ? 'Đang cập nhật...'
                                    : 'Đổi mật khẩu',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  TableRow _row(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(value),
        ),
      ],
    );
  }

  void _onSave() async {
    if (_member == null || !_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
    });

    final updated = Member(
      id: _member!.id,
      roleId: _member!.roleId,
      roleName: _member!.roleName,
      email: _member!.email,
      password: _member!.password,
      givenName: _givenNameController.text.trim(),
      surname: _surnameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      companyName: _companyController.text.trim().isEmpty
          ? null
          : _companyController.text.trim(),
      headline: _headlineController.text.trim().isEmpty
          ? null
          : _headlineController.text.trim(),
      skills: _skillsController.text.trim().isEmpty
          ? null
          : _skillsController.text.trim(),
      bio: _bioController.text.trim().isEmpty
          ? null
          : _bioController.text.trim(),
      createdAt: _member!.createdAt,
    );

    int ret = await MemberRepository.update(updated);
    if (ret > 0) {
      await SessionHelper.save(updated);
      if (!mounted) return;
      setState(() {
        _member = updated;
        _isSaving = false;
      });
      showMessage(context, 'Cập nhật hồ sơ thành công');
    } else {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
      showMessage(context, 'Cập nhật thất bại');
    }
  }

  Future<void> _onChangePassword() async {
    if (_member == null || !_passwordFormKey.currentState!.validate()) return;
    if (!BCrypt.checkpw(_currentPassController.text.trim(), _member!.password)) {
      showMessage(context, 'Mật khẩu hiện tại không chính xác');
      return;
    }

    setState(() => _isChangingPass = true);
    final String newHashed = BCrypt.hashpw(
      _newPassController.text.trim(),
      BCrypt.gensalt(),
    );
    final int ret =
        await MemberRepository.updatePassword(_member!.id, newHashed);
    if (!mounted) return;
    if (ret > 0) {
      _currentPassController.clear();
      _newPassController.clear();
      _confirmPassController.clear();
      final refreshed = await MemberRepository.getMemberById(_member!.id);
      if (!mounted) return;
      setState(() {
        _member = refreshed ?? _member;
        _isChangingPass = false;
      });
      showMessage(context, 'Đổi mật khẩu thành công');
    } else {
      setState(() => _isChangingPass = false);
      showMessage(context, 'Đổi mật khẩu thất bại');
    }
  }
}
