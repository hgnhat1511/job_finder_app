import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/member.dart';
import 'package:job_finder_app/member_repository.dart';
import 'package:job_finder_app/role.dart';
import 'package:job_finder_app/role_repository.dart';

class RegisterPage extends StatefulWidget {
  final String _title;
  const RegisterPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _surnameController = TextEditingController();
  final _givenNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _companyController = TextEditingController();
  final _headlineController = TextEditingController();
  final _skillsController = TextEditingController();

  String _selectedRole = 'candidate';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _surnameController.dispose();
    _givenNameController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _headlineController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEmployer = _selectedRole == 'employer';
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _selectedRole,
                    decoration: const InputDecoration(
                      labelText: 'Loại tài khoản',
                      prefixIcon: Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'candidate',
                        child: Text('Ứng viên tìm việc'),
                      ),
                      DropdownMenuItem(
                        value: 'employer',
                        child: Text('Nhà tuyển dụng'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedRole = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email *',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Vui lòng nhập email';
                      }
                      if (!val.contains('@') || !val.contains('.')) {
                        return 'Email không đúng định dạng';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Mật khẩu (tối thiểu 6 ký tự) *',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().length < 6) {
                        return 'Mật khẩu phải từ 6 ký tự trở lên';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    decoration: InputDecoration(
                      labelText: 'Xác nhận mật khẩu *',
                      prefixIcon: const Icon(Icons.lock_person_outlined),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Vui lòng xác nhận mật khẩu';
                      }
                      if (val.trim() != _passwordController.text.trim()) {
                        return 'Mật khẩu xác nhận không khớp';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _surnameController,
                          decoration: const InputDecoration(
                            labelText: 'Họ *',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) => val == null || val.trim().isEmpty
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
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Nhập tên'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Số điện thoại',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (isEmployer) ...[
                    TextFormField(
                      controller: _companyController,
                      decoration: const InputDecoration(
                        labelText: 'Tên công ty / Doanh nghiệp *',
                        prefixIcon: Icon(Icons.business_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        if (isEmployer && (val == null || val.trim().isEmpty)) {
                          return 'Nhà tuyển dụng cần nhập tên công ty';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _headlineController,
                    decoration: InputDecoration(
                      labelText: isEmployer
                          ? 'Chức danh (vd: HR Manager)'
                          : 'Vị trí mong muốn (vd: Flutter Developer)',
                      prefixIcon: const Icon(Icons.work_outline),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (!isEmployer) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _skillsController,
                      decoration: const InputDecoration(
                        labelText: 'Kỹ năng nổi bật (vd: Dart, Flutter, SQL)',
                        prefixIcon: Icon(Icons.star_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (_error != null) ...[
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isSubmitting ? null : _onCancel,
                          icon: const Icon(Icons.cancel),
                          label: const Text('Hủy'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isSubmitting ? null : _onRegister,
                          icon: const Icon(Icons.save),
                          label: Text(_isSubmitting ? 'Đang lưu...' : 'Đăng ký'),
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

  void _onCancel() {
    Navigator.pop(context, false);
  }

  void _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      String email = _emailController.text.trim();
      Member? existing = await MemberRepository.getMemberByEmail(email);
      if (existing != null) {
        if (!mounted) return;
        setState(() {
          _error = 'Email này đã được đăng ký';
          _isSubmitting = false;
        });
        return;
      }

      Role? role = await RoleRepository.getRoleByName(_selectedRole);
      if (role == null) {
        if (!mounted) return;
        setState(() {
          _error = 'Không tìm thấy vai trò $_selectedRole';
          _isSubmitting = false;
        });
        return;
      }

      String password = BCrypt.hashpw(
        _passwordController.text.trim(),
        BCrypt.gensalt(),
      );

      Member obj = Member(
        id: Helper.randomString(32),
        roleId: role.id,
        roleName: role.name,
        email: email,
        password: password,
        givenName: _givenNameController.text.trim(),
        surname: _surnameController.text.trim(),
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        companyName: _selectedRole == 'employer'
            ? _companyController.text.trim()
            : null,
        headline: _headlineController.text.trim().isEmpty
            ? null
            : _headlineController.text.trim(),
        skills: _selectedRole == 'candidate' &&
                _skillsController.text.trim().isNotEmpty
            ? _skillsController.text.trim()
            : null,
      );

      int ret = await MemberRepository.add(obj);
      if (!mounted) return;
      if (ret > 0) {
        showMessage(context, 'Đăng ký tài khoản thành công');
        Navigator.pop(context, true);
      } else {
        setState(() {
          _error = 'Đăng ký thất bại';
          _isSubmitting = false;
        });
      }
    } catch (ex) {
      if (!mounted) return;
      setState(() {
        _error = 'Lỗi đăng ký: $ex';
        _isSubmitting = false;
      });
    }
  }
}
