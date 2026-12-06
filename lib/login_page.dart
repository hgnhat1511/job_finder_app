import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:job_finder_app/helper.dart';
import 'package:job_finder_app/member.dart';
import 'package:job_finder_app/member_repository.dart';
import 'package:job_finder_app/session_helper.dart';

class LoginPage extends StatefulWidget {
  final String _title;
  const LoginPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberEmail = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  Future<void> _loadRememberedEmail() async {
    final String? savedEmail = await SessionHelper.rememberedEmail;
    if (savedEmail != null && savedEmail.isNotEmpty && mounted) {
      setState(() {
        _emailController.text = savedEmail;
        _rememberEmail = true;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Helper.assetImage(
                      'assets/logo.png',
                      width: 56,
                      height: 56,
                      fallbackIcon: Icons.work,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Đăng nhập tài khoản',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Vui lòng nhập email';
                      }
                      if (!val.contains('@')) {
                        return 'Email không hợp lệ';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Mật khẩu',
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
                      if (val == null || val.trim().isEmpty) {
                        return 'Vui lòng nhập mật khẩu';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      InkWell(
                        onTap: () =>
                            setState(() => _rememberEmail = !_rememberEmail),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: _rememberEmail,
                              onChanged: (val) => setState(
                                  () => _rememberEmail = val ?? false),
                            ),
                            const Text('Ghi nhớ email'),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _isSubmitting ? null : _onForgotPassword,
                        child: const Text('Quên mật khẩu?'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_error != null) ...[
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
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
                          onPressed: _isSubmitting ? null : _onLogin,
                          icon: const Icon(Icons.login),
                          label: Text(_isSubmitting ? 'Đang xử lý...' : 'Đăng nhập'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _onGoRegister,
                    child: const Text('Chưa có tài khoản? Đăng ký ngay'),
                  ),
                  const Divider(height: 28),
                  const Text(
                    'Tài khoản mẫu (mật khẩu: 123456):',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.person, size: 16),
                        label: const Text('Ứng viên'),
                        onPressed: () =>
                            _fillDemo('ungvien@gmail.com', '123456'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.business, size: 16),
                        label: const Text('Nhà tuyển dụng (FPT)'),
                        onPressed: () => _fillDemo('hr@fpt.vn', '123456'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.business, size: 16),
                        label: const Text('Nhà tuyển dụng (VNG)'),
                        onPressed: () => _fillDemo('talent@vng.vn', '123456'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.admin_panel_settings, size: 16),
                        label: const Text('Admin'),
                        onPressed: () =>
                            _fillDemo('admin@jobfinder.vn', '123456'),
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

  void _fillDemo(String email, String pass) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = pass;
      _error = null;
    });
  }

  void _onCancel() {
    Navigator.pop(context, false);
  }

  void _onGoRegister() async {
    var result = await Navigator.pushNamed(context, '/register');
    if (result == true && mounted) {
      showMessage(context, 'Đăng ký thành công, vui lòng đăng nhập.');
    }
  }

  void _onForgotPassword() async {
    final Object? recoveredEmail = await Navigator.pushNamed(
      context,
      '/forgot_password',
      arguments: _emailController.text.trim(),
    );
    if (recoveredEmail is String && recoveredEmail.isNotEmpty && mounted) {
      setState(() {
        _emailController.text = recoveredEmail;
        _passwordController.clear();
        _error = null;
      });
    }
  }

  void _onLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      String email = _emailController.text.trim();
      String password = _passwordController.text.trim();
      Member? member = await MemberRepository.getMemberByEmail(email);

      if (member == null) {
        if (!mounted) return;
        setState(() {
          _error = 'Email không tồn tại trong hệ thống';
          _isSubmitting = false;
        });
        return;
      }

      if (BCrypt.checkpw(password, member.password)) {
        await SessionHelper.save(member);
        await SessionHelper.setRememberedEmail(_rememberEmail ? email : null);
        if (!mounted) return;
        showMessage(context, 'Đăng nhập thành công (${Helper.roleLabel(member.roleName)})');
        Navigator.pop(context, true);
      } else {
        if (!mounted) return;
        setState(() {
          _error = 'Mật khẩu không chính xác';
          _isSubmitting = false;
        });
      }
    } catch (ex) {
      if (!mounted) return;
      setState(() {
        _error = 'Lỗi đăng nhập: $ex';
        _isSubmitting = false;
      });
    }
  }
}
